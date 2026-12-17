# Four-seam recognition

## GNNSection
HiddenMarkovModel

## GNNVersionAndFlags
GNN v1

## ModelName
Batter four seam recognition

## ModelAnnotation
States and cues are FF and other in that order. A fresh neutral count
and empty history are assumed on each trial. Only the type cue is observed.
A batter identifies the correct type with probability 0.60 and spreads
the remaining mass evenly across eight alternatives.

## StateSpaceBlock
A[2,2,type=float]
B[2,2,type=float]
D[2,type=float]
s[2,1,type=float]
s_prime[2,1,type=float]
o[2,1,type=int]
F[1,type=float]
t[1,type=int]

## Connections
D>s
s-A
s>s_prime
A-o
B>s_prime
s-B
s-F
o-F

## InitialParameterization
A={
 (0.6, 0.05),
 (0.4, 0.95)
}
B={
 (0.31785503830288747, 0.31785503830288747),
 (0.6821449616971125, 0.6821449616971125)
}
D={(0.31785503830288747, 0.6821449616971125)}

## Equations
q(s) = D(s) A(o,s) / sum_j D(j) A(o,j)
F = -log sum_j D(j) A(o,j)

## Time
Time=t
Dynamic
Discrete
ModelTimeHorizon=Unbounded

## ActInfOntologyAnnotation
A=LikelihoodMatrix
B=TransitionMatrix
D=PriorOverHiddenStates
s=HiddenState
s_prime=NextHiddenState
o=Observation
F=VariationalFreeEnergy
t=Time

## ModelParameters
num_hidden_states: 2
num_obs: 2
num_timesteps: 1

## Footer
Neutral pre-call prediction, version 1.
