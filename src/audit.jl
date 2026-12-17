module Audit
using JSON, SHA, Statistics

function expand(io,x)
    x isa AbstractDict || return x
    seek(io,x["offset"])
    reinterpret(Float64,ltoh.(read!(io,Vector{UInt64}(undef,x["length"]))))
end
function verify(dir; export_to=nothing)
    meta=JSON.parsefile(joinpath(dir,"manifest.json"))
    for (f,digest) in meta["artifacts"]
        @assert bytes2hex(open(sha256,joinpath(dir,f)))==digest
    end
    steps=meta["steps"]
    slots=meta["nodes"]
    @assert length(unique(s["name"] for s in slots))==length(slots)
    prev=meta["initial"]
    n=0
    inferred=0
    maxdelta=0.
    events=JSON.parse.(readlines(joinpath(dir,"events.jsonl")))
    @assert length(events)==steps
    exported=String[]
    open(joinpath(dir,"vectors.f64")) do vec
        open(joinpath(dir,"nodes.jsonl")) do io
            for t=1:steps
                v=Dict{String,Any}()
                draws=Dict{String,Float64}()
                for s in slots
                    row=JSON.parse(readline(io))
                    k=s["name"]
                    @assert row["node"]==k && row["t"]==t && row["op"]==s["op"]
                    @assert all(haskey(v,p) for p in s["parents"])
                    n+=1
                    x=v[k]=expand(vec,row["value"])
                    pred=expand(vec,row["prediction"])
                    if row["status"]=="inactive"
                        @assert all(isnothing(row[key]) for key in ("value","prediction","vfe","surprise","prediction_error"))
                        continue
                    end
                    @assert all(isfinite,x) && (s["width"]==0 || length(x)==s["width"])
                    @assert all(isfinite(row[key]) for key in ("vfe","surprise","entropy","prediction_error"))
                    if row["status"]=="inferred"
                        inferred+=1
                        @assert sum(x)≈1 && minimum(x)>=0 && sum(pred)≈1
                        @assert abs(row["vfe"]-row["surprise"])<1e-8
                        @assert abs(row["energy"]-row["entropy"]-row["vfe"])<1e-9
                        @assert row["kl"]>=-1e-9 && abs(sum(row["innovation"]["type"]))<1e-9
                        # Independent likelihood check with direct multiplication in cell order.
                        a=[v[p] for p in s["parents"]]
                        @assert a[1]==pred
                        h,sv,sx=a[6]
                        evidence=0.
                        post=zeros(length(x))
                        for j in eachindex(x)
                            z,y,u,c=Tuple(CartesianIndices((5,5,5,9))[j])
                            d=((a[3]-meta["centers"][1][u])/sv)^2+
                              ((a[4]-meta["centers"][2][y])/sx)^2+
                              ((a[5]-meta["centers"][3][z])/sx)^2
                            post[j]=pred[j]*(a[2]==c ? h : (1-h)/8)*exp(-d/2)/((2pi)^1.5*sv*sx^2)
                            evidence+=post[j]
                        end
                        @assert abs(-log(evidence)-row["surprise"])<1e-8
                        maxdelta=max(maxdelta,maximum(abs.(post./evidence.-x)))
                        @assert maxdelta<1e-10
                    elseif row["status"]=="deterministic"
                        @assert x==pred && row["vfe"]==0
                    else
                        draws[k]=x
                    end
                end
                for (k,next) in meta["lag"]
                    @assert v[k]==prev[k]
                end
                @assert v["clock"]==t && 0<=v["balls"]<=3 && 0<=v["strikes"]<=2
                @assert v["outs"]<3 && v["next_outs"]<=3
                @assert v["next_score"]==events[t]["score"]
                @assert sum(v["next_score"])-sum(v["score"])==v["runs"]
                @assert v["next_final"]==0 || t==steps
                @assert (v["delivery"]===nothing)==(v["attempt"]==1)
                prev=Dict(k=>v[next] for (k,next) in meta["lag"])
                push!(exported,JSON.json(draws))
            end
            @assert eof(io)
        end
    end
    @assert n==meta["records"]==length(slots)*steps
    @assert inferred==meta["status_counts"]["inferred"]
    @assert prev["score"]==meta["score"] && (prev["final"]==1)==meta["complete_game"]
    if export_to!==nothing
        open(export_to,"w") do f
            foreach(line->println(f,line),exported)
        end
    end
    println((;steps,n,inferred,maxdelta))
end
end
if abspath(PROGRAM_FILE)==@__FILE__
    Audit.verify(ARGS[1];export_to=get(ARGS,2,nothing))
end
