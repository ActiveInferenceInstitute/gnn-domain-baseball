"""Finite joint pitch filter. Feet, mph, rpm. Python 3.10+."""
import csv
import json
import math
from collections import Counter, defaultdict
from bisect import bisect_right
from itertools import product
from statistics import mean

EDGES = ((80, 86, 92, 96), (-.83, -.28, .28, .83), (1.5, 2.17, 2.83, 3.5))
CENTERS = ((77, 83, 89, 94, 98), (-1.3, -.55, 0, .55, 1.3), (1, 1.83, 2.5, 3.17, 4))
# type recognition probability, speed and spatial measurement SD
SENSE = dict(pitcher=(.98, 1.6, .45), catcher=(.93, 2.0, .28),
             batter=(.60, 4., .60), umpire=(.7, 3., .22),
             runner=(.37, 6., .9), fielder=(.32, 7., 1.1))


def cell(speed, x, z):
    return tuple(bisect_right(e, v) for e, v in zip(EDGES, (speed, x, z)))


def fit(path):
    groups = defaultdict(list)
    counts = Counter()
    rejected = 0
    with open(path, encoding='utf-8-sig', newline='') as f:
        reader = csv.DictReader(f)
        speed = 'release_speed' if 'release_speed' in reader.fieldnames else 'v0'
        if not {'pitch_type', speed, 'plate_x', 'plate_z'} <= set(reader.fieldnames):
            raise ValueError('missing pitch columns')
        for r in reader:
            try:
                k = r['pitch_type'].strip()
                v, x, z = (float(r[a]) for a in (speed, 'plate_x', 'plate_z'))
                if not k or not (40 < v < 115 and abs(x) < 8 and -6 < z < 12):
                    raise ValueError
            except (TypeError, ValueError, AttributeError):
                rejected += 1
                continue
            groups[k].append((v, x, z))
            counts[(k, *cell(v, x, z))] += 1
    if len(groups) < 2:
        raise ValueError('need at least two pitch types')
    return dict(rejected=rejected, rows=sum(counts.values()),
                means={k: list(map(mean, zip(*rows))) for k, rows in groups.items()},
                counts=[[*key, n] for key, n in sorted(counts.items())])


def normalize(w):
    total = math.fsum(w)
    return [x / total for x in w]


class Filter:
    def __init__(self, data):
        self.kinds = sorted(data['means'])
        counts = {tuple(row[:-1]): row[-1] for row in data['counts']}
        self.states = list(product(self.kinds, range(5), range(5), range(5)))
        self.base = [counts.get(s, 0) + .02 for s in self.states]
        self.coords = [tuple(c[i] for c, i in zip(CENTERS, s[1:])) for s in self.states]
        self.index = {s:i for i, s in enumerate(self.states)}
        self.memory = defaultdict(Counter)

    def predict(self, pitcher, balls, strikes):
        past = self.memory[pitcher, balls, strikes]
        return normalize([w * (1 + .3 * balls * (k in ('FF','SI')) +
                               .28 * strikes * (k in ('SL','CU','CH'))) +
                          25 * past[i] for i, (w, (k, *_)) in
                          enumerate(zip(self.base, self.states))])

    def summarize(self, q):
        margins = [Counter() for _ in range(4)]
        zone = 0
        for p, state in zip(q, self.states):
            for m, item in zip(margins, state):
                m[item] += p
            if 0 < state[2] < 4 and 0 < state[3] < 4:
                zone += p
        return dict(zip(('type','mph','x','z'), margins), zone=zone,
                    entropy_nats=-sum(p*math.log(p) for p in q if p))

    def observe(self, rng, role, prior, truth, full=False):
        hit, dv, dx = SENSE[role]
        k = self.states[truth][0]
        cue = k if rng.random() < hit else rng.choice([j for j in self.kinds if j != k])
        sig = (dv, dx, dx)
        reading = [rng.gauss(x, sd) for x, sd in zip(self.coords[truth], sig)]
        logs = []
        for (kind, *_), xyz in zip(self.states, self.coords):
            prob = hit if kind == cue else (1-hit)/(len(self.kinds)-1)
            logs.append(math.log(prob) - sum(.5*((a-b)/sd)**2 + math.log(sd*math.sqrt(2*math.pi))
                                              for a,b,sd in zip(reading, xyz, sig)))
        joint = [math.log(p)+ll for p,ll in zip(prior, logs)]
        peak = max(joint)
        w = [math.exp(a-peak) for a in joint]
        q = normalize(w)
        surprise = -peak - math.log(sum(w))
        free = sum(p*(math.log(p)-a) for p,a in zip(q,joint) if p)
        out = dict(cue=[cue,*reading], prior=self.summarize(prior),
                   posterior=self.summarize(q), free_energy=free, surprise=surprise)
        if full:
            out.update(prior_joint=prior, posterior_joint=q)
        return out


if __name__ == '__main__':
    import sys
    print(json.dumps(fit(sys.argv[1]), sort_keys=True, indent=1))
