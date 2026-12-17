# Baseball | Pitch lab

A reproducible baseball state-space simulator and pitch recognition experiment.
Python 3.11+ standard library for the default game. Tested on Python 3.12. Statistical experiments use NumPy and SciPy. The manuscript uses Matplotlib. Run commands from this directory.

**Research edition** · [Manuscript](paper/pitch-lab.pdf) · [Experiment guide](RESEARCH.md) · [Configuration](study.toml) · [Julia backend](julia/infer.jl)

The current study compares five models across twelve repeated holdouts.
The by-type fit gives the lowest mean log loss. The full joint model remains
the original simulation default to preserve the seed-27 game. Select
`--config scenarios/conditional.toml` to use the by-type fit. The separate
evaluation below reproduces the first edition’s single holdout.

```sh
python -m unittest -v
python game.py --seed 27 > game.jsonl
python replay.py < game.jsonl > game.html
python game.py --seed 27 --limit 1 --full > joint.jsonl
python game.py --classic --park '{"wind_out_mph":10,"fence_ft":370}' > windy.jsonl
```

Open game.html locally. Choose the same pitch from the batter, pitcher and
catcher perspectives. For the first pitch of seed 27 the batter observes an
FT cue near 97 mph and revises the probability of a strike-zone crossing from
47.9% to 17.7%. The simulated delivery is 89 mph and outside. Changing the
agent reveals different information about that same delivery.

## Data contract

Each JSON line contains a zero-based event index, seed, park, before/after
states, scored event and runs. Steal attempts can occur between pitches.
The viewer steps through pitches only. The log keeps every event. Check
the last after.final flag when using a limit (default 2000 events).
Team 0 is away and 1 is home. Bases are first through third, null if empty.
Pitcher and batter identifiers are fictional. The lineup uses a designated
hitter abstraction. Fielders 3–9 follow baseball position numbering.

Call, intent and cell use [type, speed bin, x bin, z bin]. Pitch and cue use
[type, mph, horizontal feet, height feet]. Coordinates follow Statcast
catcher view. Zero-based bins increase left to right and low to high.
Exact cutpoints enter the upper bin. Outer bins are open ended.

| Axis | Cutpoints | Synthetic representatives |
|---|---|---|
| Speed | 80, 86, 92, 96 | 77, 83, 89, 94, 98 |
| x | −0.83, −0.28, 0.28, 0.83 | −1.3, −0.55, 0, 0.55, 1.3 |
| z | 1.5, 2.17, 2.83, 3.5 | 1, 1.83, 2.5, 3.17, 4 |

CH changeup, CU curve, FC cutter, FF four-seam, FS splitter, FT two-seam,
KC knuckle curve, SI sinker and SL slider. FT and SI retain source labels.
Each agent has prior and posterior marginals, zone mass, joint entropy in
nats, private cue, free energy and surprise. Use --full for joint arrays in
lexicographic order over sorted type, speed, x and z (z fastest). To predict
a swing use only available pre-decision fields. The complete log contains
private information, ground truth and outcomes.

## Calibration and replication

The packaged aggregates use all 4,220 rows of the public
[pybaseball test fixture](https://github.com/jldbc/pybaseball/blob/e588989359059ba04a510cc12aefa972f0a715d6/tests/pybaseball/data/statcast_test_data.csv).
SHA-256 b0256f172908364db6922ef681bac6162bb527d1f20b3f19d40dba2ef3eadb6f.
The source has computed pitch fields and lacks game, date and player context.
We treat v0 as speed in mph. Counts drive the model. Means are diagnostics.
Raw records are excluded. This convenience sample cannot establish league
or season representativeness.

```sh
curl -fsSL https://raw.githubusercontent.com/jldbc/pybaseball/e588989359059ba04a510cc12aefa972f0a715d6/tests/pybaseball/data/statcast_test_data.csv -o pitches.csv
sha256sum pitches.csv
python pitches.py pitches.csv > refit.json
python evaluate.py pitches.csv
python game.py --fit refit.json --seed 27 > refit.jsonl
```

Other CSVs need pitch_type, release_speed (or v0), plate_x, plate_z. The fitter
counts missing and implausible rows as rejected. Supply at least two types.
The GNN projection is pinned to the packaged nine-type fit.

For the first edition we fixed the type vocabulary and bins, randomly split individual
counts with seed 27, and refit on 3,406 pitches. On 814 held-out pitches the
mean negative log probability was 6.040 nats for joint cells versus 6.613
for the product of their marginals. Lower is better. The paired difference
was 0.573 nats (naive standard error 0.041 assuming independent pitches).
This evaluates neutral pitch density only. Pitcher overlap and temporal
dependence cannot be excluded. See evaluation.json and MODEL.md.

## Checks and boundaries

Seed 27 completed nine innings, away 11 to home 2, 321 pitches and two
between-pitch events. This is a reproducibility example. It provides no
estimate of expected scoring. The simulator uses simplified rules, assumed
perception and heuristic tactics. Read MODEL.md before making scientific claims.
