## GNNSection
BaseballFilter

## GNNVersionAndFlags
GNN v1

## ModelName
runners

## ModelAnnotation
Private signals and conditional joint beliefs. Absent runners and between-pitch events use inactive sites.

## StateSpaceBlock
arm[1,type=float] # port index
bases[3,type=float] # port index
defense[1,type=float] # port index
forecast[1125,type=float] # port probability
hitter[1,type=float] # port index
kind[1,type=float] # port code
observers_runner[3,type=float] # port prob_mph_ft
speed[1,type=float] # port mph
throwing[1,type=float] # port index
x[1,type=float] # port ft
z[1,type=float] # port ft
runner1_id[1,type=float] # node index
runner1_prior[1125,type=float] # node probability
runner1_cue_type[1,type=float] # node code
runner1_cue_mph[1,type=float] # node mph
runner1_cue_x[1,type=float] # node ft
runner1_cue_z[1,type=float] # node ft
runner1_belief[1125,type=float] # node probability
runner1_type[9,type=float] # node probability
runner1_speed[5,type=float] # node probability
runner1_x[5,type=float] # node probability
runner1_z[5,type=float] # node probability
runner1_zone[1,type=float] # node probability
runner2_id[1,type=float] # node index
runner2_prior[1125,type=float] # node probability
runner2_cue_type[1,type=float] # node code
runner2_cue_mph[1,type=float] # node mph
runner2_cue_x[1,type=float] # node ft
runner2_cue_z[1,type=float] # node ft
runner2_belief[1125,type=float] # node probability
runner2_type[9,type=float] # node probability
runner2_speed[5,type=float] # node probability
runner2_x[5,type=float] # node probability
runner2_z[5,type=float] # node probability
runner2_zone[1,type=float] # node probability
runner3_id[1,type=float] # node index
runner3_prior[1125,type=float] # node probability
runner3_cue_type[1,type=float] # node code
runner3_cue_mph[1,type=float] # node mph
runner3_cue_x[1,type=float] # node ft
runner3_cue_z[1,type=float] # node ft
runner3_belief[1125,type=float] # node probability
runner3_type[9,type=float] # node probability
runner3_speed[5,type=float] # node probability
runner3_x[5,type=float] # node probability
runner3_z[5,type=float] # node probability
runner3_zone[1,type=float] # node probability

## Connections
throwing>runner1_id
arm>runner1_id
hitter>runner1_id
defense>runner1_id
bases>runner1_id
runner1_id>runner1_prior
forecast>runner1_prior
runner1_id>runner1_cue_type
kind>runner1_cue_type
observers_runner>runner1_cue_type
runner1_id>runner1_cue_mph
speed>runner1_cue_mph
observers_runner>runner1_cue_mph
runner1_id>runner1_cue_x
x>runner1_cue_x
observers_runner>runner1_cue_x
runner1_id>runner1_cue_z
z>runner1_cue_z
observers_runner>runner1_cue_z
runner1_prior>runner1_belief
runner1_cue_type>runner1_belief
runner1_cue_mph>runner1_belief
runner1_cue_x>runner1_belief
runner1_cue_z>runner1_belief
observers_runner>runner1_belief
runner1_belief>runner1_type
runner1_belief>runner1_speed
runner1_belief>runner1_x
runner1_belief>runner1_z
runner1_belief>runner1_zone
throwing>runner2_id
arm>runner2_id
hitter>runner2_id
defense>runner2_id
bases>runner2_id
runner2_id>runner2_prior
forecast>runner2_prior
runner2_id>runner2_cue_type
kind>runner2_cue_type
observers_runner>runner2_cue_type
runner2_id>runner2_cue_mph
speed>runner2_cue_mph
observers_runner>runner2_cue_mph
runner2_id>runner2_cue_x
x>runner2_cue_x
observers_runner>runner2_cue_x
runner2_id>runner2_cue_z
z>runner2_cue_z
observers_runner>runner2_cue_z
runner2_prior>runner2_belief
runner2_cue_type>runner2_belief
runner2_cue_mph>runner2_belief
runner2_cue_x>runner2_belief
runner2_cue_z>runner2_belief
observers_runner>runner2_belief
runner2_belief>runner2_type
runner2_belief>runner2_speed
runner2_belief>runner2_x
runner2_belief>runner2_z
runner2_belief>runner2_zone
throwing>runner3_id
arm>runner3_id
hitter>runner3_id
defense>runner3_id
bases>runner3_id
runner3_id>runner3_prior
forecast>runner3_prior
runner3_id>runner3_cue_type
kind>runner3_cue_type
observers_runner>runner3_cue_type
runner3_id>runner3_cue_mph
speed>runner3_cue_mph
observers_runner>runner3_cue_mph
runner3_id>runner3_cue_x
x>runner3_cue_x
observers_runner>runner3_cue_x
runner3_id>runner3_cue_z
z>runner3_cue_z
observers_runner>runner3_cue_z
runner3_prior>runner3_belief
runner3_cue_type>runner3_belief
runner3_cue_mph>runner3_belief
runner3_cue_x>runner3_belief
runner3_cue_z>runner3_belief
observers_runner>runner3_belief
runner3_belief>runner3_type
runner3_belief>runner3_speed
runner3_belief>runner3_x
runner3_belief>runner3_z
runner3_belief>runner3_zone

## InitialParameterization
# Parameters are bound by name from study.toml. H is one sentinel plus four fields per previous delivery.

## Equations
runner1_id = Identity12(throwing,arm,hitter,defense,bases)
runner1_prior = Prior(runner1_id,forecast)
runner1_cue_type = Label(runner1_id,kind,observers_runner)
runner1_cue_mph = Velocity(runner1_id,speed,observers_runner)
runner1_cue_x = Spatial(runner1_id,x,observers_runner)
runner1_cue_z = Spatial(runner1_id,z,observers_runner)
runner1_belief = Bayes(runner1_prior,runner1_cue_type,runner1_cue_mph,runner1_cue_x,runner1_cue_z,observers_runner)
runner1_type = MarginalType(runner1_belief)
runner1_speed = MarginalSpeed(runner1_belief)
runner1_x = MarginalX(runner1_belief)
runner1_z = MarginalZ(runner1_belief)
runner1_zone = MarginalZone(runner1_belief)
runner2_id = Identity13(throwing,arm,hitter,defense,bases)
runner2_prior = Prior(runner2_id,forecast)
runner2_cue_type = Label(runner2_id,kind,observers_runner)
runner2_cue_mph = Velocity(runner2_id,speed,observers_runner)
runner2_cue_x = Spatial(runner2_id,x,observers_runner)
runner2_cue_z = Spatial(runner2_id,z,observers_runner)
runner2_belief = Bayes(runner2_prior,runner2_cue_type,runner2_cue_mph,runner2_cue_x,runner2_cue_z,observers_runner)
runner2_type = MarginalType(runner2_belief)
runner2_speed = MarginalSpeed(runner2_belief)
runner2_x = MarginalX(runner2_belief)
runner2_z = MarginalZ(runner2_belief)
runner2_zone = MarginalZone(runner2_belief)
runner3_id = Identity14(throwing,arm,hitter,defense,bases)
runner3_prior = Prior(runner3_id,forecast)
runner3_cue_type = Label(runner3_id,kind,observers_runner)
runner3_cue_mph = Velocity(runner3_id,speed,observers_runner)
runner3_cue_x = Spatial(runner3_id,x,observers_runner)
runner3_cue_z = Spatial(runner3_id,z,observers_runner)
runner3_belief = Bayes(runner3_prior,runner3_cue_type,runner3_cue_mph,runner3_cue_x,runner3_cue_z,observers_runner)
runner3_type = MarginalType(runner3_belief)
runner3_speed = MarginalSpeed(runner3_belief)
runner3_x = MarginalX(runner3_belief)
runner3_z = MarginalZ(runner3_belief)
runner3_zone = MarginalZone(runner3_belief)

## Time
Time=t
Dynamic
Discrete
ModelTimeHorizon=Unbounded

## Footer
Pitch Lab directed filter. Units, lag ports and kernel definitions in KERNELS.md.
