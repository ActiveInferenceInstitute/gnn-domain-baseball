The execution path is play.jl → engine.jl → graph.jl, factors.jl, kernels.jl,
rules.jl and trace.jl. compose.jl is the optional GNN authoring utility.
audit.jl independently checks a saved trace. tests.jl and scenario_tests.jl
exercise composition, posterior calculations and rule paths. infer.jl retains
the earlier aggregate count experiment and is independent of the game.
