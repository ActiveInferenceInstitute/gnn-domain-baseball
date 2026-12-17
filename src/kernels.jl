const TYPES=["CH","CU","FC","FF","FS","FT","KC","SI","SL"]
const V=[77.,83.,89.,94.,98.]
const X=[-1.3,-.55,0.,.55,1.3]
const Z=[1.,1.83,2.5,3.17,4.]
const CELLS=[(k,v,x,z) for k=1:9 for v=1:5 for x=1:5 for z=1:5]
const XYZ=[(V[v],X[x],Z[z]) for (_,v,x,z) in CELLS]
const INSIDE=[1<x<5 && 1<z<5 for (_,_,x,z) in CELLS]
point(x)=PointMass(Float64.(x))
off()=point(NaN)
absent(x)=x isa Number && isnan(x)
normed(p)=p./sum(p)
coin(p)=Bernoulli(clamp(p,0.,1.))
function forecast(p,h,arm,b,s,fast,breaking,weight)
    q=[w*(1+fast*b*(TYPES[k] in ("FF","SI"))+breaking*s*(TYPES[k] in ("SL","CU","CH")))
        for (w,(k,_,_,_)) in zip(p,CELLS)]
    for j=2:4:length(h)
        if h[j]==arm && h[j+1]==b && h[j+2]==s
            q[Int(h[j+3])]+=weight
        end
    end
    normed(q)
end
function command(i,p,f,sd0,sdf,dv)
    k=CELLS[Int(i)][1]
    v,x,z=XYZ[Int(i)]
    sd=sd0+sdf*f
    normed([.001*p[j]+(k==CELLS[j][1])*exp(-.5*(((a-v+f)/dv)^2+((b-x)/sd)^2+((c-z)/sd)^2))
            for (j,(a,b,c)) in enumerate(XYZ)])
end
function likelihood(k,v,x,z,sense)
    hit,dv,dx=sense
    constant=log(dv)+2log(dx)+1.5log(2pi)
    [log(CELLS[j][1]==k ? hit : (1-hit)/8)-constant-
        .5*(((a-v)/dv)^2+((b-x)/dx)^2+((c-z)/dx)^2) for (j,(a,b,c)) in enumerate(XYZ)]
end
function marginal(q,d)
    out=zeros(d==1 ? 9 : 5)
    for (i,s) in enumerate(CELLS)
        out[s[d]]+=q[i]
    end
    out
end
function identitycode(i,t,arm,hitter,defense,bases)
    t==0 && return off()
    i==1 && return point(arm)
    i==2 && return point(30+defense)
    i==3 && return point(hitter)
    i==4 && return point(40)
    i<=11 && return point(50+10defense+i-2)
    bases[i-11]==0 ? off() : point(bases[i-11])
end

const OPS=Dict{String,Function}(
    "MaskLabel"=>s->point([1/9,s[2],s[3]]),
    "LogLoss"=>(i,q)->point(-log(q[Int(i)])),
    "ZoneBrier"=>(i,q)->point((sum(q[INSIDE])-INSIDE[Int(i)])^2),
    "Fit"=>(args...)->point(population(args...)),
    "Input"=>point,"Parameter"=>point,"Lag"=>point,"Copy"=>point,
    "Opposite"=>s->point(1-s),"Hitter"=>(s,o)->point(player(s,o[Int(s)+1])),
    "Attempt"=>(b,p)->b[1]!=0 && b[2]==0 ? coin(p) : point(0),
    "Steal"=>(a,p)->a==1 ? coin(p) : off(),
    "Complement"=>a->point(1-a),
    "Relieve"=>(t,d,b,w,x,y,n,m)->point(t==1 && x+y==0 && w[Int(d)+1]>=(b[Int(d)+1]==0 ? n : m)),
    "Advance"=>(b,d,c)->point(b.+c.*([0,1].==d)),
    "Load"=>(w,d,c,t)->point([d==i-1 ? (1-c)*v+t : v for (i,v) in enumerate(w)]),
    "Pitcher"=>(d,b)->point(100+2b[Int(d)+1]+d),
    "Fatigue"=>(w,d,t)->t==1 ? point((w[Int(d)+1]-1)/100) : off(),
    "Forecast"=>(t,args...)->t==1 ? point(forecast(args...)) : off(),
    "Draw"=>p->Categorical(p),
    "Coin"=>(t,p)->t==1 ? coin(p) : off(),
    "Intent"=>(c,a,p)->a==1 ? point(c) : Categorical(p),
    "Command"=>(args...)->point(command(args...)),
    "Kind"=>i->point(CELLS[Int(i)][1]),"Speed"=>i->point(XYZ[Int(i)][1]),
    "Lateral"=>i->point(XYZ[Int(i)][2]),"Height"=>i->point(XYZ[Int(i)][3]),
    "Learn"=>(h,a,b,s,y)->point(absent(y) ? h : [h;a;b;s;y]),
    "Prior"=>(id,p,rest...)->point(isempty(rest) ? p : rest[2]*p+(1-rest[2])*rest[1]),
    "Label"=>(id,k,s)->Categorical([j==k ? s[1] : (1-s[1])/8 for j=1:9]),
    "Velocity"=>(id,v,s)->NormalMeanVariance(v,s[2]^2),
    "Spatial"=>(id,x,s)->NormalMeanVariance(x,s[3]^2),
    "Bayes"=>(p,args...)->Categorical(p),
    "MarginalZone"=>q->point(sum(q[INSIDE])),
    "Expectation"=>p->point(sum(V.*p)),
    "Swing"=>(z,s,b,c,u,v,w)->point(inv(1+exp(-c-u*z-v*s-w*b))),
    "HitByPitch"=>(s,x,h,p)->s==1 ? off() : abs(x)>h ? coin(p) : point(0),
    "Call"=>(s,h,u,c,f,k)->s==0 && h==0 ? point(u+f*(c-.5)>k) : off(),
    "Touch"=>(s,v,e,b,k,x,p,t,r,l)->s==1 ? coin(p-t*abs(v-e)-r*(1-b[Int(k)])-l*abs(x)) : off(),
    "Exit"=>(f,v,e,m,d)->f==1 ? NormalMeanVariance(m-abs(v-e),d^2) : off(),
    "Angle"=>(f,m,d)->f==1 ? NormalMeanVariance(m,d^2) : off(),
    "Spray"=>f->f==1 ? Uniform(-45.,45.) : off(),
    "Carry"=>(v,a,w,t,h,c,l,o,u,r,e)->point(max(0,c*v-l*(a-o)^2+u*w+r*(t-72)+e*h)),
    "Field"=>(a,s)->point(a>12 ? min(9,7+floor((s+45)/30)) : min(6,3+floor((s+45)/22.5))),
    "Ready"=>(f,k,q...)->point(q[Int(f)-2][Int(k)]),
    "HomeRun"=>(d,a,h)->point(d>=h && a>10),
    "Misplay"=>(h,p)->h==0 ? coin(p) : off(),
    "Hit"=>(m,v,r,b,e,d)->m==0 ? coin(b+e*(v-90)-d*r) : off(),
    "Bases"=>(h,w)->h==1 ? Categorical(normed(w)) : off(),
    "DoublePlay"=>(h,o,b,a,p)->h==1 ? off() : o<2 && b[1]>0 && a<6 ? coin(p) : point(0),
    "Sacrifice"=>(d,o,b,l,a,k)->d==1 ? off() : point(o<2 && b[3]>0 && l>k && a>15),
    "Resolve"=>(args...)->point(code(resolve(args...))),
    "Rules"=>(args...)->point(rules(args...)))
for i=1:14
    OPS["Identity$i"]=(args...)->identitycode(i,args...)
end
for (i,k) in enumerate(["Type","Speed","X","Z"])
    OPS["Marginal"*k]=p->point(marginal(p,i))
end
for (name,slot) in SLOTS
    OPS["Read_"*name]=p->point(p[slot])
end
const NAMES=sort(collect(keys(OPS)))
# Numeric transport for RxInfer data variables. No mutable global game context.
function pack(op,args)
    data=Float64[findfirst(==(op),NAMES)]
    for arg in args
        if arg isa Number
            push!(data,0,arg)
        else
            push!(data,length(arg))
            append!(data,arg)
        end
    end
    data
end
function law(data)
    op=NAMES[Int(data[1])]
    args=Any[]
    i=2
    while i<=length(data)
        n=Int(data[i])
        push!(args,n==0 ? data[i+1] : data[i+1:i+n])
        i+=max(1,n)+1
    end
    if !(op in ("Learn","Resolve")) && any(absent,args)
        return off()
    end
    OPS[op](args...)
end
