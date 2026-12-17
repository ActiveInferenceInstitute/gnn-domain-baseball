## GNNSection
BaseballFilter

## GNNVersionAndFlags
GNN v1

## ModelName
action

## ModelAnnotation
Belief-driven swing, contact, fielding and runner outcomes on mutually exclusive branches.

## StateSpaceBlock
attempt[1,type=float] # port index
balls[1,type=float] # port index
bases[3,type=float] # port index
batter_speed[5,type=float] # port probability
batter_type[9,type=float] # port probability
batter_zone[1,type=float] # port probability
catcher_zone[1,type=float] # port probability
contact_angle_mean[1,type=float] # port setting
contact_angle_sd[1,type=float] # port setting
contact_base[1,type=float] # port setting
contact_carry[1,type=float] # port setting
contact_defense[1,type=float] # port setting
contact_double_play[1,type=float] # port setting
contact_elevation[1,type=float] # port setting
contact_exit_bonus[1,type=float] # port setting
contact_exit_mean[1,type=float] # port setting
contact_exit_sd[1,type=float] # port setting
contact_framing[1,type=float] # port setting
contact_hbp[1,type=float] # port setting
contact_hbp_offset[1,type=float] # port setting
contact_hit[1,type=float] # port setting
contact_hit_weights[3,type=float] # port setting
contact_lateral[1,type=float] # port setting
contact_loft[1,type=float] # port setting
contact_optimum[1,type=float] # port setting
contact_recognition[1,type=float] # port setting
contact_sac_distance[1,type=float] # port setting
contact_strike_threshold[1,type=float] # port setting
contact_temperature[1,type=float] # port setting
contact_timing[1,type=float] # port setting
contact_wind[1,type=float] # port setting
fielder3_type[9,type=float] # port probability
fielder4_type[9,type=float] # port probability
fielder5_type[9,type=float] # port probability
fielder6_type[9,type=float] # port probability
fielder7_type[9,type=float] # port probability
fielder8_type[9,type=float] # port probability
fielder9_type[9,type=float] # port probability
kind[1,type=float] # port code
outs[1,type=float] # port index
park_altitude_ft[1,type=float] # port setting
park_error_rate[1,type=float] # port setting
park_fence_ft[1,type=float] # port setting
park_temp_f[1,type=float] # port setting
park_wind_out_mph[1,type=float] # port setting
policy_foul[1,type=float] # port setting
policy_swing_ball[1,type=float] # port setting
policy_swing_intercept[1,type=float] # port setting
policy_swing_strike[1,type=float] # port setting
policy_swing_zone[1,type=float] # port setting
safe[1,type=float] # port index
speed[1,type=float] # port mph
strikes[1,type=float] # port index
throwing[1,type=float] # port index
umpire_zone[1,type=float] # port probability
x[1,type=float] # port ft
expected_speed[1,type=float] # node mph
swing_p[1,type=float] # node probability
swing[1,type=float] # node index
hbp[1,type=float] # node index
called[1,type=float] # node index
touch[1,type=float] # node index
foul[1,type=float] # node index
fair[1,type=float] # node index
exit_speed[1,type=float] # node mph
angle[1,type=float] # node degree
spray[1,type=float] # node degree
distance[1,type=float] # node ft
fielder[1,type=float] # node index
readiness[1,type=float] # node probability
homer[1,type=float] # node index
misplay[1,type=float] # node index
hit[1,type=float] # node index
advance[1,type=float] # node index
double_play[1,type=float] # node index
sacrifice[1,type=float] # node index
outcome[1,type=float] # node index

## Connections
batter_speed>expected_speed
batter_zone>swing_p
strikes>swing_p
balls>swing_p
policy_swing_intercept>swing_p
policy_swing_zone>swing_p
policy_swing_strike>swing_p
policy_swing_ball>swing_p
throwing>swing
swing_p>swing
swing>hbp
x>hbp
contact_hbp_offset>hbp
contact_hbp>hbp
swing>called
hbp>called
umpire_zone>called
catcher_zone>called
contact_framing>called
contact_strike_threshold>called
swing>touch
speed>touch
expected_speed>touch
batter_type>touch
kind>touch
x>touch
contact_base>touch
contact_timing>touch
contact_recognition>touch
contact_lateral>touch
touch>foul
policy_foul>foul
foul>fair
fair>exit_speed
speed>exit_speed
expected_speed>exit_speed
contact_exit_mean>exit_speed
contact_exit_sd>exit_speed
fair>angle
contact_angle_mean>angle
contact_angle_sd>angle
fair>spray
exit_speed>distance
angle>distance
park_wind_out_mph>distance
park_temp_f>distance
park_altitude_ft>distance
contact_carry>distance
contact_loft>distance
contact_optimum>distance
contact_wind>distance
contact_temperature>distance
contact_elevation>distance
angle>fielder
spray>fielder
fielder>readiness
kind>readiness
fielder3_type>readiness
fielder4_type>readiness
fielder5_type>readiness
fielder6_type>readiness
fielder7_type>readiness
fielder8_type>readiness
fielder9_type>readiness
distance>homer
angle>homer
park_fence_ft>homer
homer>misplay
park_error_rate>misplay
misplay>hit
exit_speed>hit
readiness>hit
contact_hit>hit
contact_exit_bonus>hit
contact_defense>hit
hit>advance
contact_hit_weights>advance
hit>double_play
outs>double_play
bases>double_play
angle>double_play
contact_double_play>double_play
double_play>sacrifice
outs>sacrifice
bases>sacrifice
distance>sacrifice
angle>sacrifice
contact_sac_distance>sacrifice
attempt>outcome
safe>outcome
swing>outcome
hbp>outcome
called>outcome
touch>outcome
foul>outcome
homer>outcome
misplay>outcome
hit>outcome
advance>outcome
double_play>outcome
sacrifice>outcome

## InitialParameterization
# Parameters are bound by name from study.toml. H is one sentinel plus four fields per previous delivery.

## Equations
expected_speed = Expectation(batter_speed)
swing_p = Swing(batter_zone,strikes,balls,policy_swing_intercept,policy_swing_zone,policy_swing_strike,policy_swing_ball)
swing = Coin(throwing,swing_p)
hbp = HitByPitch(swing,x,contact_hbp_offset,contact_hbp)
called = Call(swing,hbp,umpire_zone,catcher_zone,contact_framing,contact_strike_threshold)
touch = Touch(swing,speed,expected_speed,batter_type,kind,x,contact_base,contact_timing,contact_recognition,contact_lateral)
foul = Coin(touch,policy_foul)
fair = Complement(foul)
exit_speed = Exit(fair,speed,expected_speed,contact_exit_mean,contact_exit_sd)
angle = Angle(fair,contact_angle_mean,contact_angle_sd)
spray = Spray(fair)
distance = Carry(exit_speed,angle,park_wind_out_mph,park_temp_f,park_altitude_ft,contact_carry,contact_loft,contact_optimum,contact_wind,contact_temperature,contact_elevation)
fielder = Field(angle,spray)
readiness = Ready(fielder,kind,fielder3_type,fielder4_type,fielder5_type,fielder6_type,fielder7_type,fielder8_type,fielder9_type)
homer = HomeRun(distance,angle,park_fence_ft)
misplay = Misplay(homer,park_error_rate)
hit = Hit(misplay,exit_speed,readiness,contact_hit,contact_exit_bonus,contact_defense)
advance = Bases(hit,contact_hit_weights)
double_play = DoublePlay(hit,outs,bases,angle,contact_double_play)
sacrifice = Sacrifice(double_play,outs,bases,distance,angle,contact_sac_distance)
outcome = Resolve(attempt,safe,swing,hbp,called,touch,foul,homer,misplay,hit,advance,double_play,sacrifice)

## Time
Time=t
Dynamic
Discrete
ModelTimeHorizon=Unbounded

## Footer
Pitch Lab directed filter. Units, lag ports and kernel definitions in KERNELS.md.
