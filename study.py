"""Rebuild all statistical experiments with optional cross-backend checks."""

import os

for key in ("OPENBLAS_NUM_THREADS", "MKL_NUM_THREADS", "OMP_NUM_THREADS"):
    os.environ[key] = "1"
import argparse
import csv
import hashlib
import json
import platform
import subprocess
import sys
from pathlib import Path

import numpy as np
import scipy

from density import compare, models, rates, summary, table
from dynamics import benchmark, forward, persistence_posterior, simulate
from perception import estimate
from pitches import fit
from recovery import aggregate, recover
from settings import DEFAULT, load

ROOT = Path(__file__).resolve().parent


def write(path, rows):
    with path.open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=rows[0].keys(), lineterminator="\n")
        w.writeheader()
        w.writerows(rows)


def rxinfer(folder, rows, receipt=None):
    keys = ["label", "n", "y", "a", "b"]
    source = folder / "observations.csv"
    dest = folder / "rxinfer.csv"
    write(source, [{k: r[k] for k in keys} for r in rows])
    if receipt is None:
        subprocess.run(
            [
                "julia",
                "--compiled-modules=existing",
                "-O0",
                "--project=" + str(ROOT / "julia"),
                str(ROOT / "julia/infer.jl"),
                str(source),
                str(dest),
            ],
            check=True,
        )
    else:
        dest = receipt
    with dest.open() as f:
        data = list(csv.DictReader(f))
    errors = []
    for r, q in zip(rows, data, strict=True):
        if r["label"] != q["label"]:
            raise ValueError("mismatched rows")
        expected = summary({k: r[k] for k in keys}, 0.9)
        errors.extend(abs(float(q[k]) - expected[k]) for k in ["mean", "sd"])
    if not np.all(np.isfinite(errors)) or not max(errors) < 1e-9:
        raise ArithmeticError("backend disagreement")
    if receipt is not None:
        write(folder / "rxinfer.csv", data)
    return dict(rows=len(rows), version=data[0]["version"], max_error=max(errors))


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--config", default=DEFAULT)
    parser.add_argument("--data", type=Path, default=ROOT / "empirical.json")
    parser.add_argument("--out", type=Path, default=ROOT / "results")
    parser.add_argument("--cues", type=Path)
    backend = parser.add_mutually_exclusive_group()
    backend.add_argument("--rxinfer", action="store_true")
    backend.add_argument("--verify-receipt", type=Path)
    args = parser.parse_args()
    folder = args.out
    folder.mkdir(exist_ok=True, parents=True)
    cfg = load(args.config)
    s = cfg["study"]
    streams = np.random.SeedSequence(s["seed"]).spawn(4)
    split, cal, bench, synth = map(np.random.default_rng, streams)
    data = (
        fit(args.data)
        if args.data.suffix.lower() == ".csv"
        else json.loads(args.data.read_text())
    )
    kinds, counts = table(data)
    stats = list(rates(kinds, counts, s))
    empirical = [summary(r, s["level"]) for r in stats]
    if args.cues:
        with args.cues.open() as stream:
            channels = list(estimate(stream, s["level"]))
        if not channels:
            raise ValueError("no pitch cues")
        write(folder / "channels.csv", channels)
        stats.extend(channels)
    draws = list(recover(cfg["recovery"], s["level"], cal))
    scores = compare(counts, s, split)
    timings = list(benchmark(cfg["filter"], bench))
    for name, rows in [
        ("rates", empirical),
        ("scores", scores),
        ("recovery", draws),
        ("calibration", list(aggregate(draws))),
        ("timings", timings),
    ]:
        write(folder / (name + ".csv"), rows)
    probabilities = models(counts, s["cell_mass"], s["pool_strength"])
    np.savez_compressed(
        folder / "models.npz", kinds=kinds, counts=counts, **probabilities
    )
    # Persist a synthetic sequence from the empirical joint model and its noisy cues.
    f = cfg["filter"]
    p = probabilities["joint"].ravel()
    truth, cues = simulate(p, f["persistence"], f["accuracy"], f["steps"], synth)
    _, _, pred = forward(p, f["persistence"], f["accuracy"], cues)
    write(
        folder / "persistence.csv",
        persistence_posterior(p, cues, f["accuracy"], f["grid_size"]),
    )
    sequence = []
    for i, (t, y, h) in enumerate(zip(truth, cues, pred)):
        k, v, x, z = np.unravel_index(t, counts.shape)
        sequence.append(
            dict(
                step=i,
                truth=t,
                cue=y,
                estimate=h,
                kind=kinds[k],
                v_bin=v,
                x_bin=x,
                z_bin=z,
            )
        )
    write(folder / "sequence.csv", sequence)
    run = dict(
        config=cfg,
        source=args.data.name,
        sha256=hashlib.sha256(args.data.read_bytes()).hexdigest(),
        accepted=data["rows"],
        rejected=data["rejected"],
        python=sys.version.split()[0],
        numpy=np.__version__,
        scipy=scipy.__version__,
        platform=platform.platform(),
        threads=1,
        rxinfer=None,
    )
    if args.cues:
        run["cues_sha256"] = hashlib.sha256(args.cues.read_bytes()).hexdigest()
    if args.rxinfer or args.verify_receipt:
        run["backend_execution"] = "Julia" if args.rxinfer else "saved receipt"
        run["rxinfer"] = rxinfer(folder, stats + draws, args.verify_receipt)
    (folder / "run.json").write_text(json.dumps(run, indent=2) + "\n")
    print(run["accepted"], run["rxinfer"])


if __name__ == "__main__":
    main()
