module GNNBaseball
using Random, SHA, JSON, TOML
include("graph.jl")
include("rules.jl")
include("kernels.jl")
include("factors.jl")
include("trace.jl")
include("audit.jl")
include("studies.jl")
export simulate, evaluate_studies
const ROOT=normpath(joinpath(@__DIR__,".."))

"""Assertions this repository's suite ships. A drop below it is a gate failure."""
const MINIMUM_ASSERTIONS=68

"""Total assertions a testset tree recorded, summing nested testsets.

A `DefaultTestSet` counts only its own `@test` results, so reading `n_passed`
on the outer set reports zero for a suite whose tests all sit in nested sets.
"""
function assertion_total(ts)
    total=getproperty(ts,:n_passed)::Int
    for item in getproperty(ts,:results)
        hasfield(typeof(item),:n_passed) && (total+=assertion_total(item))
    end
    total
end

"""Fail when a suite collected fewer assertions than the gate requires.

Julia reports a withheld or emptied suite exactly like a clean one: no failure,
exit 0. The gate therefore states how much work it expects and refuses to pass
on less.
"""
function require_assertions(passed::Integer, minimum::Integer=MINIMUM_ASSERTIONS)
    passed>=minimum || error("gate: suite ran $passed assertions, expected at least $minimum")
    return passed
end

"""Fail unless a finished testset tree proves the expected amount of work."""
require_suite(ts)=require_assertions(assertion_total(ts))

# Give the existing parsers the same immutable bytes that enter the manifest.
struct SourceText
    text::String
end
read_source(path)=SourceText(read(path,String))
source_sha256(source::SourceText)=bytes2hex(sha256(source.text))
Base.readlines(source::SourceText)=readlines(IOBuffer(source.text))
TOML.parsefile(source::SourceText)=TOML.parse(source.text)
JSON.parsefile(source::SourceText)=JSON.parse(source.text)

struct ModelSources
    files::Dict{String,SourceText}
end
Base.joinpath(models::ModelSources,name::AbstractString)=models.files[name]

function settings(path,study)
    cfg=TOML.parsefile(study)
    if !isempty(path)
        for (section,entries) in TOML.parsefile(path), (key,value) in entries
            haskey(cfg[section],key) || error("unknown parameter $section.$key")
            cfg[section][key]=value
        end
    end
    for (h,d,s) in values(cfg["observers"])
        0<h<1 && min(d,s)>0 || error("bad sensory channel")
    end
    for (section,keys) in (("policy",["accept","steal_attempt","steal_success","foul"]),
                           ("contact",["hbp","hit","double_play","base","strike_threshold"]),
                           ("park",["error_rate"]))
        all(0<=cfg[section][k]<=1 for k in keys) || error("invalid $section probability")
    end
    for (section,keys) in (("policy",["command_sd","velocity_sd","starter_limit","reliever_limit"]),
                           ("contact",["angle_sd","exit_sd"]),("study",["cell_mass","pool_strength"]))
        all(cfg[section][k]>0 for k in keys) || error("invalid $section scale")
    end
    for k in ("fastball_tilt","breaking_tilt","history_weight","fatigue_sd")
        cfg["policy"][k]>=0 || error("negative $k")
    end
    weights=cfg["contact"]["hit_weights"]
    length(weights)==3 && minimum(weights)>=0 && sum(weights)>0 || error("invalid weights")
    cfg
end

function step!(graph,lag,inputs,rng,log,t,observed)
    current=Dict{String,Any}()
    used=Set{String}()
    for s in graph
        args=isempty(s.parents) ? Any[inputs[s.name]] : Any[current[k] for k in s.parents]
        ll=s.op=="Bayes" && !absent(args[1]) ? likelihood(args[2:end]...) : Float64[]
        evidence_data=isempty(ll) ? Float64[] : [args[2];args[3];args[4];args[5];args[6]]
        q=site(pack(s.op,args),evidence_data)
        clampvalue=get(observed,s.name,nothing)
        if clampvalue!==nothing
            q isa PointMass && error("cannot clamp deterministic or inactive $(s.name)")
            isempty(ll) || error("a belief is not an observation")
            push!(used,s.name)
        end
        value=if q isa PointMass
            mean(q)
        elseif !isempty(ll)
            collect(probs(q))
        elseif clampvalue!==nothing
            x=Float64(clampvalue)
            isfinite(logpdf(q,x)) || error("outside support at $t/$(s.name)")
            x
        else
            Float64(rand(rng,q))
        end
        if !absent(value)
            s.width==0 || length(value)==s.width || error("dimension of $(s.name)")
            all(isfinite,value) || error("invalid state $(s.name)")
        end
        current[s.name]=value
        record!(log,s,t,value,q,args,ll,clampvalue!==nothing)
    end
    used==Set(keys(observed)) || error("unused observations at $t")
    for (name,source) in lag
        inputs[name]=current[source]
    end
    current
end

function simulate(out;config="",data=joinpath(ROOT,"data","empirical.json"),observations="",
                  dir=joinpath(ROOT,"models"),limit=nothing)
    study=read_source(joinpath(ROOT,"settings","study.toml"))
    cfg=settings(config,study)
    seed=cfg["study"]["seed"]
    rng=Xoshiro(seed)
    model_files=filter(x->endswith(x,".gnn.md") || x=="composition.toml",readdir(dir))
    models=ModelSources(Dict(name=>read_source(joinpath(dir,name)) for name in model_files))
    graph,lag,inputs=compile_graph(models)
    inputs["automatic"]=Float64(cfg["game"]["automatic_runner"])
    sample=read_source(data)
    inputs["counts"]=readcounts(sample)
    inputs["density"]=findfirst(==(cfg["game"]["density"]),MODES)
    isnothing(inputs["density"]) && error("unsupported density")
    for s in graph
        s.op=="Parameter" || continue
        section,k=split(s.name,"_",limit=2)
        inputs[s.name]=cfg[section][k]
    end
    n=something(limit,cfg["game"]["limit"])
    obs=isempty(observations) ? nothing : JSON.parse.(readlines(observations))
    if obs!==nothing
        n=min(n,length(obs))
    end
    n>0 || error("empty run")
    isdir(out) && !isempty(readdir(out)) && error("choose a fresh run directory")
    mkpath(out)
    hashes=Dict(name=>source_sha256(models.files[name]) for name in model_files)
    sources=filter(x->endswith(x,".jl"),readdir(@__DIR__,join=true))
    push!(sources,joinpath(ROOT,"Manifest.toml"),joinpath(ROOT,"Project.toml"))
    for path in sources
        hashes[basename(path)]=bytes2hex(sha256(read(path)))
    end
    hashes["study.toml"]=source_sha256(study)
    hashes[basename(data)]=source_sha256(sample)
    digest=bytes2hex(sha256(join(sort(collect(values(hashes))))))
    meta=Dict{String,Any}("model_sha256"=>digest,"files"=>hashes,"configuration"=>cfg,
        "observations"=>obs===nothing ? nothing : bytes2hex(sha256(read(observations))),
        "julia"=>string(VERSION),"rxinfer"=>string(pkgversion(RxInfer)),
        "seed"=>seed,"nodes"=>graph,"lag"=>lag,"events"=>String.(EVENTS),"types"=>TYPES,
        "centers"=>[V,X,Z],"initial"=>Dict(k=>inputs[k] for k in keys(lag)))
    log=Trace(out,digest)
    try
        for t in 1:n
            inputs["clock"]=t
            v=step!(graph,lag,inputs,rng,log,t,obs===nothing ? Dict() : obs[t])
            jsonline(log.events,(;t,event=String(EVENTS[Int(v["event"])]),runs=v["runs"],
                delivery=absent(v["delivery"]) ? nothing : v["delivery"],
                inning=v["inning"],side=v["side"],score=v["next_score"],final=v["next_final"]))
            meta["steps"]=t
            if inputs["final"]==1
                obs!==nothing && t<n && error("observations after game end")
                break
            end
        end
    finally
        close(log.nodes); close(log.vectors); close(log.events)
    end
    meta["complete_game"]=inputs["final"]==1
    meta["score"]=inputs["score"]
    meta["records"]=log.records
    meta["status_counts"]=log.totals
    meta["max_identity_error"]=log.maxgap
    meta["records"]==meta["steps"]*length(graph) || error("trace gap")
    meta["artifacts"]=Dict(f=>bytes2hex(open(sha256,joinpath(out,f))) for f in ("nodes.jsonl","events.jsonl","vectors.f64"))
    JSON.json(joinpath(out,"manifest.json"),meta;pretty=true)
    println((steps=meta["steps"],nodes=length(graph),rows=log.records,final=meta["complete_game"],score=inputs["score"],gap=log.maxgap))
end
end
