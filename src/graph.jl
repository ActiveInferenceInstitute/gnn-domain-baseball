using TOML, SHA, JSON
struct Site
    name::String
    section::String
    op::String
    parents::Vector{String}
    width::Int
    unit::String
end
function compile_graph(dir)
    spec=TOML.parsefile(joinpath(dir,"composition.toml"))
    graph=Site[]
    known=Dict{String,Tuple{Int,String}}()
    initial=Dict{String,Any}("history"=>[0.])
    modules=spec["modules"]
    allunique(modules) || error("repeated module")
    for file in modules
        occursin(r"^[a-z][a-z_]*\.gnn\.md$",file) || error("invalid module filename")
        section=""
        declared=Dict{String,Tuple{Int,String}}()
        links=Set{String}()
        expected=Set{String}()
        ports=Set{String}()
        for line in strip.(readlines(joinpath(dir,file)))
            if startswith(line,"## ")
                section=line[4:end]
                continue
            end
            (isempty(line) || startswith(line,"#")) && continue
            if section=="StateSpaceBlock"
                m=match(r"^(\w+)\[(H|\d+),type=float\] # (port|node) (\w+)$",line)
                isnothing(m) && error("invalid declaration $line")
                k,d,scope,u=m.captures
                haskey(declared,k) && error("duplicate $k")
                declared[k]=(d=="H" ? 0 : parse(Int,d),u)
                if scope=="port"
                    known[k]==declared[k] || error("incompatible port $k")
                    push!(ports,k)
                end
            elseif section=="Connections"
                line in links && error("duplicate edge $line")
                push!(links,line)
            elseif section=="InitialParameterization"
                k,v=split(line,"=")
                a=parse.(Float64,split(strip(v,['{','(','}',')']),","))
                initial[k]=length(a)==1 ? only(a) : a
            elseif section=="Equations"
                m=match(r"^(\w+) = (\w+)\(([\w,]*)\)$",line)
                isnothing(m) && error("unrecognized expression $line")
                k,op,refs=m.captures
                haskey(OPS,op) || error("unknown factor $op")
                haskey(known,k) && error("two producers for $k")
                parents=isempty(refs) ? String[] : String.(split(refs,","))
                for p in parents
                    haskey(known,p) && haskey(declared,p) || error("unbound or future input $p")
                    push!(expected,"$p>$k")
                end
                known[k]=declared[k]
                push!(graph,Site(k,file,op,parents,declared[k]...))
            end
        end
        links==expected || error("connection mismatch in $file")
        Set(keys(declared))==union(ports,Set(s.name for s in graph if s.section==file)) || error("unbound node")
    end
    lag=spec["lag"]
    Set(keys(lag))==Set(s.name for s in graph if s.op=="Lag") || error("unbound temporal input")
    for (k,v) in lag
        known[k]==known[v] || error("lag mismatch $k")
    end
    for s in graph
        if s.op=="Lag" && s.name!="automatic"
            x=initial[s.name]
            (s.width==0 || length(x)==s.width) && all(isfinite,x) || error("invalid initial value for $(s.name)")
        end
    end
    # Prevent a future edit from exposing the realized delivery to a private
    # posterior or sending evaluator outputs back into action selection.
    protected=Set(["primary.gnn.md","second.gnn.md"])
    private=Dict(s.name=>s.section for s in graph)
    for s in graph
        if s.op=="Bayes"
            role=s.name=="masked_belief" ? "batter" : split(s.name,"_")[1]
            channel=s.name=="masked_belief" ? "masked_sensor" : "observers_"*rstrip(isnumeric,role)
            expected=[role*"_"*k for k in ("prior","cue_type","cue_mph","cue_x","cue_z")]
            s.parents==[expected;channel] || error("invalid observer boundary for $(s.name)")
        end
        if !(s.section in protected)
            any(p->private[p] in protected,s.parents) && error("evaluator feedback")
        end
    end
    any(k->private[k] in protected, values(lag)) && error("lagged evaluator feedback")
    graph,lag,initial
end

const MODES=["joint","independent","spatial","conditional","pooled"]
function readcounts(file)
    raw=JSON.parsefile(file)
    sort(collect(keys(raw["means"])))==TYPES || error("this GNN profile requires the nine declared pitch types")

    counts=zeros(1125)
    for (k,v,x,z,n) in raw["counts"]
        0<=v<5 && 0<=x<5 && 0<=z<5 && n>=0 || error("bad counts")
        counts[(findfirst(==(k),TYPES)-1)*125+v*25+x*5+z+1]+=n
    end
    @assert sum(counts)==raw["rows"] && sum(counts)>0
    counts
end
function population(counts,mass,pool,index)
    @assert mass>0 && pool>0
    mode=MODES[Int(index)]
    p=normed(counts.+mass)

    mode=="joint" && return p.*sum(counts.+mass)
    # Axis order, fastest first: height, lateral, velocity, type.
    a=reshape(p,5,5,5,9)
    k=sum(a,dims=(1,2,3))
    spatial=sum(a,dims=(1,2)).*sum(a,dims=3)./k
    conditional=sum(a,dims=(1,2)).*sum(a,dims=(1,3)).*sum(a,dims=(2,3))./k.^2
    independent=k.*sum(a,dims=(1,2,4)).*sum(a,dims=(1,3,4)).*sum(a,dims=(2,3,4))
    w=sum(reshape(counts,5,5,5,9),dims=(1,2,3))

    pooled=(w.*a.+pool.*spatial)./(w.+pool)
    vec(Dict("independent"=>independent,"spatial"=>spatial,"conditional"=>conditional,"pooled"=>pooled)[mode]).*sum(counts.+mass)
end
