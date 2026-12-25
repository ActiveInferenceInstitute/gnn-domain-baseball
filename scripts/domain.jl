using GNNBaseball, JSON, Test
const B=GNNBaseball
const root=B.ROOT
const usage="domain.jl quick [OUTPUT [CONFIG [DATA [OBSERVATIONS]]]] | full [OUTPUT [CONFIG [DATA [OBSERVATIONS]]]] | simulate OUTPUT [CONFIG [DATA [OBSERVATIONS]]] | study primary|second OUTPUT | audit OUTPUT [DRAWS] | validate | check"
function fail(message)
    println(stderr,message)
    println(stderr,"usage: ",usage)
    exit(2)
end
function main(args)
    isempty(args) && fail("missing command")
    command=first(args)
    params=args[2:end]
    n=length(params)
    if command=="check"
        n==0 || fail("check takes no arguments")
        # The floor lives here as well as in runtests.jl so that an emptied or
        # truncated test file cannot turn this gate green.
        suite=@testset "domain check" begin
            include(joinpath(root,"test","runtests.jl"))
        end
        B.require_suite(suite)
    elseif command=="validate"
        n==0 || fail("validate takes no arguments")
        nodes,lag,_=B.compile_graph(joinpath(root,"models"))
        println(length(nodes)," nodes, ",length(lag)," lags")
    elseif command=="audit"
        1<=n<=2 || fail("audit expects OUTPUT [DRAWS]")
        B.Audit.verify(params[1];export_to=get(params,2,nothing))
    elseif command=="study"
        n==2 || fail("study expects primary|second OUTPUT")
        name,path=params
        name in ("primary","second") || fail("choose primary or second")
        println(JSON.json(evaluate_studies(path).results[name];pretty=true))
    elseif command in ("quick","full","simulate")
        n<=4 || fail("$command accepts at most OUTPUT [CONFIG [DATA [OBSERVATIONS]]]")
        if command=="simulate"
            n>=1 || fail("simulate requires an output path")
            isempty(params[1]) && fail("simulate requires an output path")
        end
        path=command=="simulate" ? get(params,1,"") : get(params,1,joinpath(root,"runs",command))
        cfg=get(params,2,"")
        simulate(path;config=cfg,data=get(params,3,joinpath(root,"data","empirical.json")),
                 observations=get(params,4,""),limit=command=="quick" ? 10 : nothing)
        B.Audit.verify(path;export_to=joinpath(path,"draws.jsonl"))
        println(JSON.json(evaluate_studies(path);pretty=true))
    else
        fail("unknown command: $command")
    end
end
main(ARGS)
