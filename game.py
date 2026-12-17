"""Event-sourced game simulator. Team 0 visits team 1."""

import argparse
import json
import math
import random
from dataclasses import asdict, dataclass, field
from pathlib import Path

from pitches import CENTERS, Filter, normalize
from settings import DEFAULT, load


@dataclass
class Game:
    inning: int = 1
    side: int = 0
    outs: int = 0
    balls: int = 0
    strikes: int = 0
    bases: list = field(default_factory=lambda: [None] * 3)
    score: list = field(default_factory=lambda: [0, 0])
    order: list = field(default_factory=lambda: [0, 0])
    workload: list = field(default_factory=lambda: [0, 0])
    bullpen: list = field(default_factory=lambda: [0, 0])
    final: bool = False
    automatic_runner: bool = True

    def hitter(self, offset=0):
        return f"{self.side}-B{(self.order[self.side] + offset) % 9}"

    def apply(self, event):
        if self.final:
            raise ValueError("game over")
        s = self.side
        end = True
        runs = 0
        if event == "ball":
            if self.balls == 3:
                event = "walk"
            else:
                self.balls += 1
                end = False
        elif event in ("called", "miss"):
            if self.strikes == 2:
                event = "strikeout"
            else:
                self.strikes += 1
                end = False
        elif event == "foul":
            self.strikes = min(2, self.strikes + 1)
            end = False
        if event in ("walk", "hbp"):
            carry = self.hitter()
            for i in range(3):
                self.bases[i], carry = carry, self.bases[i]
                if carry is None:
                    break
            runs = int(carry is not None)
        elif event in ("single", "double", "triple", "homer", "error"):
            n = dict(single=1, double=2, triple=3, homer=4, error=1)[event]
            moved = [None] * (n - 1) + [self.hitter()] + self.bases
            runs = sum(b is not None for b in moved[3:])
            self.bases = moved[:3]
        elif event in ("out", "strikeout", "sac_fly", "double_play"):
            if event == "double_play":
                if self.outs == 2 or self.bases[0] is None:
                    raise ValueError(event)
                self.bases[0] = None
                self.outs += 1
            if event == "sac_fly":
                if self.outs == 2 or self.bases[2] is None:
                    raise ValueError(event)
                runs = 1
                self.bases[2] = None
            self.outs += 1
        elif event in ("steal", "caught"):
            if not self.bases[0] or self.bases[1]:
                raise ValueError(event)
            if event == "steal":
                self.bases[1] = self.bases[0]
            else:
                self.outs += 1
            self.bases[0] = None
            end = False
        elif end:
            raise ValueError(event)
        if end:
            self.order[s] = (self.order[s] + 1) % 9
            self.balls = self.strikes = 0
        if s and self.inning >= 9 and event != "homer":
            runs = min(runs, max(0, self.score[0] + 1 - self.score[1]))
        self.score[s] += runs
        away, home = self.score
        if self.inning >= 9 and (
            (s and home > away)
            or (self.outs == 3 and (home > away or (s and home < away)))
        ):
            self.final = True
        elif self.outs == 3:
            self.inning += s
            self.side = 1 - s
            self.outs = self.balls = self.strikes = 0
            auto = self.automatic_runner and self.inning > 9
            self.bases = [None, self.hitter(-1) if auto else None, None]
        return event, runs


@dataclass
class Park:
    wind_out_mph: float = 0
    temp_f: float = 72
    altitude_ft: float = 0
    fence_ft: float = 390
    error_rate: float = 0.016


def play(g, model, rng, park, full=False):
    if g.final:
        raise ValueError("game over")
    policy = model.policy
    c = model.config["contact"]
    before = asdict(g)
    defense = 1 - g.side
    if g.bases[0] and not g.bases[1] and rng.random() < policy["steal_attempt"]:
        event, runs = g.apply(
            "steal" if rng.random() < policy["steal_success"] else "caught"
        )
        return dict(before=before, event=event, runs=runs, after=asdict(g))
    if g.workload[defense] >= (
        policy["starter_limit"] if not g.bullpen[defense] else policy["reliever_limit"]
    ) and not (g.balls or g.strikes):
        g.bullpen[defense] += 1
        g.workload[defense] = 0
    pitcher = f"{defense}-P{g.bullpen[defense]}"
    fatigue = g.workload[defense] / 100
    g.workload[defense] += 1
    key = pitcher, g.balls, g.strikes
    base = model.predict(*key)
    indices = range(len(base))
    call = rng.choices(indices, base)[0]
    # Catcher's private call, pitcher acceptance or shake-off, then command noise.
    intended = (
        call if rng.random() < policy["accept"] else rng.choices(indices, base)[0]
    )

    def command(target):
        kind = model.states[target][0]
        v, x, z = model.coords[target]
        sd = policy["command_sd"] + policy["fatigue_sd"] * fatigue
        return normalize(
            [
                0.001 * p
                + (k == kind)
                * math.exp(
                    -0.5
                    * (
                        ((a - v + fatigue) / policy["velocity_sd"]) ** 2
                        + ((b - x) / sd) ** 2
                        + ((c - z) / sd) ** 2
                    )
                )
                for (k, *_), (a, b, c), p in zip(model.states, model.coords, base)
            ]
        )

    execution = command(intended)
    truth = rng.choices(indices, execution)[0]
    kind, *_ = model.states[truth]
    v, x, z = model.coords[truth]
    agents = {
        "pitcher": pitcher,
        "catcher": f"{defense}-C",
        "batter": g.hitter(),
        "umpire": "plate",
        **{f"fielder{i}": f"{defense}-F{i}" for i in range(3, 10)},
        **{f"runner{i + 1}": b for i, b in enumerate(g.bases) if b},
    }
    beliefs = {}
    for label, identity in agents.items():
        role = label.rstrip("0123456789")
        prior = base
        if role == "pitcher":
            prior = execution
        elif role == "catcher":
            prior = [
                policy["accept"] * a + (1 - policy["accept"]) * b
                for a, b in zip(command(call), base)
            ]
        beliefs[label] = dict(
            id=identity, **model.observe(rng, role, prior, truth, full)
        )
    bat = beliefs["batter"]["posterior"]
    catch = beliefs["catcher"]["posterior"]
    ump = beliefs["umpire"]["posterior"]
    expected = sum(CENTERS[0][i] * p for i, p in bat["mph"].items())
    swing_p = 1 / (
        1
        + math.exp(
            -policy["swing_intercept"]
            - policy["swing_zone"] * bat["zone"]
            - policy["swing_strike"] * g.strikes
            - policy["swing_ball"] * g.balls
        )
    )
    swing = rng.random() < swing_p
    contact = None
    if not swing:
        if abs(x) > c["hbp_offset"] and rng.random() < c["hbp"]:
            outcome = "hbp"
        else:
            outcome = (
                "called"
                if ump["zone"] + c["framing"] * (catch["zone"] - 0.5)
                > c["strike_threshold"]
                else "ball"
            )
    elif rng.random() > c["base"] - c["timing"] * abs(v - expected) - c[
        "recognition"
    ] * (1 - bat["type"][kind]) - c["lateral"] * abs(x):
        outcome = "miss"
    elif rng.random() < policy["foul"]:
        outcome = "foul"
    else:
        ev = rng.gauss(c["exit_mean"] - abs(v - expected), c["exit_sd"])
        angle = rng.gauss(c["angle_mean"], c["angle_sd"])
        spray = rng.uniform(-45, 45)
        distance = max(
            0,
            c["carry"] * ev
            - c["loft"] * (angle - c["optimum"]) ** 2
            + c["wind"] * park.wind_out_mph
            + c["temperature"] * (park.temp_f - 72)
            + c["elevation"] * park.altitude_ft,
        )
        fielder = (7 if angle > 12 else 3) + int(
            (spray + 45) / 90 * (3 if angle > 12 else 4)
        )
        fielder = min(fielder, 9 if angle > 12 else 6)
        readiness = beliefs[f"fielder{fielder}"]["posterior"]["type"][kind]
        contact = dict(
            exit_mph=ev,
            angle_deg=angle,
            spray_deg=spray,
            carry_ft=distance,
            fielder=fielder,
        )
        if distance >= park.fence_ft and angle > 10:
            outcome = "homer"
        elif rng.random() < park.error_rate:
            outcome = "error"
        elif (
            rng.random()
            < c["hit"] + c["exit_bonus"] * (ev - 90) - c["defense"] * readiness
        ):
            outcome = rng.choices(["single", "double", "triple"], c["hit_weights"])[0]
        elif (
            g.outs < 2 and g.bases[0] and angle < 6 and rng.random() < c["double_play"]
        ):
            outcome = "double_play"
        elif g.outs < 2 and g.bases[2] and distance > c["sac_distance"] and angle > 15:
            outcome = "sac_fly"
        else:
            outcome = "out"
    event, runs = g.apply(outcome)
    model.memory[key][truth] += 1
    return dict(
        before=before,
        call=model.states[call],
        intent=model.states[intended],
        pitch=[kind, v, x, z],
        cell=model.states[truth],
        beliefs=beliefs,
        swing_p=swing_p,
        swing=swing,
        contact=contact,
        outcome=outcome,
        event=event,
        runs=runs,
        after=asdict(g),
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--seed", type=int)
    parser.add_argument("--limit", type=int)
    parser.add_argument("--fit", default=Path(__file__).with_name("empirical.json"))
    parser.add_argument("--park", type=json.loads, default={})
    parser.add_argument("--full", action="store_true")
    parser.add_argument("--classic", action="store_true")
    parser.add_argument("--config", default=DEFAULT)
    args = parser.parse_args()
    cfg = load(args.config)
    if args.seed is None:
        args.seed = cfg["study"]["seed"]
    if args.limit is None:
        args.limit = cfg["game"]["limit"]
    rng = random.Random(args.seed)
    model = Filter(json.loads(Path(args.fit).read_text()), cfg)
    g = Game(automatic_runner=cfg["game"]["automatic_runner"] and not args.classic)
    park = Park(**(cfg["park"] | args.park))
    for t in range(args.limit):
        print(
            json.dumps(
                dict(
                    t=t,
                    seed=args.seed,
                    park=asdict(park),
                    **play(g, model, rng, park, args.full),
                ),
                separators=(",", ":"),
            )
        )
        if g.final:
            break
