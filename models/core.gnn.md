## GNNSection
BaseballFilter

## GNNVersionAndFlags
GNN v1

## ModelName
core

## ModelAnnotation
Private signals and conditional joint beliefs. Absent runners and between-pitch events use inactive sites.

## StateSpaceBlock
arm[1,type=float] # port index
bases[3,type=float] # port index
defense[1,type=float] # port index
execution[1125,type=float] # port probability
forecast[1125,type=float] # port probability
hitter[1,type=float] # port index
kind[1,type=float] # port code
observers_batter[3,type=float] # port prob_mph_ft
observers_catcher[3,type=float] # port prob_mph_ft
observers_pitcher[3,type=float] # port prob_mph_ft
observers_umpire[3,type=float] # port prob_mph_ft
policy_accept[1,type=float] # port setting
speed[1,type=float] # port mph
target[1125,type=float] # port probability
throwing[1,type=float] # port index
x[1,type=float] # port ft
z[1,type=float] # port ft
pitcher_id[1,type=float] # node index
pitcher_prior[1125,type=float] # node probability
pitcher_cue_type[1,type=float] # node code
pitcher_cue_mph[1,type=float] # node mph
pitcher_cue_x[1,type=float] # node ft
pitcher_cue_z[1,type=float] # node ft
pitcher_belief[1125,type=float] # node probability
pitcher_type[9,type=float] # node probability
pitcher_speed[5,type=float] # node probability
pitcher_x[5,type=float] # node probability
pitcher_z[5,type=float] # node probability
pitcher_zone[1,type=float] # node probability
catcher_id[1,type=float] # node index
catcher_prior[1125,type=float] # node probability
catcher_cue_type[1,type=float] # node code
catcher_cue_mph[1,type=float] # node mph
catcher_cue_x[1,type=float] # node ft
catcher_cue_z[1,type=float] # node ft
catcher_belief[1125,type=float] # node probability
catcher_type[9,type=float] # node probability
catcher_speed[5,type=float] # node probability
catcher_x[5,type=float] # node probability
catcher_z[5,type=float] # node probability
catcher_zone[1,type=float] # node probability
batter_id[1,type=float] # node index
batter_prior[1125,type=float] # node probability
batter_cue_type[1,type=float] # node code
batter_cue_mph[1,type=float] # node mph
batter_cue_x[1,type=float] # node ft
batter_cue_z[1,type=float] # node ft
batter_belief[1125,type=float] # node probability
batter_type[9,type=float] # node probability
batter_speed[5,type=float] # node probability
batter_x[5,type=float] # node probability
batter_z[5,type=float] # node probability
batter_zone[1,type=float] # node probability
umpire_id[1,type=float] # node index
umpire_prior[1125,type=float] # node probability
umpire_cue_type[1,type=float] # node code
umpire_cue_mph[1,type=float] # node mph
umpire_cue_x[1,type=float] # node ft
umpire_cue_z[1,type=float] # node ft
umpire_belief[1125,type=float] # node probability
umpire_type[9,type=float] # node probability
umpire_speed[5,type=float] # node probability
umpire_x[5,type=float] # node probability
umpire_z[5,type=float] # node probability
umpire_zone[1,type=float] # node probability

## Connections
throwing>pitcher_id
arm>pitcher_id
hitter>pitcher_id
defense>pitcher_id
bases>pitcher_id
pitcher_id>pitcher_prior
execution>pitcher_prior
pitcher_id>pitcher_cue_type
kind>pitcher_cue_type
observers_pitcher>pitcher_cue_type
pitcher_id>pitcher_cue_mph
speed>pitcher_cue_mph
observers_pitcher>pitcher_cue_mph
pitcher_id>pitcher_cue_x
x>pitcher_cue_x
observers_pitcher>pitcher_cue_x
pitcher_id>pitcher_cue_z
z>pitcher_cue_z
observers_pitcher>pitcher_cue_z
pitcher_prior>pitcher_belief
pitcher_cue_type>pitcher_belief
pitcher_cue_mph>pitcher_belief
pitcher_cue_x>pitcher_belief
pitcher_cue_z>pitcher_belief
observers_pitcher>pitcher_belief
pitcher_belief>pitcher_type
pitcher_belief>pitcher_speed
pitcher_belief>pitcher_x
pitcher_belief>pitcher_z
pitcher_belief>pitcher_zone
throwing>catcher_id
arm>catcher_id
hitter>catcher_id
defense>catcher_id
bases>catcher_id
catcher_id>catcher_prior
target>catcher_prior
forecast>catcher_prior
policy_accept>catcher_prior
catcher_id>catcher_cue_type
kind>catcher_cue_type
observers_catcher>catcher_cue_type
catcher_id>catcher_cue_mph
speed>catcher_cue_mph
observers_catcher>catcher_cue_mph
catcher_id>catcher_cue_x
x>catcher_cue_x
observers_catcher>catcher_cue_x
catcher_id>catcher_cue_z
z>catcher_cue_z
observers_catcher>catcher_cue_z
catcher_prior>catcher_belief
catcher_cue_type>catcher_belief
catcher_cue_mph>catcher_belief
catcher_cue_x>catcher_belief
catcher_cue_z>catcher_belief
observers_catcher>catcher_belief
catcher_belief>catcher_type
catcher_belief>catcher_speed
catcher_belief>catcher_x
catcher_belief>catcher_z
catcher_belief>catcher_zone
throwing>batter_id
arm>batter_id
hitter>batter_id
defense>batter_id
bases>batter_id
batter_id>batter_prior
forecast>batter_prior
batter_id>batter_cue_type
kind>batter_cue_type
observers_batter>batter_cue_type
batter_id>batter_cue_mph
speed>batter_cue_mph
observers_batter>batter_cue_mph
batter_id>batter_cue_x
x>batter_cue_x
observers_batter>batter_cue_x
batter_id>batter_cue_z
z>batter_cue_z
observers_batter>batter_cue_z
batter_prior>batter_belief
batter_cue_type>batter_belief
batter_cue_mph>batter_belief
batter_cue_x>batter_belief
batter_cue_z>batter_belief
observers_batter>batter_belief
batter_belief>batter_type
batter_belief>batter_speed
batter_belief>batter_x
batter_belief>batter_z
batter_belief>batter_zone
throwing>umpire_id
arm>umpire_id
hitter>umpire_id
defense>umpire_id
bases>umpire_id
umpire_id>umpire_prior
forecast>umpire_prior
umpire_id>umpire_cue_type
kind>umpire_cue_type
observers_umpire>umpire_cue_type
umpire_id>umpire_cue_mph
speed>umpire_cue_mph
observers_umpire>umpire_cue_mph
umpire_id>umpire_cue_x
x>umpire_cue_x
observers_umpire>umpire_cue_x
umpire_id>umpire_cue_z
z>umpire_cue_z
observers_umpire>umpire_cue_z
umpire_prior>umpire_belief
umpire_cue_type>umpire_belief
umpire_cue_mph>umpire_belief
umpire_cue_x>umpire_belief
umpire_cue_z>umpire_belief
observers_umpire>umpire_belief
umpire_belief>umpire_type
umpire_belief>umpire_speed
umpire_belief>umpire_x
umpire_belief>umpire_z
umpire_belief>umpire_zone

## InitialParameterization
# Parameters are bound by name from study.toml. H is one sentinel plus four fields per previous delivery.

## Equations
pitcher_id = Identity1(throwing,arm,hitter,defense,bases)
pitcher_prior = Prior(pitcher_id,execution)
pitcher_cue_type = Label(pitcher_id,kind,observers_pitcher)
pitcher_cue_mph = Velocity(pitcher_id,speed,observers_pitcher)
pitcher_cue_x = Spatial(pitcher_id,x,observers_pitcher)
pitcher_cue_z = Spatial(pitcher_id,z,observers_pitcher)
pitcher_belief = Bayes(pitcher_prior,pitcher_cue_type,pitcher_cue_mph,pitcher_cue_x,pitcher_cue_z,observers_pitcher)
pitcher_type = MarginalType(pitcher_belief)
pitcher_speed = MarginalSpeed(pitcher_belief)
pitcher_x = MarginalX(pitcher_belief)
pitcher_z = MarginalZ(pitcher_belief)
pitcher_zone = MarginalZone(pitcher_belief)
catcher_id = Identity2(throwing,arm,hitter,defense,bases)
catcher_prior = Prior(catcher_id,target,forecast,policy_accept)
catcher_cue_type = Label(catcher_id,kind,observers_catcher)
catcher_cue_mph = Velocity(catcher_id,speed,observers_catcher)
catcher_cue_x = Spatial(catcher_id,x,observers_catcher)
catcher_cue_z = Spatial(catcher_id,z,observers_catcher)
catcher_belief = Bayes(catcher_prior,catcher_cue_type,catcher_cue_mph,catcher_cue_x,catcher_cue_z,observers_catcher)
catcher_type = MarginalType(catcher_belief)
catcher_speed = MarginalSpeed(catcher_belief)
catcher_x = MarginalX(catcher_belief)
catcher_z = MarginalZ(catcher_belief)
catcher_zone = MarginalZone(catcher_belief)
batter_id = Identity3(throwing,arm,hitter,defense,bases)
batter_prior = Prior(batter_id,forecast)
batter_cue_type = Label(batter_id,kind,observers_batter)
batter_cue_mph = Velocity(batter_id,speed,observers_batter)
batter_cue_x = Spatial(batter_id,x,observers_batter)
batter_cue_z = Spatial(batter_id,z,observers_batter)
batter_belief = Bayes(batter_prior,batter_cue_type,batter_cue_mph,batter_cue_x,batter_cue_z,observers_batter)
batter_type = MarginalType(batter_belief)
batter_speed = MarginalSpeed(batter_belief)
batter_x = MarginalX(batter_belief)
batter_z = MarginalZ(batter_belief)
batter_zone = MarginalZone(batter_belief)
umpire_id = Identity4(throwing,arm,hitter,defense,bases)
umpire_prior = Prior(umpire_id,forecast)
umpire_cue_type = Label(umpire_id,kind,observers_umpire)
umpire_cue_mph = Velocity(umpire_id,speed,observers_umpire)
umpire_cue_x = Spatial(umpire_id,x,observers_umpire)
umpire_cue_z = Spatial(umpire_id,z,observers_umpire)
umpire_belief = Bayes(umpire_prior,umpire_cue_type,umpire_cue_mph,umpire_cue_x,umpire_cue_z,observers_umpire)
umpire_type = MarginalType(umpire_belief)
umpire_speed = MarginalSpeed(umpire_belief)
umpire_x = MarginalX(umpire_belief)
umpire_z = MarginalZ(umpire_belief)
umpire_zone = MarginalZone(umpire_belief)

## Time
Time=t
Dynamic
Discrete
ModelTimeHorizon=Unbounded

## Footer
Pitch Lab directed filter. Units, lag ports and kernel definitions in KERNELS.md.
