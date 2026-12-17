using RxInfer
using Statistics
# The sufficient statistic (successes, trials) sends exactly the product
# of the Bernoulli likelihood messages up to a constant independent of p.
struct PitchCount end
@define_factor_node(node=PitchCount, type=Stochastic, interfaces=[:out, :p])
function message(counts)
    y, n = counts
    0 <= y <= n || error("count outside support")
    return Beta(1.0+y, 1.0+n-y)
end
@define_message_update_rule(
    node=PitchCount, target=:p,
    args=(q[:out]::PointMass,),
    body=(args)->message(mean(args.q[:out])),
)

@model function pitch_rate(y, a, b)
    theta ~ Beta(a, b)
    y ~ PitchCount(theta)
end

function estimate(n, y, a, b)
    result = infer(model=pitch_rate(a=a, b=b), data=(y=[y,n],))
    q = result.posteriors[:theta]
    return mean(q), std(q)
end

function run(input, output)
    open(output, "w") do io
        println(io, "label,mean,sd,version")
        for line in Iterators.drop(eachline(input), 1)
            label, n, y, a, b = split(line, ',')
            m, s = estimate(parse(Int,n),parse(Int,y),parse(Float64,a),parse(Float64,b))
            println(io, join((label,m,s,pkgversion(RxInfer)), ','))
        end
    end
end

run(ARGS...)
