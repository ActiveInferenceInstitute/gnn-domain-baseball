# How much does the batter learn from one pitch?

Compare the public count-conditioned prior with the batter's posterior at
the decision deadline. Both distributions score the same delivered cell.
The primary endpoint is prior log loss minus posterior log loss in nats.
The secondary endpoint is the corresponding difference in squared error for
a zone crossing. Positive gains favor private cues.

[Model](../../models/primary.gnn.md) · [Inputs](../../settings/study.toml) ·
[Evidence](../../evidence/primary.json)

The comparison measures predictive information, not the causal effect
of swinging. The catcher's call and pitcher's intended target are unavailable
to the batter. The log score can worsen on individual pitches.
