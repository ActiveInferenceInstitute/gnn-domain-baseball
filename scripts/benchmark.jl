using GNNBaseball, JSON, Statistics

"""Measure warm simulation including trace writes, excluding audit and compilation."""
function benchmark(dest, sizes=[8,16,32], repeats=3)
    ispath(dest) && error("choose a new result file")
    mktempdir() do tmp
        simulate(joinpath(tmp,"warmup");limit=first(sizes))
        results=Dict{Int,Any}()
        for r in 1:repeats, n in (iseven(r) ? reverse(sizes) : sizes)
            dir=joinpath(tmp,"run-$n-$r")
            GC.gc()
            timing=@timed simulate(dir;limit=n)
            m=JSON.parsefile(joinpath(dir,"manifest.json"))
            m["steps"]==n || error("game ended before benchmark horizon")
            row=get!(results,n,Dict("seconds"=>Float64[],"bytes"=>Int[],
                "records"=>m["records"],"model_sha256"=>m["model_sha256"]))
            row["model_sha256"]==m["model_sha256"] || error("model changed during benchmark")
            push!(row["seconds"],timing.time)
            push!(row["bytes"],timing.bytes)
        end
        for n in sizes
            row=results[n]
            row["linear_estimate_s"]=median(results[first(sizes)]["seconds"])*n/first(sizes)
            row["median_s"]=median(row["seconds"])
        end
        length(unique(row["model_sha256"] for row in values(results)))==1 ||
            error("model changed during benchmark")
        JSON.json(dest,(;cpu=Sys.CPU_NAME,julia=string(VERSION),threads=Threads.nthreads(),
                         optimization=Base.JLOptions().opt_level,results);pretty=true)
    end
end
abspath(PROGRAM_FILE)==(@__FILE__) && benchmark(only(ARGS))
