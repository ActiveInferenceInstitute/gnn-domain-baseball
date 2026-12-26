include("domain.jl")
using Statistics

"""Measure warm simulation including trace writes, excluding audit and compilation."""
function benchmark(dest, sizes=[8,16,32], repeats=3)
    ispath(dest) && error("choose a new result file")
    data=joinpath(root,"data","empirical.json")
    identity=run_identity(data)
    mktempdir() do tmp
        warmup=joinpath(tmp,"warmup")
        simulate(warmup;data,limit=first(sizes))
        checked_manifest(warmup,identity,data)
        results=Dict{Int,Any}()
        for r in 1:repeats, n in (iseven(r) ? reverse(sizes) : sizes)
            dir=joinpath(tmp,"run-$n-$r")
            require_run_sources(identity,data)
            GC.gc()
            timing=@timed simulate(dir;data,limit=n)
            m=checked_manifest(dir,identity,data)
            m["steps"]==n || error("game ended before benchmark horizon")
            row=get!(results,n) do
                Dict("seconds"=>Float64[],"bytes"=>Int[],
                     "records"=>m["records"],"model_sha256"=>identity.digest)
            end
            push!(row["seconds"],timing.time)
            push!(row["bytes"],timing.bytes)
        end
        for n in sizes
            row=results[n]
            row["linear_estimate_s"]=median(results[first(sizes)]["seconds"])*n/first(sizes)
            row["median_s"]=median(row["seconds"])
        end
        require_run_sources(identity,data)
        JSON.json(dest,(;cpu=Sys.CPU_NAME,julia=string(VERSION),threads=Threads.nthreads(),
                         optimization=Base.JLOptions().opt_level,results);pretty=true)
    end
end
abspath(PROGRAM_FILE)==(@__FILE__) && benchmark(only(ARGS))
