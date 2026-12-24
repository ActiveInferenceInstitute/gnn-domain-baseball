using Test

# Regression for the hole this floor closed: before it, `sh run.sh check` and
# `Pkg.test` both exited 0 on a test file that collected nothing. Each case
# below is a synthetic suite the old gate accepted and the new one rejects.
@testset "The gate refuses a suite that proves nothing" begin
    @test PL.require_assertions(PL.MINIMUM_ASSERTIONS, PL.MINIMUM_ASSERTIONS)==PL.MINIMUM_ASSERTIONS
    @test PL.require_assertions(PL.MINIMUM_ASSERTIONS+1, PL.MINIMUM_ASSERTIONS)==PL.MINIMUM_ASSERTIONS+1
    @test_throws ErrorException PL.require_assertions(0, PL.MINIMUM_ASSERTIONS)
    @test_throws ErrorException PL.require_assertions(PL.MINIMUM_ASSERTIONS-1, PL.MINIMUM_ASSERTIONS)

    mktempdir() do dir
        empty_suite=joinpath(dir,"empty_suite.jl")
        write(empty_suite,"using Test\n# A file that parses, loads and collects nothing.\n")
        runner=joinpath(dir,"runner.jl")
        write(runner,"""
        using GNNBaseball, Test
        const PL=GNNBaseball
        suite=@testset "synthetic empty suite" begin
            include($(repr(empty_suite)))
        end
        PL.require_assertions(PL.assertion_total(suite), 1)
        """)
        cmd=`$(Base.julia_cmd()) --startup-file=no --project=$(PL.ROOT) $runner`
        proc=run(pipeline(ignorestatus(cmd),stdout=devnull,stderr=devnull))
        @test !success(proc)
    end
end
