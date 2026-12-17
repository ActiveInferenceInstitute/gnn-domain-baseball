mutable struct Trace
    nodes::IO
    vectors::IO
    events::IO
    digest::String
    offsets::Dict{String,Int}
    totals::Dict{String,Int}
    records::Int
    maxgap::Float64
end
Trace(out,id)=Trace(open(joinpath(out,"nodes.jsonl"),"w"),open(joinpath(out,"vectors.f64"),"w"),
    open(joinpath(out,"events.jsonl"),"w"),id,Dict(),Dict(),0,0.)
function jsonline(io,x)
    JSON.json(io,x)
    println(io)
end
function store!(trace,x)
    x isa AbstractVector && length(x)>16 || return x
    data=htol.(reinterpret(UInt64,Float64.(x)))
    key=bytes2hex(sha256(reinterpret(UInt8,data)))
    offset=get!(trace.offsets,key) do
        pos=position(trace.vectors)
        write(trace.vectors,data)
        pos
    end
    (;offset,length=length(x))
end
H(p)=-sum(x>0 ? x*log(x) : 0. for x in p)
function record!(logbook,s,t,x,q,args,ll,observed)
    status="deterministic"
    pred=x
    pe=S=F=kl=h=0.
    innovation=nothing
    energy=0.
    if absent(x)
        status="inactive"
        x=pred=pe=S=F=kl=h=energy=nothing
    elseif !isempty(ll)
        status="inferred"
        pred=args[1]
        # Ex ante residuals use private prior only, never the realized pitch.
        hit=args[6][1]
        predicted_labels=hit.*marginal(pred,1).+(1-hit)/8 .* (1 .- marginal(pred,1))
        innovation=(type=[Float64(i==args[2])-predicted_labels[i] for i=1:9],
             mph=args[3]-sum(marginal(pred,2).*V),
             x=args[4]-sum(marginal(pred,3).*X),
             z=args[5]-sum(marginal(pred,4).*Z))
        # L2 change in belief, distinct from a private sensory residual.
        pe=sqrt(sum(abs2,x.-pred))
        logjoint=log.(pred).+ll
        peak=maximum(logjoint)
        S=-peak-log(sum(exp.(logjoint.-peak)))
        h=H(x)
        energy=-sum(x.*logjoint)
        F=energy-h
        kl=-sum(x.*log.(pred))-h
        gap=abs(F-S)
        logbook.maxgap=max(logbook.maxgap,gap)
        gap<1e-8 || error("VFE identity failed at $t $(s.name): $gap")
    elseif !(q isa PointMass)
        status=observed ? "observed" : "sampled"
        if q isa Categorical
            pred=collect(probs(q))
            pe=sqrt(max(0.,1+sum(abs2,pred)-2pred[Int(x)]))
            h=H(pred)
        else
            pred=mean(q)
            pe=x-pred
            h=entropy(q)
        end
        S=-logpdf(q,x)
        F=energy=S
        kl=nothing
    end
    logbook.records+=1
    logbook.totals[status]=get(logbook.totals,status,0)+1
    jsonline(logbook.nodes,(;t,node=s.name,component=s.section,op=s.op,unit=s.unit,
        status,value=store!(logbook,x),prediction=store!(logbook,pred),prediction_error=pe,
        surprise=S,vfe=F,energy,entropy=h,kl,innovation,
        log_evidence=S===nothing ? nothing : -S,
        vfe_gap=status=="inferred" ? F-S : nothing))
end
