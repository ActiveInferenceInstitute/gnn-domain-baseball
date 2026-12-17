using Test, TOML
if !isdefined(Main,:PitchLab)
    include("engine.jl")
end
const PL=PitchLab
@testset "Composition and temporal binding" begin
    src=joinpath(PL.ROOT,"gnn")
    g,lag,init=PL.compile_graph(src)
    @test length(g)==294
    @test length(lag)==13
    @test count(x->x.op=="Bayes",g)==14
    @test length(unique(x.section for x in g))==7
    @test init["inning"]==1
    mktempdir() do dir
        cp(src,joinpath(dir,"model"))
        file=joinpath(dir,"model","battery.gnn.md")
        original=read(file,String)
        for (a,b) in [("Draw(execution)","Draw(hitter)"),("arm[1","arm[3"),
                      ("delivery>kind","call>kind"),("Kind(delivery)","Unknown(delivery)")]
            write(file,replace(original,a=>b))
            @test_throws Exception PL.compile_graph(dirname(file))
        end
    end
end
@testset "RxInfer predictive and transition sites" begin
    ev(op,args...)=PL.mean(PL.site(PL.pack(op,args)))
    rule(event;inning=1,side=0,outs=0,b=0,s=0,bases=[0.,0.,0.],score=[0.,0.])=
        ev("Rules",PL.code(event),inning,side,outs,b,s,bases,score,[0.,0.],1,1)
    @test rule(:ball;b=3,bases=[2.,3.,4.])[15]==1
    @test rule(:foul;s=2)[5]==2
    @test rule(:miss;s=2,outs=2)[2]==1
    @test rule(:caught;outs=2,bases=[3.,0.,0.])[11]==0
    @test rule(:steal;bases=[3.,0.,0.])[6:8]==[0,3,0]
    @test rule(:out;inning=9,side=1,outs=2)[7]==9
    @test rule(:out;inning=9,outs=2,score=[0.,1.])[13]==1
    @test rule(:homer;inning=9,side=1,bases=[2.,3.,4.])[15]==4
    @test rule(:double;inning=9,side=1,bases=[2.,3.,4.])[15]==1
    @test rule(:double_play;outs=1,bases=[2.,0.,0.])[2]==1
    @test rule(:sac_fly;bases=[0.,0.,4.])[15]==1
    @test ev("Load",[96.,0.],0,1,1)==[1.,0.]
    @test ev("Advance",[0.,0.],1,1)==[0.,1.]
    @test ev("Swing",.8,2,0,-3.,4.,.5,-.2)>ev("Swing",.1,2,0,-3.,4.,.5,-.2)
    @test isnan(ev("Identity12",1,100,1,1,[0.,0.,0.]))
    @test ev("Identity12",1,100,1,1,[5.,0.,0.])==5
    @test ev("Resolve",1,1,fill(NaN,11)...)==PL.code(:steal)
    counts=PL.readcounts(joinpath(PL.ROOT,"empirical.json"))
    for i=1:5
        p=ev("Fit",counts,.02,60,i)
        @test sum(p)≈4242.5
        @test minimum(p)>0
    end
end
@testset "Evidence isolation" begin
    prior=fill(1/1125,1125)
    cue=[4.,94.,0.,2.5,.6,4.,.6]
    function posterior(c)
        PL.probs(PL.site(PL.pack("Bayes",[prior]),c))
    end
    q=posterior(cue)
    @test sum(q)≈1
    @test PL.marginal(q,1)[4]≈.6
    @test PL.marginal(posterior([4.,94.,0.,2.5,.9,4.,.6]),1)[4]≈.9
    @test PL.marginal(q,2)[4]>PL.marginal(q,2)[1]
    @test PL.marginal(q,3)[3]>PL.marginal(q,3)[1]
end
