using GNNBaseball, JSON, Test
const B=GNNBaseball
const root=B.ROOT
function main(args)
    command=first(args)
    params=args[2:end]
    if command=="check"
        # The floor lives here as well as in runtests.jl so that an emptied or
        # truncated test file cannot turn this gate green.
        suite=@testset "domain check" begin
            include(joinpath(root,"test","runtests.jl"))
        end
        B.require_suite(suite)
    elseif command=="validate"
        nodes,lag,_=B.compile_graph(joinpath(root,"models"))
        println(length(nodes)," nodes, ",length(lag)," lags")
    elseif command=="audit"
        B.Audit.verify(params[1];export_to=get(params,2,nothing))
    elseif command=="study"
        name,path=params
        name in ("primary","second") || error("choose primary or second")
        println(JSON.json(evaluate_studies(path).results[name];pretty=true))
    elseif command in ("quick","full","simulate")
        path=command=="simulate" ? get(params,1,"") : get(params,1,joinpath(root,"runs",command))
        isempty(path) && error("simulate requires an output path")
        cfg=get(params,2,"")
        simulate(path;config=cfg,data=get(params,3,joinpath(root,"data","empirical.json")),
                 observations=get(params,4,""),limit=command=="quick" ? 10 : nothing)
        B.Audit.verify(path;export_to=joinpath(path,"draws.jsonl"))
        println(JSON.json(evaluate_studies(path);pretty=true))
    else
        error("unknown command: $command")
    end
end
main(ARGS)
