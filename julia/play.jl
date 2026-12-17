include("engine.jl")
if isempty(ARGS)
    error("play.jl OUTPUT [CONFIG [FIT_JSON [OBSERVATIONS_JSONL]]]")
end
PitchLab.simulate(ARGS[1]; config=get(ARGS,2,""),
    data=get(ARGS,3,joinpath(PitchLab.ROOT,"empirical.json")),observations=get(ARGS,4,""))
