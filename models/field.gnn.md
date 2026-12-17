## GNNSection
BaseballFilter

## GNNVersionAndFlags
GNN v1

## ModelName
field

## ModelAnnotation
Private signals and conditional joint beliefs. Absent runners and between-pitch events use inactive sites.

## StateSpaceBlock
arm[1,type=float] # port index
bases[3,type=float] # port index
defense[1,type=float] # port index
forecast[1125,type=float] # port probability
hitter[1,type=float] # port index
kind[1,type=float] # port code
observers_fielder[3,type=float] # port prob_mph_ft
speed[1,type=float] # port mph
throwing[1,type=float] # port index
x[1,type=float] # port ft
z[1,type=float] # port ft
fielder3_id[1,type=float] # node index
fielder3_prior[1125,type=float] # node probability
fielder3_cue_type[1,type=float] # node code
fielder3_cue_mph[1,type=float] # node mph
fielder3_cue_x[1,type=float] # node ft
fielder3_cue_z[1,type=float] # node ft
fielder3_belief[1125,type=float] # node probability
fielder3_type[9,type=float] # node probability
fielder3_speed[5,type=float] # node probability
fielder3_x[5,type=float] # node probability
fielder3_z[5,type=float] # node probability
fielder3_zone[1,type=float] # node probability
fielder4_id[1,type=float] # node index
fielder4_prior[1125,type=float] # node probability
fielder4_cue_type[1,type=float] # node code
fielder4_cue_mph[1,type=float] # node mph
fielder4_cue_x[1,type=float] # node ft
fielder4_cue_z[1,type=float] # node ft
fielder4_belief[1125,type=float] # node probability
fielder4_type[9,type=float] # node probability
fielder4_speed[5,type=float] # node probability
fielder4_x[5,type=float] # node probability
fielder4_z[5,type=float] # node probability
fielder4_zone[1,type=float] # node probability
fielder5_id[1,type=float] # node index
fielder5_prior[1125,type=float] # node probability
fielder5_cue_type[1,type=float] # node code
fielder5_cue_mph[1,type=float] # node mph
fielder5_cue_x[1,type=float] # node ft
fielder5_cue_z[1,type=float] # node ft
fielder5_belief[1125,type=float] # node probability
fielder5_type[9,type=float] # node probability
fielder5_speed[5,type=float] # node probability
fielder5_x[5,type=float] # node probability
fielder5_z[5,type=float] # node probability
fielder5_zone[1,type=float] # node probability
fielder6_id[1,type=float] # node index
fielder6_prior[1125,type=float] # node probability
fielder6_cue_type[1,type=float] # node code
fielder6_cue_mph[1,type=float] # node mph
fielder6_cue_x[1,type=float] # node ft
fielder6_cue_z[1,type=float] # node ft
fielder6_belief[1125,type=float] # node probability
fielder6_type[9,type=float] # node probability
fielder6_speed[5,type=float] # node probability
fielder6_x[5,type=float] # node probability
fielder6_z[5,type=float] # node probability
fielder6_zone[1,type=float] # node probability
fielder7_id[1,type=float] # node index
fielder7_prior[1125,type=float] # node probability
fielder7_cue_type[1,type=float] # node code
fielder7_cue_mph[1,type=float] # node mph
fielder7_cue_x[1,type=float] # node ft
fielder7_cue_z[1,type=float] # node ft
fielder7_belief[1125,type=float] # node probability
fielder7_type[9,type=float] # node probability
fielder7_speed[5,type=float] # node probability
fielder7_x[5,type=float] # node probability
fielder7_z[5,type=float] # node probability
fielder7_zone[1,type=float] # node probability
fielder8_id[1,type=float] # node index
fielder8_prior[1125,type=float] # node probability
fielder8_cue_type[1,type=float] # node code
fielder8_cue_mph[1,type=float] # node mph
fielder8_cue_x[1,type=float] # node ft
fielder8_cue_z[1,type=float] # node ft
fielder8_belief[1125,type=float] # node probability
fielder8_type[9,type=float] # node probability
fielder8_speed[5,type=float] # node probability
fielder8_x[5,type=float] # node probability
fielder8_z[5,type=float] # node probability
fielder8_zone[1,type=float] # node probability
fielder9_id[1,type=float] # node index
fielder9_prior[1125,type=float] # node probability
fielder9_cue_type[1,type=float] # node code
fielder9_cue_mph[1,type=float] # node mph
fielder9_cue_x[1,type=float] # node ft
fielder9_cue_z[1,type=float] # node ft
fielder9_belief[1125,type=float] # node probability
fielder9_type[9,type=float] # node probability
fielder9_speed[5,type=float] # node probability
fielder9_x[5,type=float] # node probability
fielder9_z[5,type=float] # node probability
fielder9_zone[1,type=float] # node probability

## Connections
throwing>fielder3_id
arm>fielder3_id
hitter>fielder3_id
defense>fielder3_id
bases>fielder3_id
fielder3_id>fielder3_prior
forecast>fielder3_prior
fielder3_id>fielder3_cue_type
kind>fielder3_cue_type
observers_fielder>fielder3_cue_type
fielder3_id>fielder3_cue_mph
speed>fielder3_cue_mph
observers_fielder>fielder3_cue_mph
fielder3_id>fielder3_cue_x
x>fielder3_cue_x
observers_fielder>fielder3_cue_x
fielder3_id>fielder3_cue_z
z>fielder3_cue_z
observers_fielder>fielder3_cue_z
fielder3_prior>fielder3_belief
fielder3_cue_type>fielder3_belief
fielder3_cue_mph>fielder3_belief
fielder3_cue_x>fielder3_belief
fielder3_cue_z>fielder3_belief
observers_fielder>fielder3_belief
fielder3_belief>fielder3_type
fielder3_belief>fielder3_speed
fielder3_belief>fielder3_x
fielder3_belief>fielder3_z
fielder3_belief>fielder3_zone
throwing>fielder4_id
arm>fielder4_id
hitter>fielder4_id
defense>fielder4_id
bases>fielder4_id
fielder4_id>fielder4_prior
forecast>fielder4_prior
fielder4_id>fielder4_cue_type
kind>fielder4_cue_type
observers_fielder>fielder4_cue_type
fielder4_id>fielder4_cue_mph
speed>fielder4_cue_mph
observers_fielder>fielder4_cue_mph
fielder4_id>fielder4_cue_x
x>fielder4_cue_x
observers_fielder>fielder4_cue_x
fielder4_id>fielder4_cue_z
z>fielder4_cue_z
observers_fielder>fielder4_cue_z
fielder4_prior>fielder4_belief
fielder4_cue_type>fielder4_belief
fielder4_cue_mph>fielder4_belief
fielder4_cue_x>fielder4_belief
fielder4_cue_z>fielder4_belief
observers_fielder>fielder4_belief
fielder4_belief>fielder4_type
fielder4_belief>fielder4_speed
fielder4_belief>fielder4_x
fielder4_belief>fielder4_z
fielder4_belief>fielder4_zone
throwing>fielder5_id
arm>fielder5_id
hitter>fielder5_id
defense>fielder5_id
bases>fielder5_id
fielder5_id>fielder5_prior
forecast>fielder5_prior
fielder5_id>fielder5_cue_type
kind>fielder5_cue_type
observers_fielder>fielder5_cue_type
fielder5_id>fielder5_cue_mph
speed>fielder5_cue_mph
observers_fielder>fielder5_cue_mph
fielder5_id>fielder5_cue_x
x>fielder5_cue_x
observers_fielder>fielder5_cue_x
fielder5_id>fielder5_cue_z
z>fielder5_cue_z
observers_fielder>fielder5_cue_z
fielder5_prior>fielder5_belief
fielder5_cue_type>fielder5_belief
fielder5_cue_mph>fielder5_belief
fielder5_cue_x>fielder5_belief
fielder5_cue_z>fielder5_belief
observers_fielder>fielder5_belief
fielder5_belief>fielder5_type
fielder5_belief>fielder5_speed
fielder5_belief>fielder5_x
fielder5_belief>fielder5_z
fielder5_belief>fielder5_zone
throwing>fielder6_id
arm>fielder6_id
hitter>fielder6_id
defense>fielder6_id
bases>fielder6_id
fielder6_id>fielder6_prior
forecast>fielder6_prior
fielder6_id>fielder6_cue_type
kind>fielder6_cue_type
observers_fielder>fielder6_cue_type
fielder6_id>fielder6_cue_mph
speed>fielder6_cue_mph
observers_fielder>fielder6_cue_mph
fielder6_id>fielder6_cue_x
x>fielder6_cue_x
observers_fielder>fielder6_cue_x
fielder6_id>fielder6_cue_z
z>fielder6_cue_z
observers_fielder>fielder6_cue_z
fielder6_prior>fielder6_belief
fielder6_cue_type>fielder6_belief
fielder6_cue_mph>fielder6_belief
fielder6_cue_x>fielder6_belief
fielder6_cue_z>fielder6_belief
observers_fielder>fielder6_belief
fielder6_belief>fielder6_type
fielder6_belief>fielder6_speed
fielder6_belief>fielder6_x
fielder6_belief>fielder6_z
fielder6_belief>fielder6_zone
throwing>fielder7_id
arm>fielder7_id
hitter>fielder7_id
defense>fielder7_id
bases>fielder7_id
fielder7_id>fielder7_prior
forecast>fielder7_prior
fielder7_id>fielder7_cue_type
kind>fielder7_cue_type
observers_fielder>fielder7_cue_type
fielder7_id>fielder7_cue_mph
speed>fielder7_cue_mph
observers_fielder>fielder7_cue_mph
fielder7_id>fielder7_cue_x
x>fielder7_cue_x
observers_fielder>fielder7_cue_x
fielder7_id>fielder7_cue_z
z>fielder7_cue_z
observers_fielder>fielder7_cue_z
fielder7_prior>fielder7_belief
fielder7_cue_type>fielder7_belief
fielder7_cue_mph>fielder7_belief
fielder7_cue_x>fielder7_belief
fielder7_cue_z>fielder7_belief
observers_fielder>fielder7_belief
fielder7_belief>fielder7_type
fielder7_belief>fielder7_speed
fielder7_belief>fielder7_x
fielder7_belief>fielder7_z
fielder7_belief>fielder7_zone
throwing>fielder8_id
arm>fielder8_id
hitter>fielder8_id
defense>fielder8_id
bases>fielder8_id
fielder8_id>fielder8_prior
forecast>fielder8_prior
fielder8_id>fielder8_cue_type
kind>fielder8_cue_type
observers_fielder>fielder8_cue_type
fielder8_id>fielder8_cue_mph
speed>fielder8_cue_mph
observers_fielder>fielder8_cue_mph
fielder8_id>fielder8_cue_x
x>fielder8_cue_x
observers_fielder>fielder8_cue_x
fielder8_id>fielder8_cue_z
z>fielder8_cue_z
observers_fielder>fielder8_cue_z
fielder8_prior>fielder8_belief
fielder8_cue_type>fielder8_belief
fielder8_cue_mph>fielder8_belief
fielder8_cue_x>fielder8_belief
fielder8_cue_z>fielder8_belief
observers_fielder>fielder8_belief
fielder8_belief>fielder8_type
fielder8_belief>fielder8_speed
fielder8_belief>fielder8_x
fielder8_belief>fielder8_z
fielder8_belief>fielder8_zone
throwing>fielder9_id
arm>fielder9_id
hitter>fielder9_id
defense>fielder9_id
bases>fielder9_id
fielder9_id>fielder9_prior
forecast>fielder9_prior
fielder9_id>fielder9_cue_type
kind>fielder9_cue_type
observers_fielder>fielder9_cue_type
fielder9_id>fielder9_cue_mph
speed>fielder9_cue_mph
observers_fielder>fielder9_cue_mph
fielder9_id>fielder9_cue_x
x>fielder9_cue_x
observers_fielder>fielder9_cue_x
fielder9_id>fielder9_cue_z
z>fielder9_cue_z
observers_fielder>fielder9_cue_z
fielder9_prior>fielder9_belief
fielder9_cue_type>fielder9_belief
fielder9_cue_mph>fielder9_belief
fielder9_cue_x>fielder9_belief
fielder9_cue_z>fielder9_belief
observers_fielder>fielder9_belief
fielder9_belief>fielder9_type
fielder9_belief>fielder9_speed
fielder9_belief>fielder9_x
fielder9_belief>fielder9_z
fielder9_belief>fielder9_zone

## InitialParameterization
# Parameters are bound by name from study.toml. H is one sentinel plus four fields per previous delivery.

## Equations
fielder3_id = Identity5(throwing,arm,hitter,defense,bases)
fielder3_prior = Prior(fielder3_id,forecast)
fielder3_cue_type = Label(fielder3_id,kind,observers_fielder)
fielder3_cue_mph = Velocity(fielder3_id,speed,observers_fielder)
fielder3_cue_x = Spatial(fielder3_id,x,observers_fielder)
fielder3_cue_z = Spatial(fielder3_id,z,observers_fielder)
fielder3_belief = Bayes(fielder3_prior,fielder3_cue_type,fielder3_cue_mph,fielder3_cue_x,fielder3_cue_z,observers_fielder)
fielder3_type = MarginalType(fielder3_belief)
fielder3_speed = MarginalSpeed(fielder3_belief)
fielder3_x = MarginalX(fielder3_belief)
fielder3_z = MarginalZ(fielder3_belief)
fielder3_zone = MarginalZone(fielder3_belief)
fielder4_id = Identity6(throwing,arm,hitter,defense,bases)
fielder4_prior = Prior(fielder4_id,forecast)
fielder4_cue_type = Label(fielder4_id,kind,observers_fielder)
fielder4_cue_mph = Velocity(fielder4_id,speed,observers_fielder)
fielder4_cue_x = Spatial(fielder4_id,x,observers_fielder)
fielder4_cue_z = Spatial(fielder4_id,z,observers_fielder)
fielder4_belief = Bayes(fielder4_prior,fielder4_cue_type,fielder4_cue_mph,fielder4_cue_x,fielder4_cue_z,observers_fielder)
fielder4_type = MarginalType(fielder4_belief)
fielder4_speed = MarginalSpeed(fielder4_belief)
fielder4_x = MarginalX(fielder4_belief)
fielder4_z = MarginalZ(fielder4_belief)
fielder4_zone = MarginalZone(fielder4_belief)
fielder5_id = Identity7(throwing,arm,hitter,defense,bases)
fielder5_prior = Prior(fielder5_id,forecast)
fielder5_cue_type = Label(fielder5_id,kind,observers_fielder)
fielder5_cue_mph = Velocity(fielder5_id,speed,observers_fielder)
fielder5_cue_x = Spatial(fielder5_id,x,observers_fielder)
fielder5_cue_z = Spatial(fielder5_id,z,observers_fielder)
fielder5_belief = Bayes(fielder5_prior,fielder5_cue_type,fielder5_cue_mph,fielder5_cue_x,fielder5_cue_z,observers_fielder)
fielder5_type = MarginalType(fielder5_belief)
fielder5_speed = MarginalSpeed(fielder5_belief)
fielder5_x = MarginalX(fielder5_belief)
fielder5_z = MarginalZ(fielder5_belief)
fielder5_zone = MarginalZone(fielder5_belief)
fielder6_id = Identity8(throwing,arm,hitter,defense,bases)
fielder6_prior = Prior(fielder6_id,forecast)
fielder6_cue_type = Label(fielder6_id,kind,observers_fielder)
fielder6_cue_mph = Velocity(fielder6_id,speed,observers_fielder)
fielder6_cue_x = Spatial(fielder6_id,x,observers_fielder)
fielder6_cue_z = Spatial(fielder6_id,z,observers_fielder)
fielder6_belief = Bayes(fielder6_prior,fielder6_cue_type,fielder6_cue_mph,fielder6_cue_x,fielder6_cue_z,observers_fielder)
fielder6_type = MarginalType(fielder6_belief)
fielder6_speed = MarginalSpeed(fielder6_belief)
fielder6_x = MarginalX(fielder6_belief)
fielder6_z = MarginalZ(fielder6_belief)
fielder6_zone = MarginalZone(fielder6_belief)
fielder7_id = Identity9(throwing,arm,hitter,defense,bases)
fielder7_prior = Prior(fielder7_id,forecast)
fielder7_cue_type = Label(fielder7_id,kind,observers_fielder)
fielder7_cue_mph = Velocity(fielder7_id,speed,observers_fielder)
fielder7_cue_x = Spatial(fielder7_id,x,observers_fielder)
fielder7_cue_z = Spatial(fielder7_id,z,observers_fielder)
fielder7_belief = Bayes(fielder7_prior,fielder7_cue_type,fielder7_cue_mph,fielder7_cue_x,fielder7_cue_z,observers_fielder)
fielder7_type = MarginalType(fielder7_belief)
fielder7_speed = MarginalSpeed(fielder7_belief)
fielder7_x = MarginalX(fielder7_belief)
fielder7_z = MarginalZ(fielder7_belief)
fielder7_zone = MarginalZone(fielder7_belief)
fielder8_id = Identity10(throwing,arm,hitter,defense,bases)
fielder8_prior = Prior(fielder8_id,forecast)
fielder8_cue_type = Label(fielder8_id,kind,observers_fielder)
fielder8_cue_mph = Velocity(fielder8_id,speed,observers_fielder)
fielder8_cue_x = Spatial(fielder8_id,x,observers_fielder)
fielder8_cue_z = Spatial(fielder8_id,z,observers_fielder)
fielder8_belief = Bayes(fielder8_prior,fielder8_cue_type,fielder8_cue_mph,fielder8_cue_x,fielder8_cue_z,observers_fielder)
fielder8_type = MarginalType(fielder8_belief)
fielder8_speed = MarginalSpeed(fielder8_belief)
fielder8_x = MarginalX(fielder8_belief)
fielder8_z = MarginalZ(fielder8_belief)
fielder8_zone = MarginalZone(fielder8_belief)
fielder9_id = Identity11(throwing,arm,hitter,defense,bases)
fielder9_prior = Prior(fielder9_id,forecast)
fielder9_cue_type = Label(fielder9_id,kind,observers_fielder)
fielder9_cue_mph = Velocity(fielder9_id,speed,observers_fielder)
fielder9_cue_x = Spatial(fielder9_id,x,observers_fielder)
fielder9_cue_z = Spatial(fielder9_id,z,observers_fielder)
fielder9_belief = Bayes(fielder9_prior,fielder9_cue_type,fielder9_cue_mph,fielder9_cue_x,fielder9_cue_z,observers_fielder)
fielder9_type = MarginalType(fielder9_belief)
fielder9_speed = MarginalSpeed(fielder9_belief)
fielder9_x = MarginalX(fielder9_belief)
fielder9_z = MarginalZ(fielder9_belief)
fielder9_zone = MarginalZone(fielder9_belief)

## Time
Time=t
Dynamic
Discrete
ModelTimeHorizon=Unbounded

## Footer
Pitch Lab directed filter. Units, lag ports and kernel definitions in KERNELS.md.
