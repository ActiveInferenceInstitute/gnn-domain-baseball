# From a GNN document to a decision

The [composition](../models/composition.toml) names nine modules in causal
order. [The compiler](../src/graph.jl) checks the port names, dimensions,
units, connection sets, initial state, lag bindings and private belief
inputs. Evaluation modules cannot feed the action path or next event.
[The operator dictionary](../models/KERNELS.md) defines the mathematical laws.

```mermaid
flowchart TD
  P[Empirical counts and settings] --> C[Context and game memory]
  C --> B[Catcher call and delivered pitch]
  B --> A[Pitcher, catcher, batter and umpire]
  B --> F[Fielders]
  B --> R[Occupied bases]
  F --> D[Decision and contact]
  A --> D
  D --> S[Scoring and transition]
  S -->|lagged state| C
  A --> E[Paired evaluation]
  B -->|hidden truth for scoring| E
  R --> T[Trace]
  E --> T
  S --> T
```

Every site runs the same local RxInfer graph. BaseballLaw converts ordered
parent values into a predictive law. CueEvidence returns a log likelihood
for private beliefs and the multiplicative identity elsewhere. A dedicated
BayesBase product normalizes probabilities in log space. Julia draws or
clamps the returned predictive variates, records the result and hands it to
the next site. Only lagged outputs persist. Scores are calculated after
decisions, so evaluating another observer never changes the realized play.

A full event includes 302 sites. Fourteen possible agents each receive a
joint distribution over 1,125 cells. A fifteenth posterior is an evaluation
control. Empty bases and skipped actions still have rows with null values.
The audit recomputes posteriors independently from the private inputs,
checks transition continuity and verifies artifact digests.

This is a project-specific typed GNN profile. Stock upstream GNN validates
the documents. The Julia interpreter supplies the domain operators. The
engine performs directed filtering. It cannot recover an entire game's
joint posterior retrospectively. See [the formal boundary](../formal/README.md).
