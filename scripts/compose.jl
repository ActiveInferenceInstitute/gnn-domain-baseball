# Authoring helpers only. Runtime reads the compiled GNN, never this file.
using TOML
const ROOT=joinpath(@__DIR__,"..","models")
const cfg=TOML.parsefile(joinpath(@__DIR__,"..","settings","study.toml"))
const fields=Dict("inning"=>1,"side"=>1,"outs"=>1,"balls"=>1,"strikes"=>1,
    "bases"=>3,"score"=>2,"order"=>2,"workload"=>2,"bullpen"=>2,"final"=>1,"automatic"=>1)
const roles=["pitcher","catcher","batter","umpire",["fielder$i" for i=3:9]...,["runner$i" for i=1:3]...]
const widths=Dict{String,Int}()
const files=String[]
const equations=String[]
const imported=Set{String}()
const edges=String[]
const locals=String[]
const units=Dict{String,String}()
function node(name,op,parents="";dim=1,unit="index")
    haskey(widths,name) && error("duplicate $name")
    for p in split(parents)
        haskey(widths,p) || error("undefined $p")
        p in locals || push!(imported,p)
        push!(edges,"$p>$name")
    end
    push!(locals,name)
    widths[name]=dim
    units[name]=unit
    push!(equations,"$name = $op("*join(split(parents),",")*")")
end
function finish(name,description)
    filename=name*".gnn.md"
    push!(files,filename)
    open(joinpath(ROOT,filename),"w") do io
        println(io,"## GNNSection\nBaseballFilter\n\n## GNNVersionAndFlags\nGNN v1\n\n## ModelName\n$name\n\n## ModelAnnotation\n$description")
        println(io,"\n## StateSpaceBlock")
        for v in [sort(collect(imported)); locals]
            println(io,"$v[$(widths[v]==0 ? "H" : string(widths[v])),type=float] # $(v in imported ? "port" : "node") $(units[v])")
        end
        println(io,"\n## Connections")
        println(io,join(edges,"\n"))
        println(io,"\n## InitialParameterization")
        println(io,"# Parameters are bound by name from study.toml. H is one sentinel plus four fields per previous delivery.")
        for k in locals
            if k in keys(fields) && k!="automatic"
                println(io,k,"={(",join(fill(k=="inning" ? 1 : 0,widths[k]),", "),")}")
            end
        end
        println(io,"\n## Equations")
        println(io,join(equations,"\n"))
        println(io,"\n## Time\nTime=t\nDynamic\nDiscrete\nModelTimeHorizon=Unbounded")
        println(io,"\n## Footer\nPitch Lab directed filter. Units, lag ports and kernel definitions in KERNELS.md.")
    end
    empty!(locals);empty!(imported);empty!(edges);empty!(equations)
end
node("clock","Input")
for k in sort(collect(keys(fields)))
    node(k,"Lag";dim=fields[k])
end
node("history","Lag";dim=0,unit="sparse_records")
node("counts","Input";dim=1125,unit="pitches")
node("study_cell_mass","Parameter";unit="pseudocount")
node("study_pool_strength","Parameter";unit="pseudocount")
node("density","Input")
node("population","Fit","counts study_cell_mass study_pool_strength density";dim=1125,unit="mass")
for section in ("park","policy","contact","observers")
    for (k,v) in sort(collect(cfg[section]),by=first)
        node(section*"_"*k,"Parameter";dim=length(v),unit=section=="observers" ? "prob_mph_ft" : "setting")
    end
end
node("defense","Opposite","side")
node("hitter","Hitter","side order")
node("attempt","Attempt","bases policy_steal_attempt")
node("safe","Steal","attempt policy_steal_success")
node("throwing","Complement","attempt")
node("change","Relieve","throwing defense bullpen workload balls strikes policy_starter_limit policy_reliever_limit")
node("next_bullpen","Advance","bullpen defense change";dim=2)
node("next_workload","Load","workload defense change throwing";dim=2)
node("arm","Pitcher","defense next_bullpen")
node("fatigue","Fatigue","next_workload defense throwing";unit="hundred_pitches")
finish("context","Lagged scoreboard and learned history, exogenous settings, steal branch and pitcher rotation.")
node("forecast","Forecast","throwing population history arm balls strikes policy_fastball_tilt policy_breaking_tilt policy_history_weight";dim=1125,unit="probability")
node("call","Draw","forecast")
node("accept","Coin","throwing policy_accept")
node("intent","Intent","call accept forecast")
for (n,p) in [("execution","intent"),("target","call")]
    node(n,"Command","$p forecast fatigue policy_command_sd policy_fatigue_sd policy_velocity_sd";dim=1125,unit="probability")
end
node("delivery","Draw","execution")
for (i,k) in enumerate(["kind","speed","x","z"])
    node(k,["Kind","Speed","Lateral","Height"][i],"delivery";unit=["code","mph","ft","ft"][i])
end
node("next_history","Learn","history arm balls strikes delivery";dim=0,unit="sparse_records")
finish("battery","Catcher call, command, realized pitch and next history. Memory is available only at the next step.")
for (i,r) in enumerate(roles)
    role=replace(r,r"\d"=>"")
    sense="observers_$role"
    node(r*"_id","Identity$i","throwing arm hitter defense bases")
    parents=r=="pitcher" ? "execution" : r=="catcher" ? "target forecast policy_accept" : "forecast"
    node(r*"_prior","Prior","$(r)_id $parents";dim=1125,unit="probability")
    for (suffix,k,op,unit) in [("type","kind","Label","code"),("mph","speed","Velocity","mph"),("x","x","Spatial","ft"),("z","z","Spatial","ft")]
        node(r*"_cue_"*suffix,op,"$(r)_id $k $sense";unit=unit)
    end
    node(r*"_belief","Bayes","$(r)_prior $(r)_cue_type $(r)_cue_mph $(r)_cue_x $(r)_cue_z $sense";dim=1125,unit="probability")
    for (k,d) in [("Type",9),("Speed",5),("X",5),("Z",5),("Zone",1)]
        node(r*"_"*lowercase(k),"Marginal"*k,r*"_belief";dim=d,unit="probability")
    end
    if i in [4,11,14]
        finish(["core","field","runners"][i==4 ? 1 : i==11 ? 2 : 3],"Private signals and conditional joint beliefs. Absent runners and between-pitch events use inactive sites.")
    end
end
node("expected_speed","Expectation","batter_speed";unit="mph")
node("swing_p","Swing","batter_zone strikes balls policy_swing_intercept policy_swing_zone policy_swing_strike policy_swing_ball";unit="probability")
node("swing","Coin","throwing swing_p")
node("hbp","HitByPitch","swing x contact_hbp_offset contact_hbp")
node("called","Call","swing hbp umpire_zone catcher_zone contact_framing contact_strike_threshold")
node("touch","Touch","swing speed expected_speed batter_type kind x contact_base contact_timing contact_recognition contact_lateral")
node("foul","Coin","touch policy_foul")
node("fair","Complement","foul")
node("exit_speed","Exit","fair speed expected_speed contact_exit_mean contact_exit_sd";unit="mph")
node("angle","Angle","fair contact_angle_mean contact_angle_sd";unit="degree")
node("spray","Spray","fair";unit="degree")
node("distance","Carry","exit_speed angle park_wind_out_mph park_temp_f park_altitude_ft contact_carry contact_loft contact_optimum contact_wind contact_temperature contact_elevation";unit="ft")
node("fielder","Field","angle spray")
node("readiness","Ready","fielder kind "*join(["fielder$(i)_type" for i=3:9]," ");unit="probability")
node("homer","HomeRun","distance angle park_fence_ft")
node("misplay","Misplay","homer park_error_rate")
node("hit","Hit","misplay exit_speed readiness contact_hit contact_exit_bonus contact_defense")
node("advance","Bases","hit contact_hit_weights")
node("double_play","DoublePlay","hit outs bases angle contact_double_play")
node("sacrifice","Sacrifice","double_play outs bases distance angle contact_sac_distance")
node("outcome","Resolve","attempt safe swing hbp called touch foul homer misplay hit advance double_play sacrifice")
finish("action","Belief-driven swing, contact, fielding and runner outcomes on mutually exclusive branches.")
node("transition","Rules","outcome inning side outs balls strikes bases score order automatic hitter";dim=15,unit="record")
for k in ("inning","side","outs","balls","strikes","bases","score","order","final","event","runs")
    node(k in ("event","runs") ? k : "next_"*k,"Read_"*k,"transition";dim=get(fields,k,1))
end
node("next_automatic","Copy","automatic")
finish("rules","Legal count, lineup, scoring and base transitions. Next variables bind to lag inputs at the next event.")
# Evaluation sites are downstream of the outcome. No score is a policy input.
for (name,q) in [("prior","batter_prior"),("full","batter_belief")]
    node(name*"_logloss","LogLoss","delivery $q";unit="nats")
    node(name*"_brier","ZoneBrier","delivery $q";unit="squared_error")
end
finish("primary","Score the pre-cue forecast and posterior on the same hidden cell. Scores are evaluator-only.")
node("masked_sensor","MaskLabel","observers_batter";dim=3,unit="prob_mph_ft")
node("masked_belief","Bayes","batter_prior batter_cue_type batter_cue_mph batter_cue_x batter_cue_z masked_sensor";dim=1125,unit="probability")
node("masked_logloss","LogLoss","delivery masked_belief";unit="nats")
node("masked_brier","ZoneBrier","delivery masked_belief";unit="squared_error")
finish("second","Evaluate the same speed and location cues under a uniform type channel. This posterior cannot affect decisions.")
open(joinpath(ROOT,"composition.toml"),"w") do io
    println(io,"modules = ",repr(files))
    println(io)
    println(io,"[lag]")
    for k in sort([collect(keys(fields))...,"history"])
        println(io,k," = ",repr("next_"*k))
    end
end
