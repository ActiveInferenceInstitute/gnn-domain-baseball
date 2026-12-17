## GNNSection
BaseballFilter

## GNNVersionAndFlags
GNN v1

## ModelName
second

## ModelAnnotation
Evaluate the same speed and location cues under a uniform type channel. This posterior cannot affect decisions.

## StateSpaceBlock
batter_cue_mph[1,type=float] # port mph
batter_cue_type[1,type=float] # port code
batter_cue_x[1,type=float] # port ft
batter_cue_z[1,type=float] # port ft
batter_prior[1125,type=float] # port probability
delivery[1,type=float] # port index
observers_batter[3,type=float] # port prob_mph_ft
masked_sensor[3,type=float] # node prob_mph_ft
masked_belief[1125,type=float] # node probability
masked_logloss[1,type=float] # node nats
masked_brier[1,type=float] # node squared_error

## Connections
observers_batter>masked_sensor
batter_prior>masked_belief
batter_cue_type>masked_belief
batter_cue_mph>masked_belief
batter_cue_x>masked_belief
batter_cue_z>masked_belief
masked_sensor>masked_belief
delivery>masked_logloss
masked_belief>masked_logloss
delivery>masked_brier
masked_belief>masked_brier

## InitialParameterization
# Parameters are bound by name from study.toml. H is one sentinel plus four fields per previous delivery.

## Equations
masked_sensor = MaskLabel(observers_batter)
masked_belief = Bayes(batter_prior,batter_cue_type,batter_cue_mph,batter_cue_x,batter_cue_z,masked_sensor)
masked_logloss = LogLoss(delivery,masked_belief)
masked_brier = ZoneBrier(delivery,masked_belief)

## Time
Time=t
Dynamic
Discrete
ModelTimeHorizon=Unbounded

## Footer
Pitch Lab directed filter. Units, lag ports and kernel definitions in KERNELS.md.
