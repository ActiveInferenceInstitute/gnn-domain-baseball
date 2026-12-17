## GNNSection
BaseballFilter

## GNNVersionAndFlags
GNN v1

## ModelName
primary

## ModelAnnotation
Score the pre-cue forecast and posterior on the same hidden cell. Scores are evaluator-only.

## StateSpaceBlock
batter_belief[1125,type=float] # port probability
batter_prior[1125,type=float] # port probability
delivery[1,type=float] # port index
prior_logloss[1,type=float] # node nats
prior_brier[1,type=float] # node squared_error
full_logloss[1,type=float] # node nats
full_brier[1,type=float] # node squared_error

## Connections
delivery>prior_logloss
batter_prior>prior_logloss
delivery>prior_brier
batter_prior>prior_brier
delivery>full_logloss
batter_belief>full_logloss
delivery>full_brier
batter_belief>full_brier

## InitialParameterization
# Parameters are bound by name from study.toml. H is one sentinel plus four fields per previous delivery.

## Equations
prior_logloss = LogLoss(delivery,batter_prior)
prior_brier = ZoneBrier(delivery,batter_prior)
full_logloss = LogLoss(delivery,batter_belief)
full_brier = ZoneBrier(delivery,batter_belief)

## Time
Time=t
Dynamic
Discrete
ModelTimeHorizon=Unbounded

## Footer
Pitch Lab directed filter. Units, lag ports and kernel definitions in KERNELS.md.
