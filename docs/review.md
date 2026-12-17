# Historical review of the seven-module baseline

This document records commit 2802ba2. See [the current results](../evidence/README.md) for the nine-module edition.

## What changed

The prior edition described a two-state GNN recognition example and used
RxInfer for beta count estimates. Python chose the pitch, sampled sensory
signals, calculated the posterior, made decisions and advanced the game.
Those experiments remain under reference for reproducibility.

The new operational model has seven modules. A single event comprises the
context, battery, core observers, fielders, runners, actions and rule update.
The compiler reads 294 distinct node equations and 13 temporal bindings.
Physical variables, cue channels, probability vectors, partial observations,
history, identifiers, environment and settings are explicit. A vector counts
as one named node. In particular, a joint belief has 1,125 elements.

Each GNN equation invokes a local RxInfer model with a BaseballLaw factor
and a CueEvidence factor. The conditional is computed inside the former's
message rule. CueEvidence returns an identity message on sites with no local
evidence. For a belief, it computes a likelihood from that observer's cues.
The distribution returned by RxInfer determines the value passed onward.
Julia schedules these small graphs, samples or clamps stochastic sites,
carries temporal state and writes diagnostics. No Python runtime participates.

This design keeps an agent's later observations and another player's decisions
from flowing backwards into the agent's earlier beliefs. It does not infer
the joint posterior of all latent causes given a full game. It does not use
the generic upstream GNN-to-Julia renderer. This project implements a
restricted, typed GNN profile with its own operator dictionary. The earlier
FEP_Formal comparison is conceptual. No new formal proof is asserted.

## Issues found and corrected

- A valid single GNN file could still contain an incompatible temporal port.
  The local compiler caught two team vectors declared as scalars. The final
  bindings have width two. History uses a symbolic, growing dimension H.
- The standard categorical product floors entries in a 1,125-cell table.
  At the first pitcher update this produced an F−S discrepancy around
  3.37 × 10⁻⁷ nats. A local likelihood type now uses a log-space product.
  It does not modify other categorical products.
- An off-pitch event must leave history unchanged and emit explicit inactive
  rows for every cue and belief. A forced walk followed by a steal checks
  this and the runner identity on the next pitch.

## Verification ledger

The synthetic run at seed 27 ended with a two-run home run in the bottom
of the ninth, away 3, home 4. All 240 events were pitches. The separate
six-event test includes the steal. No empirical win prediction is implied.

| Check | Observed result |
|---|---|
| Upstream strict validation, GNN 8229f4d1d610fb5fed050059e45bba02ac54ca1c | 7 documents accepted |
| Julia tests | 9 composition, 27 predictive/rule, 5 evidence, 11 scenario assertions passed |
| Trace coverage | 240 × 294 = 70,560 rows |
| Status counts | 45,115 deterministic, 12,739 sampled, 2,810 inferred, 9,896 inactive |
| Independent posterior check | 2,810 updates, maximum absolute cell difference 3.33 × 10⁻¹⁵ |
| Maximum absolute F−S | 5.68 × 10⁻¹⁴ nats |
| Replaying 12,739 observed draws | Identical events.jsonl and vectors.f64 |
| Repeat simulation | Identical nodes.jsonl |

The audit uses direct likelihood multiplication rather than the production
log-domain product. It checks every vector reference, field order, lagged
value, score change, normalization and evidence identity. This establishes
internal consistency under the chosen equations. The likelihood model,
tactics and scoring rules still require external validation. Sensor parameters
are role-specific and fixed, and abrupt changes in strategy are only indirectly
represented by the history table. The game omits several official rules
such as balks, catcher interference and dropped third strikes. The history
grows with game length and the directed graph is rebuilt per site. Long
simulations can be costly in both storage and runtime.
