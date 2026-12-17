using GNNBaseball
if isempty(ARGS)
    error("play.jl OUTPUT [CONFIG [FIT_JSON [OBSERVATIONS_JSONL]]]")
end
GNNBaseball.simulate(ARGS[1]; config=get(ARGS,2,""),
    data=get(ARGS,3,joinpath(GNNBaseball.ROOT,"data","empirical.json")),observations=get(ARGS,4,""))
