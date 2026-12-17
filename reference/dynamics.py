"""Exact filtering for a persistent categorical pitch process with redraws."""

from time import perf_counter_ns

import numpy as np


def simulate(p, rho, hit, t, rng):
    k = len(p)
    h = rng.choice(k, p=p)
    states = []
    cues = []
    for _ in range(t):
        if rng.random() > rho:
            h = rng.choice(k, p=p)
        states.append(h)
        cues.append(h if rng.random() < hit else (h + rng.integers(1, k)) % k)
    return np.array(states), np.array(cues)


def forward(p, rho, hit, cues, dense=False):
    q = p.copy()
    miss = (1 - hit) / (len(q) - 1)
    if dense:
        transition = rho * np.eye(len(q)) + (1 - rho) * p[:, None]
    else:
        refresh = (1 - rho) * p
    log_z = 0.0
    estimates = []
    for y in cues:
        q = transition @ q if dense else rho * q + refresh
        value = q[y] * hit
        q *= miss
        q[y] = value
        z = q.sum()
        log_z += np.log(z)
        q /= z
        estimates.append(int(q.argmax()))
    return q, log_z, np.array(estimates)


def benchmark(cfg, rng):
    for k in cfg["states"]:
        p = rng.dirichlet(np.ones(k))
        rho, hit = cfg["persistence"], cfg["accuracy"]
        truth, y = simulate(p, rho, hit, cfg["steps"], rng)

        def run(dense):
            return forward(p, rho, hit, y, dense)

        fast, slow = run(False), run(True)
        np.testing.assert_allclose(fast[0], slow[0], atol=1e-12)
        np.testing.assert_allclose(fast[1], slow[1], atol=1e-10)
        for rep in range(cfg["timings"]):
            for dense in (bool(rep % 2), not bool(rep % 2)):
                start = perf_counter_ns()
                q, z, pred = run(dense)
                elapsed = perf_counter_ns() - start
                yield dict(
                    k=k,
                    steps=len(y),
                    rep=rep,
                    method="dense" if dense else "structured",
                    transition_flops=len(y) * (2 * k * k - k if dense else 2 * k),
                    transition_bytes=8 * (k * k if dense else k),
                    elapsed_ms=elapsed / 1e6,
                    accuracy=float(np.mean(pred == truth)),
                    log_evidence=float(z),
                    max_delta=float(abs(slow[0] - fast[0]).max()),
                )


def persistence_posterior(p, cues, hit, grid_size=101):
    """Uniform discrete prior on repeat probability. Truth never enters this fit."""
    grid = np.linspace(0, 1, grid_size)
    ll = np.array([forward(p, r, hit, cues)[1] for r in grid])
    mass = np.exp(ll - ll.max())
    mass /= mass.sum()
    return [
        dict(rho=float(r), log_likelihood=float(l), posterior=float(m))
        for r, l, m in zip(grid, ll, mass)
    ]
