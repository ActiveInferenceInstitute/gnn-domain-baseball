from math import isfinite
from pathlib import Path

import tomllib

DEFAULT = Path(__file__).with_name("study.toml")


def load(path=DEFAULT):
    config = tomllib.loads(DEFAULT.read_text())
    for section, values in tomllib.loads(Path(path).read_text()).items():
        if section not in config or set(values) - set(config[section]):
            raise ValueError(f"unknown parameters in {section}")
        config[section].update(values)
    s, r, f, p = (config[k] for k in ("study", "recovery", "filter", "policy"))
    if config["game"]["density"] not in (
        "joint",
        "conditional",
        "spatial",
        "pooled",
        "independent",
    ):
        raise ValueError("unknown density")
    c = config["contact"]
    if (
        min(c["exit_sd"], c["angle_sd"]) <= 0
        or len(c["hit_weights"]) != 3
        or min(c["hit_weights"]) < 0
        or sum(c["hit_weights"]) <= 0
    ):
        raise ValueError("contact distribution")
    if any(
        not 0 <= c[k] <= 1
        for k in ("hit", "double_play", "base", "hbp", "strike_threshold")
    ):
        raise ValueError("contact probability")
    for section in config.values():
        for value in section.values():
            if (
                isinstance(value, str)
                and section is config["game"]
                and value == section["density"]
            ):
                continue
            if not all(
                isfinite(x) for x in (value if isinstance(value, list) else [value])
            ):
                raise ValueError("nonfinite parameter")
    if any(
        not 0 < x < 1
        for x in (s["test_fraction"], s["level"], f["accuracy"], f["persistence"])
    ):
        raise ValueError("expected open probability")
    for k in ("accept", "steal_attempt", "steal_success", "foul"):
        if not 0 <= p[k] <= 1:
            raise ValueError(k)
    if not 0 <= config["park"]["error_rate"] <= 1:
        raise ValueError("error rate")
    for hit, v, x in config["observers"].values():
        if not (0 < hit < 1 and min(v, x) > 0):
            raise ValueError("observer")
    for k in ("command_sd", "velocity_sd", "starter_limit", "reliever_limit"):
        if p[k] <= 0:
            raise ValueError(k)
    if (
        min(
            p[k]
            for k in ("history_weight", "fastball_tilt", "breaking_tilt", "fatigue_sd")
        )
        < 0
    ):
        raise ValueError("negative weight")
    if (
        len(r["prior"]) != 2
        or min(*r["prior"], s["cell_mass"], s["pool_strength"]) <= 0
    ):
        raise ValueError("prior")
    if (
        type(f["grid_size"]) != int
        or f["grid_size"] < 2
        or not f["states"]
        or not r["sizes"]
        or min(f["states"]) < 2
    ):
        raise ValueError("grid")
    for x in (
        *r["sizes"],
        *f["states"],
        s["repeats"],
        r["draws"],
        r["replicates"],
        f["steps"],
        f["timings"],
        config["game"]["limit"],
    ):
        if type(x) != int or x <= 0:
            raise ValueError("positive integer required")
    return config
