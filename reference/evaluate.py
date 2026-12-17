"""Deterministic interleaved holdout, joint pitch model vs independent marginals."""

import json
import math
import random
import sys
from collections import Counter
from statistics import mean, stdev

from pitches import Filter, fit

data = fit(sys.argv[1])
rng = random.Random(27)
train = Counter()
test = []
for *state, n in data["counts"]:
    for _ in range(n):
        if rng.random() < 0.2:
            test.append(tuple(state))
        else:
            train[tuple(state)] += 1
if not test or not train:
    raise ValueError("empty split")
model = Filter(dict(means=data["means"], counts=[[*s, n] for s, n in train.items()]))
q = model.predict("new", 0, 0)
margins = model.summarize(q)
joint = [-math.log(q[model.index[s]]) for s in test]
ind = [
    -sum(math.log(margins[k][i]) for k, i in zip(("type", "mph", "x", "z"), s))
    for s in test
]
diff = [i - j for i, j in zip(ind, joint)]
print(
    json.dumps(
        dict(
            train=sum(train.values()),
            test=len(test),
            seed=27,
            joint_nll=mean(joint),
            independent_nll=mean(ind),
            mean_gain_nats=mean(diff),
            paired_se=stdev(diff) / math.sqrt(len(diff)),
        ),
        indent=2,
    )
)
