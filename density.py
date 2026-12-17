"""Exchangeable pitch fits on a shared finite support."""

import numpy as np
from scipy.stats import beta


def table(data):
    kinds = sorted(data["means"])
    counts = np.zeros((len(kinds), 5, 5, 5), dtype=np.int64)
    for k, v, x, z, n in data["counts"]:
        if min(v, x, z, n) < 0:
            raise ValueError("invalid pitch counts")
        counts[kinds.index(k), v, x, z] += n
    if counts.sum() != data["rows"] or counts.sum() < 3:
        raise ValueError("invalid row count")
    return kinds, counts


def models(counts, mass, pool):
    joint = (counts + mass) / (counts.sum() + mass * counts.size)

    def marginal(*axes):
        return joint.sum(
            axis=tuple(i for i in range(4) if i not in axes), keepdims=True
        )

    kind = marginal(0)
    independent = kind * marginal(1) * marginal(2) * marginal(3)
    conditional = marginal(0, 1) * marginal(0, 2) * marginal(0, 3) / kind**2
    spatial = marginal(0, 1) * marginal(0, 2, 3) / kind
    weight = counts.sum((1, 2, 3), keepdims=True)
    blend = (weight * joint + pool * spatial) / (weight + pool)
    return dict(
        independent=independent,
        conditional=conditional,
        spatial=spatial,
        joint=joint,
        pooled=blend,
    )


def compare(counts, cfg, rng):
    rows = []
    if (
        min(
            round(counts.sum() * cfg["test_fraction"]),
            round(counts.sum() * (1 - cfg["test_fraction"])),
        )
        < 1
    ):
        raise ValueError("empty split")
    for trial in range(cfg["repeats"]):
        test = rng.multivariate_hypergeometric(
            counts.ravel(), round(counts.sum() * cfg["test_fraction"])
        ).reshape(counts.shape)
        for name, q in models(
            counts - test, cfg["cell_mass"], cfg["pool_strength"]
        ).items():
            cross = (q * test).sum() / test.sum()
            rows.append(
                dict(
                    trial=trial,
                    model=name,
                    n=int(test.sum()),
                    nll=float(-(test * np.log(q)).sum() / test.sum()),
                    brier=float(1 + (q * q).sum() - 2 * cross),
                )
            )
    return rows


def rates(kinds, counts, cfg):
    """Beta marginals of the same Dirichlet posterior, including zone events."""
    for name, c in list(zip(kinds, counts)) + [("zone", counts[:, :, 1:4, 1:4])]:
        yield dict(
            label=name,
            n=int(counts.sum()),
            y=int(c.sum()),
            a=cfg["cell_mass"] * c.size,
            b=cfg["cell_mass"] * (counts.size - c.size),
        )


def summary(row, level):
    a, b = row["a"] + row["y"], row["b"] + row["n"] - row["y"]
    lo, hi = beta.interval(level, a, b)
    return dict(
        **row, mean=a / (a + b), sd=float(beta.std(a, b)), low=float(lo), high=float(hi)
    )
