## GNNSection
BaseballFilter

## GNNVersionAndFlags
GNN v1

## ModelName
context

## ModelAnnotation
Lagged scoreboard and learned history, exogenous settings, steal branch and pitcher rotation.

## StateSpaceBlock
clock[1,type=float] # node index
automatic[1,type=float] # node index
balls[1,type=float] # node index
bases[3,type=float] # node index
bullpen[2,type=float] # node index
final[1,type=float] # node index
inning[1,type=float] # node index
order[2,type=float] # node index
outs[1,type=float] # node index
score[2,type=float] # node index
side[1,type=float] # node index
strikes[1,type=float] # node index
workload[2,type=float] # node index
history[H,type=float] # node sparse_records
counts[1125,type=float] # node pitches
study_cell_mass[1,type=float] # node pseudocount
study_pool_strength[1,type=float] # node pseudocount
density[1,type=float] # node index
population[1125,type=float] # node mass
park_altitude_ft[1,type=float] # node setting
park_error_rate[1,type=float] # node setting
park_fence_ft[1,type=float] # node setting
park_temp_f[1,type=float] # node setting
park_wind_out_mph[1,type=float] # node setting
policy_accept[1,type=float] # node setting
policy_breaking_tilt[1,type=float] # node setting
policy_command_sd[1,type=float] # node setting
policy_fastball_tilt[1,type=float] # node setting
policy_fatigue_sd[1,type=float] # node setting
policy_foul[1,type=float] # node setting
policy_history_weight[1,type=float] # node setting
policy_reliever_limit[1,type=float] # node setting
policy_starter_limit[1,type=float] # node setting
policy_steal_attempt[1,type=float] # node setting
policy_steal_success[1,type=float] # node setting
policy_swing_ball[1,type=float] # node setting
policy_swing_intercept[1,type=float] # node setting
policy_swing_strike[1,type=float] # node setting
policy_swing_zone[1,type=float] # node setting
policy_velocity_sd[1,type=float] # node setting
contact_angle_mean[1,type=float] # node setting
contact_angle_sd[1,type=float] # node setting
contact_base[1,type=float] # node setting
contact_carry[1,type=float] # node setting
contact_defense[1,type=float] # node setting
contact_double_play[1,type=float] # node setting
contact_elevation[1,type=float] # node setting
contact_exit_bonus[1,type=float] # node setting
contact_exit_mean[1,type=float] # node setting
contact_exit_sd[1,type=float] # node setting
contact_framing[1,type=float] # node setting
contact_hbp[1,type=float] # node setting
contact_hbp_offset[1,type=float] # node setting
contact_hit[1,type=float] # node setting
contact_hit_weights[3,type=float] # node setting
contact_lateral[1,type=float] # node setting
contact_loft[1,type=float] # node setting
contact_optimum[1,type=float] # node setting
contact_recognition[1,type=float] # node setting
contact_sac_distance[1,type=float] # node setting
contact_strike_threshold[1,type=float] # node setting
contact_temperature[1,type=float] # node setting
contact_timing[1,type=float] # node setting
contact_wind[1,type=float] # node setting
observers_batter[3,type=float] # node prob_mph_ft
observers_catcher[3,type=float] # node prob_mph_ft
observers_fielder[3,type=float] # node prob_mph_ft
observers_pitcher[3,type=float] # node prob_mph_ft
observers_runner[3,type=float] # node prob_mph_ft
observers_umpire[3,type=float] # node prob_mph_ft
defense[1,type=float] # node index
hitter[1,type=float] # node index
attempt[1,type=float] # node index
safe[1,type=float] # node index
throwing[1,type=float] # node index
change[1,type=float] # node index
next_bullpen[2,type=float] # node index
next_workload[2,type=float] # node index
arm[1,type=float] # node index
fatigue[1,type=float] # node hundred_pitches

## Connections
counts>population
study_cell_mass>population
study_pool_strength>population
density>population
side>defense
side>hitter
order>hitter
bases>attempt
policy_steal_attempt>attempt
attempt>safe
policy_steal_success>safe
attempt>throwing
throwing>change
defense>change
bullpen>change
workload>change
balls>change
strikes>change
policy_starter_limit>change
policy_reliever_limit>change
bullpen>next_bullpen
defense>next_bullpen
change>next_bullpen
workload>next_workload
defense>next_workload
change>next_workload
throwing>next_workload
defense>arm
next_bullpen>arm
next_workload>fatigue
defense>fatigue
throwing>fatigue

## InitialParameterization
# Parameters are bound by name from study.toml. H is one sentinel plus four fields per previous delivery.
balls={(0)}
bases={(0, 0, 0)}
bullpen={(0, 0)}
final={(0)}
inning={(1)}
order={(0, 0)}
outs={(0)}
score={(0, 0)}
side={(0)}
strikes={(0)}
workload={(0, 0)}

## Equations
clock = Input()
automatic = Lag()
balls = Lag()
bases = Lag()
bullpen = Lag()
final = Lag()
inning = Lag()
order = Lag()
outs = Lag()
score = Lag()
side = Lag()
strikes = Lag()
workload = Lag()
history = Lag()
counts = Input()
study_cell_mass = Parameter()
study_pool_strength = Parameter()
density = Input()
population = Fit(counts,study_cell_mass,study_pool_strength,density)
park_altitude_ft = Parameter()
park_error_rate = Parameter()
park_fence_ft = Parameter()
park_temp_f = Parameter()
park_wind_out_mph = Parameter()
policy_accept = Parameter()
policy_breaking_tilt = Parameter()
policy_command_sd = Parameter()
policy_fastball_tilt = Parameter()
policy_fatigue_sd = Parameter()
policy_foul = Parameter()
policy_history_weight = Parameter()
policy_reliever_limit = Parameter()
policy_starter_limit = Parameter()
policy_steal_attempt = Parameter()
policy_steal_success = Parameter()
policy_swing_ball = Parameter()
policy_swing_intercept = Parameter()
policy_swing_strike = Parameter()
policy_swing_zone = Parameter()
policy_velocity_sd = Parameter()
contact_angle_mean = Parameter()
contact_angle_sd = Parameter()
contact_base = Parameter()
contact_carry = Parameter()
contact_defense = Parameter()
contact_double_play = Parameter()
contact_elevation = Parameter()
contact_exit_bonus = Parameter()
contact_exit_mean = Parameter()
contact_exit_sd = Parameter()
contact_framing = Parameter()
contact_hbp = Parameter()
contact_hbp_offset = Parameter()
contact_hit = Parameter()
contact_hit_weights = Parameter()
contact_lateral = Parameter()
contact_loft = Parameter()
contact_optimum = Parameter()
contact_recognition = Parameter()
contact_sac_distance = Parameter()
contact_strike_threshold = Parameter()
contact_temperature = Parameter()
contact_timing = Parameter()
contact_wind = Parameter()
observers_batter = Parameter()
observers_catcher = Parameter()
observers_fielder = Parameter()
observers_pitcher = Parameter()
observers_runner = Parameter()
observers_umpire = Parameter()
defense = Opposite(side)
hitter = Hitter(side,order)
attempt = Attempt(bases,policy_steal_attempt)
safe = Steal(attempt,policy_steal_success)
throwing = Complement(attempt)
change = Relieve(throwing,defense,bullpen,workload,balls,strikes,policy_starter_limit,policy_reliever_limit)
next_bullpen = Advance(bullpen,defense,change)
next_workload = Load(workload,defense,change,throwing)
arm = Pitcher(defense,next_bullpen)
fatigue = Fatigue(next_workload,defense,throwing)

## Time
Time=t
Dynamic
Discrete
ModelTimeHorizon=Unbounded

## Footer
Pitch Lab directed filter. Units, lag ports and kernel definitions in KERNELS.md.
