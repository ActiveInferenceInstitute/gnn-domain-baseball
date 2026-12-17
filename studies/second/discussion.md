# Does a type label add information beyond trajectory?

Hold the prior and all cues fixed and replace type recognition with a
uniform confusion matrix. This cancels the label term in Bayes' rule.
The speed and both location channels retain their original precision.
Score the masked and full posteriors against the same delivery.

[Model](../../models/second.gnn.md) · [Proof of cancellation](../../formal/README.md) ·
[Evidence](../../evidence/second.json)

Cell log loss and zone Brier loss answer different questions. An informative
label can improve prediction of the type without improving location.
The contrast cannot estimate the effect of concealing a cue on game outcomes
because both posteriors use the same realized sequence.
