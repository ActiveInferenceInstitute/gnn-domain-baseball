# Pitch Lab GNN operator dictionary

This project defines a directed, discrete-event GNN profile. Each document is
a typed port list, directed connection set and ordered equations. A node is a
scalar or one tensor, never an unnamed collection of Python game state. Every
equation produces a value via a two-factor RxInfer graph. The finite
conditional is defined by its operator, its ordered parents and the equations
below. The runtime consumes the Markdown. It does not evaluate arbitrary Julia
source from model documents.

## Types, support and identifiers

All transport values are Float64. Index and count sites have integral support.
Time t starts at one. Plate cells have index
1 + 125(k−1) + 25(v−1) + 5(x−1) + (z−1), with all four axes one-based.
Type order is CH, CU, FC, FF, FS, FT, KC, SI, SL. Speed representatives in
mph are 77, 83, 89, 94, 98. Horizontal feet from the catcher's view are
−1.3, −0.55, 0, 0.55, 1.3. Heights in feet are 1, 1.83, 2.5, 3.17, 4.
The fixed zone contains bins 2–4 on both spatial axes. The corresponding
interior cutpoints for raw input are (80,86,92,96), (−.83,−.28,.28,.83),
(1.5,2.17,2.83,3.5). Equality enters the higher bin.

Home and away arrays use away first. The side code is zero for visitors
and one for home. Bases run first to third, zero for empty. Order slots
are 0–8. Hitter IDs are 1 + 9 side + slot. Pitcher ID is 100 + twice the
bullpen index + defense. Catcher IDs are 30 + defense. Plate umpire is
40. Fielders are 50 + 10 defense + position for positions 3–9. Runner
identities follow the player on that base. The 14 Identity operators
use this ordering and gate on a pitch and on occupancy.

## Sources, dynamics and boundaries

Input supplies clock, density variant and the count tensor from the run
inputs. Parameter binds the first underscore-separated component to a TOML
section and the remainder to its key. All are observed point masses.
Lag reads the previous producer in composition.toml. At t=1 the numeric
values in context.gnn.md apply. Automatic comes from game.automatic_runner.
History begins with a single zero sentinel. H = 1 + 4 times the number of
completed deliveries. Learn appends (arm, balls, strikes, delivery) using
the pre-event count and leaves history unchanged on a steal. No equation
may read next_history in the current observer filters.

A null site is inactive. Unless a kernel explicitly resolves missing branches
(Learn and Resolve), an inactive parent propagates inactivity. Copy returns
its argument, Opposite and Complement return 1−x. Coin(g,p) is Bernoulli(p)
when g=1. Draw is categorical. All probabilities used by Bernoulli are
clipped to [0,1]. Every deterministic operation returns a point mass.

Attempt is Bernoulli with the configured probability if first is occupied
and second empty, else zero. Steal is gated by Attempt. Relieve compares the
defender's workload with the starter or reliever limit at a fresh count
on pitching steps only. Advance increments that bullpen index on a change.
Load resets the changed arm first and then adds one for a delivery. Fatigue
is the active pitcher's pre-delivery workload divided by 100. Hitter and
Pitcher use the ID rules above.

## Population, call and execution

Let C be the empirical counts, a the cell mass, W = sum(C) + 1125a and
J = (C+a)/W. Fit returns W times one of five normalized tensors. All
margins below are sums of J. The density codes follow this order.

1. Joint J.
2. Independent P(k)P(v)P(x)P(z).
3. Spatial P(k)P(v|k)P(x,z|k).
4. Conditional P(k)P(v|k)P(x|k)P(z|k).
5. Pooled [n(k)J + λ Spatial]/[n(k)+λ], with training type count n and
   configured shrinkage strength λ.

Forecast normalizes W times the chosen tensor multiplied by
1 + fastball_tilt balls I(k in FF,SI) + breaking_tilt strikes I(k in SL,CU,CH),
then augmented **before normalization** by history_weight times the previous
cell count for the same arm and count. Call is a draw from this law. Intent
equals the call on acceptance and otherwise redraws from the forecast.

Command for intended cell i assigns j unnormalized mass

    0.001 forecast[j] + I(k_j=k_i) exp(−0.5 D)
    D = ((v_j−v_i+fatigue)/velocity_sd)²
        + ((x_j−x_i)² + (z_j−z_i)²)/(command_sd+fatigue_sd fatigue)²

Normalize over j. Execution uses intent and target uses call. Delivery draws
from execution. Kind, Speed, Lateral and Height are table projections.
No cue is supplied to the opposite observer when generating a private prior.

## Local observation model and RxInfer messages

Each observer uses its own (h,σv,σx). Label has probability h on the true type
and (1−h)/8 elsewhere. Velocity and both Spatial nodes are conditionally
independent normal draws with mean equal to the true coordinate and standard
deviations σv, σx and σx. Prior selects execution for the pitcher, a mixture
acceptance × target + (1−acceptance) × forecast for the catcher, and forecast
for other observers. The catcher's shake-off component is an approximation.

For Bayes, the first factor emits Categorical(prior). CueEvidence sends a
log-likelihood message from the private observations. For candidate j,

    ℓ_j = log P(label|j) − 1.5 log(2π) − log(σv σx²)
          − 0.5 [((mph−v_j)/σv)² + ((x−x_j)²+(z−z_j)²)/σx²]
    L_j = log prior_j + ℓ_j
    log Z = max L + log sum exp(L−max L)
    q_j = exp(L_j−log Z)

The custom product uses max subtraction to avoid flooring tiny probabilities.
For other sites the evidence factor sends the multiplicative identity.
MarginalType, MarginalSpeed, MarginalX and MarginalZ sum q over all remaining
axes. MarginalZone sums the interior cells. Only the posterior returned
by RxInfer feeds subsequent actions. The true delivery is absent from all
Bayes parent lists. This is directed filtering, with no smoothing across
agents or time. Local evidence is allowed to update only its own site.

## Swing, contact and fielding

Expectation is the speed posterior dotted with the speed representatives.
Swing uses the logistic transform of intercept + zone_coef × zone +
strike_coef × strikes + ball_coef × balls. A taken pitch outside the HBP
offset has the configured HitByPitch probability. Call compares umpire_zone
+ framing × (catcher_zone−0.5) with strike_threshold on remaining takes.
For swings, Touch is Bernoulli with probability

    base − timing |speed−expected_speed|
         − recognition (1−batter_type[kind]) − lateral |x|.

A touch can go foul. A fair ball activates Exit and Angle, normal variates
with means exit_mean−|speed−expected_speed| and angle_mean and the configured
SDs. Spray is uniform on [−45,45]. Carry is the positive part of

    carry × exit_speed − loft (angle−optimum)² + wind × wind_out_mph
    + temperature (temp_f−72) + elevation × altitude_ft.

Field maps equal spray sectors to positions 7–9 for angles over 12 degrees
and 3–6 otherwise. Ready reads the selected fielder's posterior mass at the
true kind. HomeRun requires carry at least the fence distance and angle
above 10 degrees. Otherwise Misplay uses park error probability. Hit uses
hit + exit_bonus (exit_speed−90) − defense readiness. Bases samples normalized
single, double and triple weights. On an out with fewer than two previous
outs and a runner at first, DoublePlay has the configured probability when
angle < 6. Sacrifice requires no double play, fewer than two outs, third
occupied, distance above threshold and angle > 15.

## Rule transition

Resolve selects one active path in order of priority. Steal or caught,
taken pitch (HBP, called or ball), swing miss, foul, homer, error, hit
advancement, double play, sacrifice or routine out. Rules consumes that
event and the scoreboard. A fourth ball forces a walk. A third called
strike or miss ends the at-bat. Fouls cap strikes at two. A walk or HBP
forces only consecutive runners starting from first. Hits move all runners
by the hit length and errors act like singles. A sacrifice scores third.
Double plays remove the runner on first. A caught steal can end the half
without advancing the order. The third out clears the bases, flips sides
and increments the inning after the bottom. In extras the optional runner
is the preceding hitter at second. The home club can skip the bottom or
win immediately after taking a lead in the bottom of the ninth or later.
Non-homer walk-offs cap credited runs at the winning run.

Read operators extract the transition tensor in this one-based order.
Inning 1, side 2, outs 3, balls 4, strikes 5, bases 6–8, score 9–10,
order 11–12, final 13, resolved event 14 and runs 15. The manifest gives
the event codebook. No claim is made for full official scoring or optimal
control. All constants in this dictionary are structural conventions.
The numerical knobs in study.toml are runtime inputs.

## Paired scoring operators

The primary and second modules run after the game transition. They have no
outgoing edges into policies or lagged state. For realized cell j and
probability vector q, LogLoss returns −log q[j] in nats. ZoneBrier returns
(sum of q over zone cells − I(j in zone))². Both are minimized.
MaskLabel maps (h, σv, σx) to (1/9, σv, σx). This preserves the cue readings
and canceling the label likelihood leaves the velocity and location update.
All eight new sites have the same trace contract as game nodes. Inactive
deliveries are omitted from paired denominators. Gains use baseline loss
minus full loss. The two studies share a full posterior and a sample.
