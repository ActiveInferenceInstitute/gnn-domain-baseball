# GNN Baseball

How much does a batter learn from a pitch in flight? This domain project for
[Generalized Notation Notation](https://github.com/ActiveInferenceInstitute/Generalized_Notation_Notation)
follows a game from catcher call through delivery, observation, decision and scoring.
Pitcher, catcher, batter, umpire, fielders and occupied bases each receive their own
sensory evidence. Each active observer maintains a joint distribution over
pitch type, speed, horizontal location and height.

[Read the illustrated report](paper/gnn-domain-baseball.pdf) ·
[Inspect the results](evidence/README.md) · [Run a study](docs/usage.md) ·
[Review the equations](models/KERNELS.md)

## Run locally

Use Julia 1.11.9 in the repository root. The project uses RxInfer 6.4.0.
The first load can take several minutes. Each simulation needs a fresh destination.

```sh
julia --project=. -e 'using Pkg; Pkg.instantiate()'
sh run.sh check
sh run.sh quick runs/quick
sh run.sh full runs/game
sh run.sh study primary runs/game
sh run.sh study second runs/game
python3 tools/view.py runs/game > runs/game/view.html
```

Open the standalone HTML file to inspect a node at any time step. See the
[replay procedure](docs/release.md) for byte comparisons and paper generation.

## What runs

* [Nine GNN modules](models/composition.toml) connect 302 named sites and 13 temporal bindings.
  [Julia](src/GNNBaseball.jl) compiles their typed ports, executes local RxInfer graphs,
  samples or conditions on observations, and audits the trace. Python handles visualization
  and optional historical data preparation.
* [Configuration](settings/study.toml) controls the park, game, policies, noise and contact.
  [Population counts](data/README.md) come from 4,220 measured pitches.
  Players, private beliefs and play outcomes in the report are simulated.
* The [primary study](studies/primary/discussion.md) compares the batter's prior and posterior.
  The [second study](studies/second/discussion.md) removes information from the type cue.
  Both score the same deliveries downstream of decisions. See [interpretation](studies/synthesis.md).
* Each step records predictions, errors, surprise, local variational free energy, entropy,
  KL divergence, operator, units and status. Inactive sites have null diagnostics.
  The [architecture](docs/architecture.md) and [formal scope](formal/README.md) describe
  directed filtering and the limits of local evidence.

The [earlier experiments](reference/README.md) include calibration, computational scaling
and a longer manuscript using a different engine. Their measurements apply to that version.
The checked-in report and evidence describe the archived seed-27 run, not a new
measurement under the current runtime. The [methods lock](methods.lock.json)
records the active runtime and the upstream GNN and fep_formal snapshots.
