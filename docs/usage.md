# Running GNN Baseball

Run commands from the project root with Julia 1.11.9.

## Reproduce the simulation

Use Julia 1.11.9 and the committed project manifest. From this directory:

```sh
julia --project=. -e 'using Pkg; Pkg.instantiate()'
./run.sh simulate runs/game
./run.sh audit runs/game
./run.sh simulate runs/replay settings/study.toml data/empirical.json runs/game/draws.jsonl
cmp runs/game/events.jsonl runs/replay/events.jsonl
cmp runs/game/vectors.f64 runs/replay/vectors.f64
python3 tools/view.py runs/game > runs/game/view.html
```

Open view.html locally in a current browser with DecompressionStream support.
The standalone viewer embeds the scalar trace, parents, diagnostics and
vector offsets. The archive includes the full vectors. The first Julia load
can take several minutes. The tested environment used Julia flags
`--compiled-modules=existing -O0` with a warm RxInfer session.

Use fresh output folders. `simulate` arguments are output folder, optional TOML overrides,
optional four-way count JSON and optional observation JSONL. With observations,
one line is one event. For example, a line containing
`{"delivery":487,"batter_cue_mph":94.5}` conditions those sites, samples
other active stochastic sites, and computes the private posteriors. Use an
empty object for a fully simulated step. A supplied site must be stochastic,
active and supported. No future cues enter past states. A short input yields a
partial trace. See complete_game in the manifest.

```sh
./run.sh simulate runs/short settings/quick.toml
./run.sh simulate runs/conditional settings/conditional.toml
./run.sh simulate runs/dim settings/low_visibility.toml
sh run.sh check
./check_gnn.sh /path/to/Generalized_Notation_Notation
```

`check_gnn.sh` requires a local checkout of
`ActiveInferenceInstitute/Generalized_Notation_Notation` at the exact commit
and origin repository recorded in `methods.lock.json`. The checkout must have
a clean worktree (no modified or untracked files), and its `origin` remote must
resolve to the recorded repository; otherwise the script reports the mismatch
and exits nonzero.

The game reads park, game, contact, policy and observers from study.toml
along with seed, cell_mass and pool_strength.  The count
input holds 4,220 measured pitches, with nine fixed types and 5×5×5 bins.
For provenance see [the original data notes](../data/README.md).
All player identities, private judgments and outcomes in the example are
synthetic. The historical aggregate alone cannot identify perception.

## Format Julia files

The local `julia-format` pre-commit hook runs JuliaFormatter from the isolated project environment in `format/`, with JuliaFormatter pinned exactly to `2.15.0` in `format/Project.toml`, so no global JuliaFormatter install is needed. The hook instantiates that environment on first use; to prepare it ahead of time, run:

```sh
julia --project=format -e 'using Pkg; Pkg.instantiate()'
pre-commit run --files src/GNNBaseball.jl
```

## Edit or compose a model

The runtime reads models/composition.toml in order. Each imported port must
match a previously produced name, width and unit. Every equation must have
one producer and its operands must agree with the connection list. Lag
bindings close the temporal loop after the event. The ordered argument list
matters. An equation uses a named kernel from src/kernels.jl. Edit the
documents directly for an experiment or point GNNBaseball.simulate at a
different directory using its dir keyword. Observer cue and prior ports are checked against the role of the belief node. No Markdown code is evaluated. Kernel semantics are project-specific.

scripts/compose.jl is the authoring template for repeated actor blocks.
Running it explicitly rewrites the nine canonical documents and their
composition file. It is never called by the simulator. Edit the template
first if you want to regenerate all actors together. A new operator requires
a Julia rule, a documented contract and tests. Strict GNN validation checks
syntax. The Julia compiler checks cross-module bindings. The tests and
trace audit check execution separately.

## Trace schema

- manifest.json contains versions, seed, configuration, code, data and model
  hashes, trace hashes, state order, units, operator names, parents, lag map,
  initial values, event and type codebooks, and run totals.
- events.jsonl records the event index, side, inning, delivery, resolved play,
  runs, resulting score and terminal flag.
- nodes.jsonl contains a row per (t, node), including inactive gates.
  The five statuses are deterministic, sampled, observed, inferred and inactive.
  Each row carries module, operator, unit, value, prediction, prediction_error,
  surprise, log_evidence, vfe, energy, entropy, kl, vfe_gap and innovation.
- vectors.f64 stores longer arrays as little-endian Float64, deduplicated
  by content. A JSON object with offset and length gives a zero-based byte
  position and element count. Short arrays are inline. The probe below
  recovers the first batter posterior from a run.

```julia
using JSON
rows = (JSON.parse(line) for line in eachline("runs/game/nodes.jsonl"))
r = first(r for r in rows if r["node"] == "batter_belief" && r["status"] == "inferred")
v = r["value"]
q = open("runs/game/vectors.f64") do io
    seek(io, v["offset"])
    reinterpret(Float64, ltoh.(read!(io, Vector{UInt64}(undef, v["length"]))))
end
@assert sum(q) ≈ 1
```

## What the diagnostics mean

All logs are natural. Every term is local and conditional on upstream values.
Never add the agent free energies and world likelihoods as a game score.

| Site | Prediction error | Surprise and free energy |
|---|---|---|
| Latent belief | L2 distance from prior to posterior. Innovation separately records pre-update cue residuals for type, mph, x and z | S = −log Z. F = E_q[−log p(h,o)] − H(q). KL is posterior versus prior. F−S checks inference. |
| Categorical sample or observation | L2 distance from predicted probabilities to observed one-hot vector | Negative log mass. Local F equals S because the realized variable is fixed. Entropy is predictive. |
| Binary or continuous sample or observation | Signed observation minus predictive mean | Negative log mass or density. Entropy is predictive. Density scores depend on units and can be negative. |
| Deterministic or exogenous | Zero by construction | Zero conditional cost under the point-mass convention. This does not measure forecasting skill. |
| Inactive | Null | Null. Inactivity is distinct from evidence with zero surprise. |

For a private belief, the predicted type cue is the prior type margin passed
through the observer's confusion channel. The innovation subtracts it from
the one-hot cue. Speed and coordinate innovations subtract prior expectations.
For world cue sites, prediction instead conditions on the delivered cell.
No player sees the true cell through the private innovation calculation.
