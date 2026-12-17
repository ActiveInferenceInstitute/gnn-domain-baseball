# Reproduction and release

The target is the private repository ActiveInferenceInstitute/gnn-domain-baseball.
This draft has no public registration, official domain number, DOI or release tag.
The domain layout follows the Institute's ants and transit examples.
The Julia backend and local study interface are specific to baseball.
See [methods.lock.json](../methods.lock.json) for the exact sources.

1. Instantiate the root Julia project and run `sh run.sh check`.
2. Run `sh run.sh full runs/seed27` and check complete_game in manifest.json.
3. Replay with `sh run.sh simulate runs/replay settings/study.toml data/empirical.json runs/seed27/draws.jsonl`.
4. Compare events.jsonl and vectors.f64 byte for byte. Status labels differ between sampled and observed sites.
5. Run `python3 tools/report.py runs/seed27` with Matplotlib to regenerate the paper and compact evidence from the audited run.
6. Use `python3 tools/view.py runs/seed27 > runs/seed27/view.html` for the offline inspector.

Raw trace files remain outside Git. The bundle preserves commits and local
branches. The source archive contains the default branch working tree.
The earlier manuscript and code under reference/ retain their original
assumptions and report different experiments.
