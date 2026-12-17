# Seed 27 • one simulated game

[Paper](../paper/gnn-domain-baseball.pdf) · [Reproduction](../docs/release.md) ·
[Interpretation](../studies/synthesis.md)

| Batter information | Joint log loss, nats | Zone Brier score |
|---|---:|---:|
| [Prior](primary.json) | 6.13959 | 0.24890 |
| [Type cue masked](second.json) | 4.38531 | 0.16358 |
| Full | 3.85283 | 0.16754 |

Lower is better. The label helped joint prediction while slightly worsening
zone prediction. None of the 240 pitches was held out from the simulated
feedback loop. These results describe one trajectory.

## Closed-loop calibration

For each belief, add cells in descending posterior order through the target
mass and include ties at the boundary. Compare mean included mass with the
frequency of capturing the delivered cell. The batter's 80% sets held
80.60% probability on average and covered 181/240 deliveries (75.42%).
The 95% sets covered 222/240 (92.50%). The observer and world laws differ.
[All observer results](calibration.json) include the masked observer and
condition on each role being active. Repeated games would be needed to
separate sampling variability from systematic undercoverage.

## Computation and audit

[Warm timings](benchmark.json) include simulation and trace writes. The
eight-event median projected 3.119 seconds at 32 events. The observed
median was 2.980 seconds. History scans and copies can grow quadratically
in total even though the trace row count is exactly 302 times the horizon.

The 72,480 records comprise 46,795 deterministic, 12,739 sampled, 3,050
inferred and 9,896 inactive sites. Direct posterior recomputation differed
by at most 3.34e-15. Event and binary vector files matched the clamped replay
byte for byte. Trace hashes differ because observation status changes.
