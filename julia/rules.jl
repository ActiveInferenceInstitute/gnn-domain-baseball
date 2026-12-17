const EVENTS=[:ball,:called,:miss,:foul,:walk,:strikeout,:hbp,:single,:double,:triple,
              :homer,:error,:out,:double_play,:sac_fly,:steal,:caught]
code(s)=findfirst(==(s),EVENTS)
const SLOTS=Dict("inning"=>1,"side"=>2,"outs"=>3,"balls"=>4,"strikes"=>5,
    "bases"=>6:8,"score"=>9:10,"order"=>11:12,"final"=>13,"event"=>14,"runs"=>15)
player(side,slot)=1+9side+mod(slot,9)

function resolve(a,s,w,h,c,t,f,hr,e,b,n,d,sac)
    a==1 && return s==1 ? :steal : :caught
    w==0 && return h==1 ? :hbp : c==1 ? :called : :ball
    t==0 && return :miss
    f==1 && return :foul
    hr==1 && return :homer
    e==1 && return :error
    b==1 && return (:single,:double,:triple)[Int(n)]
    d==1 && return :double_play
    sac==1 && return :sac_fly
    return :out
end

function rules(raw,inning,side,outs,balls,strikes,bases,score,order,auto,hitter)
    event=EVENTS[Int(raw)]
    bases,score,order=copy(bases),copy(score),copy(order)
    i=Int(side)+1
    runs=0
    finished=true
    if event==:ball
        if balls==3
            event=:walk
        else
            balls+=1
            finished=false
        end
    elseif event in (:called,:miss)
        if strikes==2
            event=:strikeout
        else
            strikes+=1
            finished=false
        end
    elseif event==:foul
        strikes=min(2,strikes+1)
        finished=false
    end
    if event in (:walk,:hbp)
        carry=hitter
        for j in 1:3
            bases[j],carry=carry,bases[j]
            carry==0 && break
        end
        runs=Int(carry!=0)
    elseif event in (:single,:double,:triple,:homer,:error)
        n=event==:error ? 1 : code(event)-code(:single)+1
        moved=[zeros(n-1);hitter;bases]
        runs=count(!iszero,moved[4:end])
        bases=moved[1:3]
    elseif event in (:out,:strikeout,:sac_fly,:double_play)
        if event==:double_play
            @assert outs<2 && bases[1]>0
            bases[1]=0
            outs+=1
        elseif event==:sac_fly
            @assert outs<2 && bases[3]>0
            bases[3]=0
            runs=1
        end
        outs+=1
    elseif event in (:steal,:caught)
        @assert bases[1]!=0 && bases[2]==0
        finished=false
        event==:steal ? (bases[2]=bases[1]) : (outs+=1)
        bases[1]=0
    end
    if finished
        order[i]=mod(order[i]+1,9)
        balls=strikes=0
    end
    if i==2 && inning>=9 && event!=:homer
        runs=min(runs,max(0,score[1]+1-score[2]))
    end
    score[i]+=runs
    away,home=score
    final=inning>=9 && ((i==2 && home>away) || (outs==3 && (home>away || (i==2 && away>home))))
    if !final && outs==3
        inning+=side
        side=1-side
        outs=balls=strikes=0
        bases=zeros(3)
        if auto==1 && inning>9
            bases[2]=player(side,order[Int(side)+1]-1)
        end
    end
    return [inning;side;outs;balls;strikes;bases;score;order;final;code(event);runs]
end
