import json
import random
import tempfile
import unittest
from pathlib import Path

import numpy as np

from density import compare, models, rates, summary, table
from dynamics import forward, simulate
from game import Game, Park, play
from perception import estimate
from pitches import Filter, fit
from recovery import recover
from settings import load


class Study(unittest.TestCase):
    def setUp(self):
        self.data = json.loads(Path("empirical.json").read_text())
        self.kinds, self.counts = table(self.data)
        self.config = load()
        self.rng = np.random.default_rng(70)

    def test_models(self):
        for p in models(self.counts, 0.02, 60).values():
            self.assertAlmostEqual(p.sum(), 1)
            self.assertTrue(np.all(p > 0))
            np.testing.assert_allclose(
                p.sum((1, 2, 3)), (self.counts.sum((1, 2, 3)) + 2.5) / 4242.5
            )

    def test_dirichlet(self):
        p = models(self.counts, 0.02, 60)["joint"]
        for r in rates(self.kinds, self.counts, self.config["study"]):
            q = summary(r, 0.9)
            v = (
                p[:, :, 1:4, 1:4].sum()
                if r["label"] == "zone"
                else p[self.kinds.index(r["label"])].sum()
            )
            self.assertAlmostEqual(v, q["mean"])
            self.assertLess(q["low"], v)
            self.assertGreater(q["high"], v)

    def test_splits(self):
        scores = compare(self.counts, self.config["study"], self.rng)
        self.assertEqual(len(scores), 60)
        self.assertTrue(all(s["n"] == 844 and 0 <= s["brier"] <= 2 for s in scores))

    def test_hmm(self):
        p = np.array([0.2, 0.3, 0.5])
        for rho in [0, 0.7, 1]:
            _, y = simulate(p, rho, 0.8, 100, self.rng)
            a, b = (forward(p, rho, 0.8, y, d) for d in (False, True))
            for x, z in zip(a, b):
                np.testing.assert_allclose(x, z)
            self.assertAlmostEqual(a[0].sum(), 1)
        q, z, _ = forward(p, 0.7, 0.8, [0])
        np.testing.assert_allclose(q, np.array([0.16, 0.03, 0.05]) / 0.24)
        self.assertAlmostEqual(z, np.log(0.24))

    def test_recovery(self):
        rows = list(recover(self.config["recovery"], 0.9, self.rng))
        self.assertEqual(len(rows), 1000)
        for row in rows:
            self.assertAlmostEqual(row["mean"], (2 + row["y"]) / (6 + row["n"]))
            self.assertTrue(0 <= row["rank"] < 100)
        self.assertLess(abs(np.mean([r["covered"] for r in rows]) - 0.90), 0.05)

    def test_observation_fit(self):
        row = play(Game(), Filter(self.data), random.Random(27), Park())
        fitted = list(estimate([json.dumps(row)], 0.9))
        self.assertEqual(sum(r["n"] for r in fitted), 11)
        self.assertTrue(
            all(r["speed_low"] < r["speed"] < r["speed_high"] for r in fitted)
        )

    def test_config(self):
        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / "config.toml"
            for invalid in [
                "[policy]\nfoul=2",
                "[study]\nunknown=1",
                "[observers]\nbatter=[1,2,3]",
            ]:
                path.write_text(invalid)
                with self.assertRaises(ValueError):
                    load(path)
            path.write_text("[policy]\naccept=1")
            self.assertEqual(load(path)["policy"]["accept"], 1)

    def test_csv(self):
        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / "data.csv"
            path.write_text(
                "pitch_type,release_speed,plate_x,plate_z\nFF,95,0,2\nSL,88,0,2\nFF,nan,0,2\n"
            )
            self.assertEqual(fit(path)["rejected"], 1)

    def test_persistence(self):
        from dynamics import persistence_posterior

        p = np.array([0.5, 0.5])
        equal = persistence_posterior(p, [0, 0, 0, 0], 0.99)
        switch = persistence_posterior(p, [0, 1, 0, 1], 0.99)
        self.assertAlmostEqual(sum(r["posterior"] for r in equal), 1)
        self.assertGreater(equal[-1]["posterior"], equal[0]["posterior"])
        self.assertLess(switch[-1]["posterior"], switch[0]["posterior"])

    def test_density_override(self):
        for mode in ["independent", "conditional", "spatial", "pooled", "joint"]:
            self.config["game"]["density"] = mode
            m = Filter(self.data, self.config)
            np.testing.assert_allclose(
                m.predict("new", 0, 0), models(self.counts, 0.02, 60)[mode].ravel()
            )
