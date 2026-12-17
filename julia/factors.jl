using RxInfer, Statistics
struct BaseballLaw end
struct CueEvidence end
@define_factor_node(node=BaseballLaw, type=Stochastic, interfaces=[:out,:inputs])
@define_factor_node(node=CueEvidence, type=Stochastic, interfaces=[:out,:state])

# One directed conditional per named site. Only local evidence propagates
# backwards. Later decisions cannot smooth a player's earlier beliefs.
@define_message_update_rule(
    node=BaseballLaw, target=:out, args=(q[:inputs]::PointMass,),
    body=(args)->law(mean(args.q[:inputs])),
)
@define_message_update_rule(
    node=CueEvidence, target=:state, args=(q[:out]::PointMass,),
    body=(args)->evidence(mean(args.q[:out])),
)
# Avoid the generic categorical product's probability floor. This is a
# separate likelihood type, so unrelated RxInfer graphs are unaffected.
struct CueLogLikelihood
    ll::Vector{Float64}
end
struct ConditionCue end
BayesBase.default_prod_rule(::Type{<:Categorical},::Type{CueLogLikelihood})=ConditionCue()
BayesBase.default_prod_rule(::Type{CueLogLikelihood},::Type{<:Categorical})=ConditionCue()
function BayesBase.prod(::ConditionCue, prior::Categorical, obs::CueLogLikelihood)
    joint=log.(probs(prior)).+obs.ll
    w=exp.(joint.-maximum(joint))
    Categorical(w./sum(w))
end
BayesBase.prod(rule::ConditionCue, obs::CueLogLikelihood, prior::Categorical)=BayesBase.prod(rule,prior,obs)
function evidence(cue)
    isempty(cue) && return Uninformative()
    return CueLogLikelihood(likelihood(cue[1:4]...,cue[5:7]))
end
@model function sitegraph(inputs, observation)
    state ~ BaseballLaw(inputs)
    observation ~ CueEvidence(state)
end
function site(inputs,observation=Float64[])
    result=infer(model=sitegraph(),data=(inputs=inputs,observation=observation))
    return result.posteriors[:state]
end
