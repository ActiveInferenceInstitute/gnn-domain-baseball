# State, inference and evidence

## Synchronized upstream references

Both public main tips were read twice with matching results. These are
independent reference snapshots. No upstream changes are required.

| ActiveInferenceInstitute repository | Revision | Scope used |
|---|---|---|
| fep_formal | 1b128803b78468b0c1ac4dfb9ac1d29bd1dfa259 | docs/design/gnn-bridge/bridge-contract.md and lean/FepSketches/gnn_denotation.lean |
| GeneralizedNotationNotation | 8229f4d1d610fb5fed050059e45bba02ac54ca1c | docs/other/baseball_game_active_inference.md, input/gnn_files/multiagent/multi_agent_coordination.md and discrete/hmm_baseline.md under input/gnn_files |

Bridge v0.7 and its mirror in docs/other/fep_lean differ only in the two
lines identifying the canonical and mirror paths. The baseball example
outlines game factors and sonification. Here the primary observable is a
pitch, with explicit ordering from call to decision and a separate game
transition. The multi-agent example motivates private observations coupled
through a shared state. Joint state enumeration across an entire game is
avoided by factoring the persistent game state from the local pitch filter.

## Generative process

At event t the persistent state is (inning, side, outs, count, runner IDs,
scores, lineup cursors, pitcher workloads, bullpen indices, rule flags,
terminal flag, pitch history counts). The static environment includes wind
out, temperature, elevation, fence distance and fielding error probability.
For reproducibility retain the seed, fit, arguments and event history. The
before snapshot alone omits history counts and random generator state.

1. A runner on first with second open can attempt second. Otherwise check
   pitcher workload at a new plate appearance. Each pitching change creates
   a new history key. A reliever starts with the population distribution.
2. Form a neutral joint table over 9 × 5 × 5 × 5 = 1,125 cells. Add 0.02
   per cell, tilt by count and add 25 pseudo-counts per previously observed
   cell at this count for this pitcher. Normalize. The count multipliers and
   learning weight are hypotheses. History assumes public post-pitch feedback.
3. Draw catcher call c from that table. With probability 0.90 pitcher intent
   i equals c, otherwise redraw. Draw delivery h from a command kernel
   centered at i with speed loss and increased location variance from workload.
   Small population support prevents dogmatic zero probabilities. This
   kernel is synthetic and changes the delivered distribution.
4. Pitcher conditions on i. Catcher uses a 90/10 mixture of command at c
   and the public distribution, an approximation to marginalizing shake-offs.
   Batter, umpire, runners and fielders start with the public distribution.
   Each receives a separate noisy type cue and independent Gaussian readings
   of speed and both coordinates given h. SENSE in pitches.py specifies hit
   probabilities and measurement deviations. These are assumed, shared by
   role and unobserved in the fixture.
5. For agent a, q_a(h) ∝ prior_a(h) L_a(cue_a | h). Type errors split
   uniformly over other types. Log-space normalization preserves small
   probabilities. Zone mass sums interior x and z cells jointly. With
   J(h) = prior_a(h) L_a(cue_a | h), F(q) = Σ q log(q/J) equals
   KL(q || posterior) − log Σ J. The exact posterior sets the KL term
   to zero. The continuous cue terms use densities with respect to mph
   and feet, so surprise depends on units. In seed 27 the largest absolute
   difference between F and negative log evidence was 1.78e−15.
6. Batter swing probability uses posterior zone mass and count. Contact
   depends on speed error, recognized type mass and actual x. Taken pitches
   use umpire belief and a catcher framing term. Exit speed, angle and spray
   drive a heuristic carry model with park effects. The selected fielder's
   recognition enters hit probability. Runner beliefs are logged but steal
   attempts use a separate fixed policy. Apply the rules, then learn the
   revealed cell. No agent sees the outcome in its pre-decision posterior.

## What the bridge establishes

pitch.gnn.md is a two-state hidden Markov experiment. Collapse FF versus
all other types at neutral count before the call, discard continuous cues,
and independently reset each trial. D(FF) = (1346 + 125 × 0.02) /
(4220 + 1125 × 0.02). A[cue,state] uses the batter's 0.60 hit rate and
0.05 false FF probability. Both B[next,previous] columns are D.
Run `sh validate.sh /path/to/GeneralizedNotationNotation` with GNN's
dependencies available. Strict validation passed with eight variables and
eight connections. test_model.py checks mapping, column sums and both cue
updates numerically.

D corresponds to a finite law and A and B to finite kernels in the
FEP_Formal vocabulary. This passive slice omits C and E, so it does not
certify the action-bearing DiscreteConforms record. No Lean proof or
full-game GNN execution is claimed. Game policies use heuristics, with no
expected-free-energy optimization. Numerical agreement, parser acceptance
and empirical scoring answer separate questions.

## Scope for a fuller baseball model

| Layer | Implemented | Next identifiable extension |
|---|---|---|
| Rules | Counts, fouls, force walks, HBP, outs, hits, errors, sacrifices, double plays, steals, inning changes, walk-offs, automatic extra runner toggle | Replay play-by-play with explicit runner paths, force versus time plays, balks, wild pitches, dropped thirds, appeals, substitutions and walk-off scoring credit |
| Physics | Joint release speed and plate location bins, workload, weather and carry proxies | Fit trajectories from velocity, acceleration, spin, handedness and release point. Use batter-specific zones and directional park walls |
| Perception | Private role signals, shared history, count, call and intent | Separate pre-release, commitment, crossing and feedback times. Fit individual recognition with elicited forecasts, swing timing, eye tracking and catcher targets |
| Strategy | Swing, pitch selection, bullpen and steal heuristics | Fit run and win expectancy, action costs, coach signals and opponent adaptation. Compare utility-only and information-seeking policies out of sample |
| Evidence | Random pitch holdout, rule tests and finite projection | Split by future game and unseen player. Score log loss, calibration, count paths, runs and innings. Test posterior recovery on synthetic truth before interpreting beliefs |

Location and movement do not uniquely identify the sign, target or mental
state. Distinguishing poor command from an intentional chase pitch requires
extra observations or sensitivity analysis. Avoid attributing inferred
beliefs to actual players from these data.
