# Reading the pitch · reproduction protocol

The paper is a worked study of the included aggregate. Use Python 3.12 and
the versions in requirements.txt. Julia 1.11.9 with the included manifest
runs the optional message-passing backend. The default simulator uses the
Python standard library. Switching density estimators also requires NumPy
and SciPy. The replay needs a browser only.

## End to end

Run from this `reference/` directory. Write exploratory studies to a fresh --out path.
The study writes tables to results by default. The paper consumes that folder.

```sh
python -m unittest -v
python game.py --config study.toml > game.jsonl
python replay.py < game.jsonl > game.html
julia --project=julia -e 'using Pkg; Pkg.instantiate()'
python study.py --rxinfer --cues game.jsonl
python manuscript.py
```

For a fast, Python-only run use
`python study.py --config scenarios/quick.toml --out quick`.
To check archived Julia outputs without re-executing Julia use
`python study.py --verify-receipt results/rxinfer.csv --cues game.jsonl --out verified`.
This is a numerical comparison against saved output. A new Julia run is
required after changing the observations, prior or recovery seed.
The initial Julia load can take several minutes. Do not compare compilation
time to the NumPy filter timings.

## Model progression

1. **Independent** multiplies univariate posterior margins of type, speed,
   horizontal location and height. It preserves support and misses dependence.
2. **Conditional** gives every type its own three distributions. The resulting
   116 free parameters equal eight type weights plus nine sets of 12 conditional
   degrees of freedom. Independence has 20.
3. **Spatial** adds joint x and z given type (260 free parameters). Compare
   spatial and conditional scores within the same split to isolate this choice.
4. **Joint** estimates all 1,125 cells (1,124 free parameters). At low counts
   the prior matters. **Pooled** blends the joint and spatial estimates within
   each type using a configurable training count scale. This is shrinkage,
   without a fitted hyperprior.
5. **Dynamics** selects either a repeat or a redraw. sequence.csv records the
   true cell, noisy cue and decoded state. persistence.csv integrates out the
   states and evaluates the cue likelihood on a uniform grid over persistence.
   Only cues enter the fit. Accuracy and redraw distribution are treated as
   known. This controlled experiment uses the fitted pitch table. It is separate
   from tactical history in the game. A real sequence needs pitches ordered
   within pitcher and game, with sequence resets at boundaries.
6. **Game and observation** add private signals, actions and rule transitions.
   Change game.density to use any of the five fits. The call distribution
   adjusts for count and memory, then command noise perturbs the delivery.
   The simulated delivery distribution will therefore differ from the input fit.
   For paired comparisons keep the seed fixed but remember that changed
   actions can alter the number and order of random draws.

## Inputs and inference boundaries

The included aggregate is sufficient for row-level splits and type, location
and zone estimation. It cannot recover time order, swing decisions or pitcher
identity. For another file use `python study.py --data pitches.csv --out custom`.
For the game, first run `python pitches.py pitches.csv > custom.json` and pass
`--fit custom.json`. Input columns, coordinates and units are in README.md.
Use short unique type codes without commas. Study populations require at
least two types. Save the raw source hash independently for any new fit.

The cue file contains JSON lines with a pitch array [type, mph, x, z] and
beliefs keyed by observer, each containing a cue array in the same units.
No posterior estimates or intended parameters enter the channel fit.
perception.py pools indexed fielders and runners, estimates recognition
from successes and trials, and estimates Gaussian error SDs from residuals.
Position combines horizontal and vertical errors under isotropic noise.
Paired observations of real judgments are needed to interpret these as
human perceptual parameters. Tracking alone is insufficient.

The RxInfer count node consumes [successes, trials]. It returns the
normalized likelihood message to the rate. RxInfer multiplies it by a beta
prior to obtain the posterior. Constants independent of the rate cancel
in the posterior. Absolute log evidence is not implemented for this node.
The CSV bridge transfers counts and prior shapes only. Python computes the
analytic reference, interval quantiles and rank checks. Graph inference
does not cover the full game or the dense and structured filter benchmark.

## Outputs and checks

- run.json captures settings, accepted and rejected counts, source digest,
  software versions and backend verification. Use a fresh output folder per run.
- models.npz holds five normalized arrays, the type order and integer counts.
  The axes are type, speed, x, z with the rightmost varying fastest.
- scores.csv pairs all estimators by trial. Brier score uses the sum across
  cells, with no division by the number of classes. No test rows tune priors.
- rates.csv and channels.csv include central intervals. Rates share data.
  Interval coverage is marginal. Multiple comparisons are unadjusted.
- recovery.csv preserves simulated truth, counts, estimates, rank and coverage.
  calibration.csv aggregates bias, root mean square error, coverage and width.
- observations.csv and rxinfer.csv form the input and output of the Julia
  backend. Verification compares every mean and SD with tolerance 1e-9.
- timings.csv includes warm runs in alternating order and reports per-run
  wall time, transition storage, operations, accuracy, log evidence and
  maximum final posterior discrepancy. Matrix materialization counts toward
  elapsed time. Predicted operation counts exclude emission and normalization.
  These also cost O(K) per time step. Transition storage excludes temporaries.
  Clock rates, cache behavior and shared host load change measured ratios.
- paper contains the manuscript and six print plates as SVG and PNG.
  The narrative and figure annotations apply to the packaged experiment.
  Do not use its fixed claims for a different dataset or configuration.

## Sensitivity runs

```sh
python game.py --config scenarios/conditional.toml > conditional.jsonl
python game.py --config scenarios/low_visibility.toml > dim.jsonl
python study.py --cues dim.jsonl --out dim-results
python game.py --config scenarios/high_altitude.toml > mountain.jsonl
```

Each override is merged over study.toml. Section and field names are checked.
The rule engine, pitch bin edges, fixed zone, player positions, and supported
event vocabulary are code-level conventions. Changing them requires updating
the tests, aggregate and GNN projection. An input fit that differs from the
default does not automatically regenerate the two-state GNN document.

## Reported run

Julia 1.11.9 loaded RxInfer 6.2.0 in an isolated project. With the project
active, the successful run passed results/observations.csv and a destination
file as ARGS to include("julia/infer.jl"). A second execution of the same
run function generated byte-identical output. The final study invocation
used --verify-receipt on this output to check the 1,016 fits and time the
Python implementations separately. This is why run.json records a saved
receipt. An early trial with the built-in Binomial distribution failed
because that distribution did not define an RxInfer node. The included
PitchCount node uses a point-mass observation marginal.

## Reading list

- [Data and column provenance](https://github.com/jldbc/pybaseball/blob/e588989359059ba04a510cc12aefa972f0a715d6/tests/pybaseball/data/statcast_test_data.csv)
- [Gneiting and Raftery, proper scoring rules](https://doi.org/10.1198/016214506000001437)
- [Talts et al., simulation-based calibration](https://arxiv.org/abs/1804.06788)
- [Cook, Gelman and Rubin, posterior quantiles](https://doi.org/10.1198/106186006X136976)
- [Friston, free energy principle](https://doi.org/10.1038/nrn2787)
- [Bagaev et al., RxInfer](https://doi.org/10.21105/joss.05161)
- [Generalized Notation Notation](https://doi.org/10.5281/zenodo.7803313)
