## GNNSection
BaseballFilter

## GNNVersionAndFlags
GNN v1

## ModelName
rules

## ModelAnnotation
Legal count, lineup, scoring and base transitions. Next variables bind to lag inputs at the next event.

## StateSpaceBlock
automatic[1,type=float] # port index
balls[1,type=float] # port index
bases[3,type=float] # port index
hitter[1,type=float] # port index
inning[1,type=float] # port index
order[2,type=float] # port index
outcome[1,type=float] # port index
outs[1,type=float] # port index
score[2,type=float] # port index
side[1,type=float] # port index
strikes[1,type=float] # port index
transition[15,type=float] # node record
next_inning[1,type=float] # node index
next_side[1,type=float] # node index
next_outs[1,type=float] # node index
next_balls[1,type=float] # node index
next_strikes[1,type=float] # node index
next_bases[3,type=float] # node index
next_score[2,type=float] # node index
next_order[2,type=float] # node index
next_final[1,type=float] # node index
event[1,type=float] # node index
runs[1,type=float] # node index
next_automatic[1,type=float] # node index

## Connections
outcome>transition
inning>transition
side>transition
outs>transition
balls>transition
strikes>transition
bases>transition
score>transition
order>transition
automatic>transition
hitter>transition
transition>next_inning
transition>next_side
transition>next_outs
transition>next_balls
transition>next_strikes
transition>next_bases
transition>next_score
transition>next_order
transition>next_final
transition>event
transition>runs
automatic>next_automatic

## InitialParameterization
# Parameters are bound by name from study.toml. H is one sentinel plus four fields per previous delivery.

## Equations
transition = Rules(outcome,inning,side,outs,balls,strikes,bases,score,order,automatic,hitter)
next_inning = Read_inning(transition)
next_side = Read_side(transition)
next_outs = Read_outs(transition)
next_balls = Read_balls(transition)
next_strikes = Read_strikes(transition)
next_bases = Read_bases(transition)
next_score = Read_score(transition)
next_order = Read_order(transition)
next_final = Read_final(transition)
event = Read_event(transition)
runs = Read_runs(transition)
next_automatic = Copy(automatic)

## Time
Time=t
Dynamic
Discrete
ModelTimeHorizon=Unbounded

## Footer
Pitch Lab directed filter. Units, lag ports and kernel definitions in KERNELS.md.
