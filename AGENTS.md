# GNN Baseball development

Run `julia --project=. -e 'using Pkg; Pkg.instantiate()'` then `sh run.sh check`.
Use `sh run.sh quick runs/quick` for a short end-to-end example.
Run `julia --project=. scripts/compose.jl` after changing the model template,
then review the generated models and execute the strict upstream validator.
Keep evaluation variables downstream of decisions. Keep raw observations,
credentials and transient run folders out of commits. Evidence must identify
the exact program and sample used. Historical material lives under reference/.
