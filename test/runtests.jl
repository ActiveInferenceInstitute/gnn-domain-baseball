using GNNBaseball, Test, JSON, TOML
const PL=GNNBaseball

# The gate must prove work, not merely avoid a failure. Julia exits 0 for a
# suite that collects nothing, so an emptied or restructured test file used to
# pass both `Pkg.test` and `sh run.sh check` with no assertions executed.
# `require_suite` refuses to pass on less than MINIMUM_ASSERTIONS.
suite=@testset "GNNBaseball suite" begin
    include("tests.jl")
    include("scenario_tests.jl")
    include("gate_tests.jl")

    @testset "Composition lag order is deterministic" begin
        lines=readlines(joinpath(PL.ROOT,"models","composition.toml"))
        start=findfirst(==("[lag]"),lines)
        keys=String[]
        for line in lines[start+1:end]
            isempty(strip(line)) && continue
            push!(keys,strip(split(line," = ")[1]))
        end
        @test keys==sort(keys)
    end

    @testset "Scoring without information leakage" begin
        q=fill(1/1125,1125)
        predict(op,args...)=PL.mean(PL.site(PL.pack(op,args)))
        @test predict("LogLoss",1,q)≈log(1125)
        @test predict("ZoneBrier",1,q)≈(9/25)^2
        @test predict("ZoneBrier",13,q)≈(1-9/25)^2
        sensor=predict("MaskLabel",[0.6,4.,0.6])
        @test sensor==[1/9,4.,0.6]
        belief(k)=PL.probs(PL.site(PL.pack("Bayes",[q]),[k;94.;0.;2.5;sensor]))
        @test belief(1)≈belief(9)
        mktempdir() do tmp
            model=joinpath(tmp,"models")
            cp(joinpath(PL.ROOT,"models"),model)
            p=joinpath(model,"core.gnn.md")
            write(p,replace(read(p,String),"batter_belief = Bayes(batter_prior,"=>"batter_belief = Bayes(batter_prior,delivery,"))
            @test_throws Exception PL.compile_graph(model)
            out=joinpath(tmp,"game")
            simulate(out;limit=4)
            result=evaluate_studies(out)
            @test result.node_records==1208
            @test result.results["primary"]["pitches"]==result.results["second"]["pitches"]
            @test result.results["primary"]["logloss"].full==result.results["second"]["logloss"].full
            open(joinpath(out,"nodes.jsonl"),"a") do io
                println(io,"{}")
            end
            @test_throws ErrorException evaluate_studies(out)
        end
    end
end

PL.require_suite(suite)
