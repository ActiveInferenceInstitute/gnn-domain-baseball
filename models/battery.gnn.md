## GNNSection
BaseballFilter

## GNNVersionAndFlags
GNN v1

## ModelName
battery

## ModelAnnotation
Catcher call, command, realized pitch and next history. Memory is available only at the next step.

## StateSpaceBlock
arm[1,type=float] # port index
balls[1,type=float] # port index
fatigue[1,type=float] # port hundred_pitches
history[H,type=float] # port sparse_records
policy_accept[1,type=float] # port setting
policy_breaking_tilt[1,type=float] # port setting
policy_command_sd[1,type=float] # port setting
policy_fastball_tilt[1,type=float] # port setting
policy_fatigue_sd[1,type=float] # port setting
policy_history_weight[1,type=float] # port setting
policy_velocity_sd[1,type=float] # port setting
population[1125,type=float] # port mass
strikes[1,type=float] # port index
throwing[1,type=float] # port index
forecast[1125,type=float] # node probability
call[1,type=float] # node index
accept[1,type=float] # node index
intent[1,type=float] # node index
execution[1125,type=float] # node probability
target[1125,type=float] # node probability
delivery[1,type=float] # node index
kind[1,type=float] # node code
speed[1,type=float] # node mph
x[1,type=float] # node ft
z[1,type=float] # node ft
next_history[H,type=float] # node sparse_records

## Connections
throwing>forecast
population>forecast
history>forecast
arm>forecast
balls>forecast
strikes>forecast
policy_fastball_tilt>forecast
policy_breaking_tilt>forecast
policy_history_weight>forecast
forecast>call
throwing>accept
policy_accept>accept
call>intent
accept>intent
forecast>intent
intent>execution
forecast>execution
fatigue>execution
policy_command_sd>execution
policy_fatigue_sd>execution
policy_velocity_sd>execution
call>target
forecast>target
fatigue>target
policy_command_sd>target
policy_fatigue_sd>target
policy_velocity_sd>target
execution>delivery
delivery>kind
delivery>speed
delivery>x
delivery>z
history>next_history
arm>next_history
balls>next_history
strikes>next_history
delivery>next_history

## InitialParameterization
# Parameters are bound by name from study.toml. H is one sentinel plus four fields per previous delivery.

## Equations
forecast = Forecast(throwing,population,history,arm,balls,strikes,policy_fastball_tilt,policy_breaking_tilt,policy_history_weight)
call = Draw(forecast)
accept = Coin(throwing,policy_accept)
intent = Intent(call,accept,forecast)
execution = Command(intent,forecast,fatigue,policy_command_sd,policy_fatigue_sd,policy_velocity_sd)
target = Command(call,forecast,fatigue,policy_command_sd,policy_fatigue_sd,policy_velocity_sd)
delivery = Draw(execution)
kind = Kind(delivery)
speed = Speed(delivery)
x = Lateral(delivery)
z = Height(delivery)
next_history = Learn(history,arm,balls,strikes,delivery)

## Time
Time=t
Dynamic
Discrete
ModelTimeHorizon=Unbounded

## Footer
Pitch Lab directed filter. Units, lag ports and kernel definitions in KERNELS.md.
