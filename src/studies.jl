"""Summarize paired scores from a verified, ordered game trace."""
function evaluate_studies(dir)
    meta=JSON.parsefile(joinpath(dir,"manifest.json"))
    slots=meta["nodes"]
    path=joinpath(dir,"nodes.jsonl")
    bytes2hex(open(sha256,path))==meta["artifacts"]["nodes.jsonl"] || error("unverified scores")
    required=[m*"_"*s for m in ("prior","full","masked") for s in ("logloss","brier")]
    n=meta["steps"]
    rows=Dict{String,Float64}[]
    open(path) do io
        for t in 1:n
            r=Dict{String,Float64}()
            for site in slots
                line=JSON.parse(readline(io))
                k=site["name"]
                line["t"]==t && line["node"]==k || error("trace misalignment at $t/$k")
                if k in required && line["status"]!="inactive"
                    r[k]=line["value"]
                end
            end
            isempty(r) && continue
            length(r)==length(required) || error("incomplete pair at $t")
            push!(rows,r)
        end
        eof(io) || error("extra trace rows")
    end
    isempty(rows) && error("no paired pitches")
    results=Dict{String,Any}()
    for (study,baseline) in (("primary","prior"),("second","masked"))
        stats=Dict{String,Any}("baseline"=>baseline,"treatment"=>"full","pitches"=>length(rows))
        for score in ("logloss","brier")
            a=[r[baseline*"_"*score] for r in rows]
            b=[r["full_"*score] for r in rows]
            d=a.-b
            stats[score]=(;baseline=mean(a),full=mean(b),mean_gain=mean(d),
                          median_gain=median(d),improved=count(>(0),d),tied=count(iszero,d))
        end
        results[study]=stats
    end
    result=(;model_sha256=meta["model_sha256"],seed=meta["seed"],
             complete_game=meta["complete_game"],events=n,score=meta["score"],
             node_records=meta["records"],trace_sha256=meta["artifacts"]["nodes.jsonl"],
             results)
    JSON.json(joinpath(dir,"studies.json"),result;pretty=true)
    result
end
