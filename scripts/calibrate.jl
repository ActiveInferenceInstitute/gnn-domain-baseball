using GNNBaseball, JSON, Statistics

"""Check posterior mass against delivered cells, including ties at credible-set boundaries."""
function calibrate(dir, dest)
    GNNBaseball.Audit.verify(dir)
    meta=JSON.parsefile(joinpath(dir,"manifest.json"))
    totals=Dict{String,Vector{NamedTuple}}()
    open(joinpath(dir,"vectors.f64")) do io
        for line in eachline(joinpath(dir,"nodes.jsonl"))
            row=JSON.parse(line)
            row["status"]=="inferred" || continue
            v=row["value"]
            seek(io,v["offset"])
            q=reinterpret(Float64,ltoh.(read!(io,Vector{UInt64}(undef,v["length"]))))
            push!(get!(totals,row["node"],NamedTuple[]),(;t=row["t"],q))
        end
    end
    truth=[JSON.parse(line)["delivery"] for line in eachline(joinpath(dir,"events.jsonl"))]
    report=Dict{String,Any}()
    for (name,obs) in totals
        entries=Any[]
        for target in (0.5,0.8,0.95)
            hits=0
            mass=0.0
            for (t,q) in obs
                s=sort(q;rev=true)
                cutoff=s[searchsortedfirst(cumsum(s),target)]
                mass+=sum(x for x in q if x>=cutoff)
                hits+=q[Int(truth[t])]>=cutoff
            end
            push!(entries,(;target,mean_mass=mass/length(obs),coverage=hits/length(obs),hits))
        end
        report[name]=(;n=length(obs),entries)
    end
    JSON.json(dest,(;trace_sha256=meta["artifacts"]["nodes.jsonl"],report);pretty=true)
end
abspath(PROGRAM_FILE)==(@__FILE__) && calibrate(ARGS...)
