using Test, JSON, TOML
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
        GNNBaseball.simulate(out;observations=path)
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
        @test row(6,"swing")["status"]=="sampled"
        for baseline in ("prior","full","masked"), metric in ("logloss","brier")
            score=row(5,baseline*"_"*metric)
            @test score["status"]=="inactive"
            @test score["value"]===nothing
        end
        scores=GNNBaseball.evaluate_studies(out).results
        @test scores["primary"]["pitches"]==scores["second"]["pitches"]==5

        draws=joinpath(tmp,"draws.jsonl")
        GNNBaseball.Audit.verify(out;export_to=draws)

        source=joinpath(@__DIR__,"..","models")
        model=mkdir(joinpath(tmp,"no_evaluators"))
        composition=TOML.parsefile(joinpath(source,"composition.toml"))
        filter!(name->!(name in ("primary.gnn.md","second.gnn.md")),composition["modules"])
        for name in composition["modules"]
            cp(joinpath(source,name),joinpath(model,name))
        end
        open(joinpath(model,"composition.toml"),"w") do io
            TOML.print(io,composition)
        end

        # Keep the same seed and partial observations, not the full replay ledger:
        # a changed policy must not be hidden by clamping the last swing.
        without_scores=joinpath(tmp,"run_no_evaluators")
        GNNBaseball.simulate(without_scores;observations=path,dir=model)
        other_draws=joinpath(tmp,"draws_no_evaluators.jsonl")
        GNNBaseball.Audit.verify(without_scores;export_to=other_draws)
        @test JSON.parse.(readlines(other_draws))==JSON.parse.(readlines(draws))
        @test JSON.parse.(readlines(joinpath(without_scores,"events.jsonl")))==ev
        other_rows=JSON.parse.(readlines(joinpath(without_scores,"nodes.jsonl")))
        decisions=("attempt","change","call","accept","intent","swing_p","swing","outcome")
        decision_trace(trace)=[(r["t"],r["node"],r["status"],r["value"]) for r in trace if r["node"] in decisions]
        @test decision_trace(other_rows)==decision_trace(rows)

        second=joinpath(tmp,"replay")
        GNNBaseball.simulate(second;observations=draws)
        for file in ("events.jsonl","vectors.f64")
            @test read(joinpath(out,file))==read(joinpath(second,file))
        end
        write(path,"{\"inning\":2}\n")
        @test_throws ErrorException GNNBaseball.simulate(joinpath(tmp,"invalid");observations=path)
    end
end
