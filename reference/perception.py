"""Recover cue-channel parameters from paired delivery and observer readings."""

import json
from collections import defaultdict
from math import sqrt

from scipy.stats import chi2

from density import summary


def noise(values, level):
    # Known zero bias, iid Gaussian errors with a common variance.
    n = len(values)
    ss = sum(x * x for x in values)
    lo, hi = chi2.interval(level, n)
    return [sqrt(ss / n), sqrt(ss / hi), sqrt(ss / lo)]


def estimate(lines, level):
    groups = defaultdict(list)
    for line in lines:
        row = json.loads(line)
        if "pitch" not in row:
            continue
        k, v, x, z = row["pitch"]
        for label, agent in row["beliefs"].items():
            j, w, u, h = agent["cue"]
            groups[label.rstrip("0123456789")].append(
                (int(j == k), w - v, u - x, h - z)
            )
    for role, group in sorted(groups.items()):
        hits, dv, dx, dz = zip(*group)
        rate = summary(dict(label=role, n=len(group), y=sum(hits), a=1, b=1), level)
        for name, errors in [("speed", dv), ("position", dx + dz)]:
            rate[name], rate[name + "_low"], rate[name + "_high"] = noise(errors, level)
        yield rate
