const root=realpath(joinpath(@__DIR__,".."))
const source_dir=joinpath(root,"src")
const package_entry=joinpath(source_dir,"GNNBaseball.jl")
let project=Base.active_project()
    !isnothing(project) && realpath(dirname(project))==root &&
        realpath(project)==joinpath(root,"Project.toml") ||
        error("activate the GNNBaseball project at $root")
    # Resolve project packages from the manifest we hash. Test is a stdlib extra.
    push!(empty!(LOAD_PATH),root,"@stdlib")
    entry=Base.find_package("GNNBaseball")
    !isnothing(entry) && realpath(entry)==package_entry ||
        error("GNNBaseball does not resolve to $package_entry")
    haskey(Base.loaded_modules,Base.identify_package("GNNBaseball")) &&
        error("start a fresh Julia process to bind GNNBaseball to its sources")
end

using SHA, TOML

file_sha256(path)=bytes2hex(open(sha256,path))

function require_primary_manifest(dir,project)
    version="$(VERSION.major).$(VERSION.minor)"
    for name in ("Manifest-v$version.toml","JuliaManifest-v$version.toml","JuliaManifest.toml")
        isfile(joinpath(dir,name)) && error("remove $name to use the pinned Manifest.toml")
    end
    manifest=get(TOML.parse(project),"manifest","Manifest.toml")
    manifest isa String && abspath(dir,manifest)==joinpath(dir,"Manifest.toml") ||
        error("the project must use the pinned Manifest.toml")
end

function program_hashes()
    project=read(joinpath(root,"Project.toml"),String)
    require_primary_manifest(root,project)
    hashes=Dict(basename(path)=>file_sha256(path)
                for path in readdir(source_dir;join=true) if endswith(path,".jl"))
    hashes["Project.toml"]=bytes2hex(sha256(project))
    hashes["Manifest.toml"]=file_sha256(joinpath(root,"Manifest.toml"))
    hashes
end

const loaded_program=program_hashes()
using GNNBaseball, JSON, Test
const B=GNNBaseball
realpath(pathof(B))==package_entry && realpath(B.ROOT)==root ||
    error("loaded GNNBaseball is not from $root")

function current_program()
    hashes=program_hashes()
    hashes==loaded_program || error("GNNBaseball sources changed since loading")
    hashes
end
current_program()

# Match simulate's existing manifest schema so the checked-in evidence stays valid.
function run_files(data)
    files=current_program()
    dir=joinpath(root,"models")
    for name in readdir(dir)
        if endswith(name,".gnn.md") || name=="composition.toml"
            files[name]=file_sha256(joinpath(dir,name))
        end
    end
    files["study.toml"]=file_sha256(joinpath(root,"settings","study.toml"))
    name=basename(data)
    haskey(files,name) && error("data filename $name collides with a simulation source")
    files[name]=file_sha256(data)
    files
end

function run_identity(data)
    files=run_files(data)
    (;files,digest=bytes2hex(sha256(join(sort!(collect(values(files)))))))
end

function require_run_sources(identity,data)
    run_files(data)==identity.files || error("simulation sources changed")
end

function checked_manifest(out,identity,data)
    require_run_sources(identity,data)
    manifest=JSON.parsefile(joinpath(out,"manifest.json"))
    manifest["files"]==identity.files && manifest["model_sha256"]==identity.digest ||
        error("simulation manifest does not match the pinned sources")
    manifest
end

const usage="domain.jl quick [OUTPUT [CONFIG [DATA [OBSERVATIONS]]]] | full [OUTPUT [CONFIG [DATA [OBSERVATIONS]]]] | simulate OUTPUT [CONFIG [DATA [OBSERVATIONS]]] | study primary|second OUTPUT | audit OUTPUT [DRAWS] | validate | check"
function fail(message)
    println(stderr,message)
    println(stderr,"usage: ",usage)
    exit(2)
end
function main(args)
    isempty(args) && fail("missing command")
    command=first(args)
    params=args[2:end]
    n=length(params)
    if command=="check"
        n==0 || fail("check takes no arguments")
        # The floor lives here as well as in runtests.jl so that an emptied or
        # truncated test file cannot turn this gate green.
        suite=@testset "domain check" begin
            include(joinpath(root,"test","runtests.jl"))
        end
        B.require_suite(suite)
        @testset "run source identity" begin
            mktempdir() do tmp
                version="$(VERSION.major).$(VERSION.minor)"
                write(joinpath(tmp,"Manifest-v$version.toml"),"")
                @test_throws ErrorException require_primary_manifest(tmp,"")

                data=joinpath(tmp,"sample.json")
                sample(n)=JSON.json((;means=Dict(k=>0 for k in B.TYPES),
                                       counts=[[first(B.TYPES),0,0,0,n]],rows=n))
                original=sample(2)
                write(data,original)
                captured=B.read_source(data)
                write(data,sample(3))
                @test B.readcounts(captured)[1]==2
                @test B.source_sha256(captured)==bytes2hex(sha256(original)) != file_sha256(data)
            end
        end
    elseif command=="validate"
        n==0 || fail("validate takes no arguments")
        nodes,lag,_=B.compile_graph(joinpath(root,"models"))
        println(length(nodes)," nodes, ",length(lag)," lags")
    elseif command=="audit"
        1<=n<=2 || fail("audit expects OUTPUT [DRAWS]")
        B.Audit.verify(params[1];export_to=get(params,2,nothing))
    elseif command=="study"
        n==2 || fail("study expects primary|second OUTPUT")
        name,path=params
        name in ("primary","second") || fail("choose primary or second")
        println(JSON.json(evaluate_studies(path).results[name];pretty=true))
    elseif command in ("quick","full","simulate")
        n<=4 || fail("$command accepts at most OUTPUT [CONFIG [DATA [OBSERVATIONS]]]")
        if command=="simulate"
            n>=1 || fail("simulate requires an output path")
            isempty(params[1]) && fail("simulate requires an output path")
        end
        path=command=="simulate" ? get(params,1,"") : get(params,1,joinpath(root,"runs",command))
        cfg=get(params,2,"")
        data=get(params,3,joinpath(root,"data","empirical.json"))
        identity=run_identity(data)
        simulate(path;config=cfg,data,observations=get(params,4,""),
                 limit=command=="quick" ? 10 : nothing)
        try
            checked_manifest(path,identity,data)
        catch
            # simulate only accepts a fresh output; do not leave an invalid manifest.
            rm(joinpath(path,"manifest.json");force=true)
            rethrow()
        end
        B.Audit.verify(path;export_to=joinpath(path,"draws.jsonl"))
        println(JSON.json(evaluate_studies(path);pretty=true))
    else
        fail("unknown command: $command")
    end
end
abspath(PROGRAM_FILE)==(@__FILE__) && main(ARGS)
