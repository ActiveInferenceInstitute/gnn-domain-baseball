import ast
import json
import math
import random
import unittest
from pathlib import Path

from game import Game, Park, play
from pitches import SENSE, Filter


class Rules(unittest.TestCase):
    def test_force(self):
        for mask in range(8):
            bases = [str(i) if mask & (1 << i) else None for i in range(3)]
            g = Game(balls=3, bases=bases.copy())
            self.assertEqual(g.apply("ball"), ("walk", int(mask == 7)))
            self.assertEqual(
                sum(b is not None for b in g.bases) + g.score[0], mask.bit_count() + 1
            )
            if not bases[0]:
                self.assertEqual(bases[1:], g.bases[1:])

    def test_count(self):
        g = Game(strikes=2, outs=2)
        g.apply("foul")
        self.assertEqual(g.strikes, 2)
        self.assertEqual(g.apply("miss")[0], "strikeout")
        self.assertEqual((g.side, g.strikes, g.outs, g.order), (1, 0, 0, [1, 0]))

    def test_extra(self):
        g = Game(inning=9, side=1, outs=2)
        g.apply("out")
        self.assertEqual((g.inning, g.bases[1]), (10, "0-B8"))
        g.apply("double")
        self.assertFalse(g.final)
        for _ in range(6):
            g.apply("out")
        self.assertTrue(g.final)

    def test_skip_home(self):
        g = Game(inning=9, outs=2, score=[0, 1])
        g.apply("out")
        self.assertTrue(g.final)
        with self.assertRaises(ValueError):
            g.apply("ball")

    def test_walkoff(self):
        for event, n in [("homer", 4), ("double", 1), ("walk", 1)]:
            g = Game(inning=9, side=1, bases=["a", "b", "c"])
            self.assertEqual(g.apply(event)[1], n)
            self.assertTrue(g.final)

    def test_caught(self):
        g = Game(outs=2, bases=["a", None, None], strikes=2)
        g.apply("caught")
        self.assertEqual((g.side, g.order, g.strikes), (1, [0, 0], 0))

    def test_double(self):
        g = Game(outs=1, bases=["a", None, "b"])
        g.apply("double_play")
        self.assertEqual((g.side, g.score), (1, [0, 0]))


class Inference(unittest.TestCase):
    def setUp(self):
        self.model = Filter(json.loads(Path("empirical.json").read_text()))

    def test_joint(self):
        row = play(Game(), self.model, random.Random(27), Park(), True)
        self.assertEqual(len(row["beliefs"]), 11)
        for a in row["beliefs"].values():
            self.assertAlmostEqual(a["surprise"], a["free_energy"], places=10)
            for phase in ("prior", "posterior"):
                joint = a[phase + "_joint"]
                self.assertEqual(len(joint), 1125)
                self.assertAlmostEqual(sum(joint), 1.0)
                for axis in ("type", "mph", "x", "z"):
                    self.assertAlmostEqual(sum(a[phase][axis].values()), 1.0)
        self.assertNotEqual(
            row["beliefs"]["pitcher"]["prior"], row["beliefs"]["batter"]["prior"]
        )

    def test_seed(self):
        def sample():
            return play(Game(), self.model, random.Random(42), Park())

        row = sample()
        self.model.memory.clear()
        self.assertEqual(sample(), row)

    def test_gnn(self):
        doc = Path("pitch.gnn.md").read_text()

        def tensor(k):
            block = doc.split("\n" + k + "={", 1)[1].split("}", 1)[0]
            return ast.literal_eval("[" + block + "]")

        a, b, d = tensor("A"), tensor("B"), tensor("D")[0]
        neutral = self.model.predict("new", 0, 0)
        ff = self.model.summarize(neutral)["type"]["FF"]
        self.assertAlmostEqual(ff, d[0])
        self.assertAlmostEqual(sum(d), 1)
        for column in zip(*b):
            self.assertEqual(column, d)
        hit = SENSE["batter"][0]
        self.assertEqual(a[0], (hit, (1 - hit) / (len(self.model.kinds) - 1)))
        for column in zip(*a):
            self.assertAlmostEqual(sum(column), 1)
        for cue in a:
            evidence = sum(p * l for p, l in zip(d, cue))
            q = [p * l / evidence for p, l in zip(d, cue)]
            free = sum(x * math.log(x / (p * l)) for x, p, l in zip(q, d, cue))
            self.assertAlmostEqual(free, -math.log(evidence))
