"""Prior predictive recovery and simulation-based calibration."""

import numpy as np
from scipy.stats import beta


def recover(cfg, level, rng):
    a, b = cfg["prior"]
    for n in cfg["sizes"]:
        truth = rng.beta(a, b, cfg["replicates"])
        y = rng.binomial(n, truth)
        u, v = a + y, b + n - y
        lo, hi = beta.interval(level, u, v)
        # Given the truth, a posterior sample falls below it with probability CDF(truth).
        ranks = rng.binomial(cfg["draws"], beta.cdf(truth, u, v))
        for i, t in enumerate(truth):
            yield dict(
                label=f"sim{n}_{i}",
                n=n,
                y=int(y[i]),
                a=a,
                b=b,
                truth=float(t),
                mean=float(u[i] / (u[i] + v[i])),
                low=float(lo[i]),
                high=float(hi[i]),
                covered=int(lo[i] <= t <= hi[i]),
                rank=int(ranks[i]),
            )


def aggregate(rows):
    for n in sorted({r["n"] for r in rows}):
        group = [r for r in rows if r["n"] == n]
        err = np.array([r["mean"] - r["truth"] for r in group])
        yield dict(
            n=n,
            reps=len(group),
            bias=float(err.mean()),
            rmse=float(np.mean(err**2) ** 0.5),
            coverage=float(np.mean([r["covered"] for r in group])),
            width=float(np.mean([r["high"] - r["low"] for r in group])),
        )
