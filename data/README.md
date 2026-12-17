# Population counts

[The pinned fixture](https://github.com/jldbc/pybaseball/blob/e588989359059ba04a510cc12aefa972f0a715d6/tests/pybaseball/data/statcast_test_data.csv)
contains 4,220 usable pitches. Its SHA-256 is
`b0256f172908364db6922ef681bac6162bb527d1f20b3f19d40dba2ef3eadb6f`.
The game reads only empirical.json. Each row of counts has a type code,
zero-based speed, x and z bins, and a count. See [the bin convention](../models/KERNELS.md).
The 1,125-cell tensor is smoothed by adding 0.02 per cell. The means are
descriptive. No order, player identities, calls, private signals or decisions
can be recovered from these aggregates. Do not present the simulated results
as estimates for a specific athlete, park, season or league.

The historical CSV conversion utility reproduces the frozen input with
`python3 reference/pitches.py pitches.csv > fitted.json`. Compare the digest
before using it. This optional data preparation utility does not run the game.
