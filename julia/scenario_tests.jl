using Test, JSON
if !isdefined(Main,:PitchLab)
    include("engine.jl")
end
if !isdefined(Main,:Audit)
    include("audit.jl")
end
@testset "Gated events and replay" begin
    mktempdir() do tmp
        path=joinpath(tmp,"forced.jsonl")
        # Four taken pitches outside the zone force a walk. The next step
        # tests an off-pitch steal and an absent observer on that step.
        taken=Dict("swing"=>0,"delivery"=>1,"umpire_cue_x"=>-2.,"umpire_cue_z"=>0.5,"hbp"=>0)
        open(path,"w") do io
            for _ in 1:4
                println(io,JSON.json(taken))
            end
            println(io,JSON.json(Dict("attempt"=>1,"safe"=>1)))
            println(io,"{}")
        end
        out=joinpath(tmp,"run")
        PitchLab.simulate(out;observations=path)
        ev=JSON.parse.(readlines(joinpath(out,"events.jsonl")))
        @test ev[4]["event"]=="walk"
        @test ev[5]["event"]=="steal"
        @test ev[5]["delivery"]===nothing
        @test ev[6]["delivery"]!==nothing
        rows=JSON.parse.(readlines(joinpath(out,"nodes.jsonl")))
        row(t,name)=only(r for r in rows if r["t"]==t && r["node"]==name)
        @test row(5,"batter_belief")["status"]=="inactive"
        @test row(6,"runner2_belief")["status"]=="inferred"
        @test row(6,"runner1_belief")["status"]=="inactive"
        @test row(5,"next_history")["value"]==row(5,"history")["value"]
        draws=joinpath(tmp,"draws.jsonl")
        Audit.verify(out;export_to=draws)
        second=joinpath(tmp,"replay")
        PitchLab.simulate(second;observations=draws)
        for file in ("events.jsonl","vectors.f64")
            @test read(joinpath(out,file))==read(joinpath(second,file))
        end
        write(path,"{\"inning\":2}\n")
        @test_throws ErrorException PitchLab.simulate(joinpath(tmp,"invalid");observations=path)
    end
end
