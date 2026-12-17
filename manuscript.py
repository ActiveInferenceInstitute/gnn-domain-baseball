"""Compose the default scientific edition from saved tables and model arrays."""

import csv
import hashlib
import json
import textwrap
from pathlib import Path

import matplotlib as mpl
import numpy as np

from settings import load

mpl.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.backends.backend_pdf import PdfPages
from matplotlib.colors import LinearSegmentedColormap
from matplotlib.patches import Circle, Rectangle

R = Path("results")
P = Path("paper")
P.mkdir(exist_ok=True)


def read(name):
    with (R / (name + ".csv")).open() as f:
        return list(csv.DictReader(f))


run = json.loads((R / "run.json").read_text())
cfg = run["config"]
rx = run["rxinfer"]
if (
    hashlib.sha256(Path("study.toml").read_bytes()).hexdigest()
    != "14c7ed23f016be417bd7e2154dca99d2f661daab59401ce4337938f5baa0c8a3"
    or cfg != load()
    or run["sha256"]
    != "85b60e6db5b026644b5d1bebbea093d832e0f45752fafdc558743e7c25d1b2bc"
    or run.get("cues_sha256")
    != "95718f0678f9e69079827211e3a8d811000c2e5499856c91622670dd120a978a"
    or not rx
    or rx["rows"] != 1016
):
    raise ValueError(
        "The fixed narrative requires the original aggregate, cue log and verified Julia results"
    )

rates = read("rates")
scores = read("scores")
cal = read("calibration")
rec = read("recovery")
timings = read("timings")
channels = read("channels")
data = np.load(R / "models.npz")
counts = data["counts"]
kinds = data["kinds"]
ink = "#102e38"
paper = "#f8f5ed"
teal = "#04675e"
orange = "#b74421"
muted = "#46616a"
grid = "#d1dad5"
gold = "#ffc276"
mpl.rcParams.update(
    {
        "font.family": "DejaVu Sans",
        "font.size": 10,
        "text.color": ink,
        "axes.labelcolor": ink,
        "xtick.color": muted,
        "ytick.color": muted,
        "axes.edgecolor": grid,
        "axes.facecolor": paper,
        "pdf.fonttype": 42,
        "svg.fonttype": "none",
        "axes.spines.top": False,
        "axes.spines.right": False,
    }
)
pdf = PdfPages(
    P / "pitch-lab.pdf", metadata={"Title": "Reading the pitch", "Author": "Pitch Lab"}
)


def label(x, y, t, size=10, color=ink, bold=False, serif=False, **kwargs):
    return fig.text(
        x,
        y,
        t,
        fontsize=size,
        color=color,
        weight="bold" if bold else "normal",
        family="DejaVu Serif" if serif else "DejaVu Sans",
        va="top",
        **kwargs,
    )


def rule(y):
    fig.add_artist(
        plt.Line2D([0.08, 0.92], [y, y], transform=fig.transFigure, color=grid, lw=0.9)
    )


def start(num, tag, title, sub):
    global fig
    fig = plt.figure(figsize=(8.5, 11), facecolor=paper)
    label(0.08, 0.955, "PITCH LAB     /     " + tag.upper(), 9, teal, True)
    label(0.92, 0.955, f"{num:02}   /   10", 9, muted, True, ha="right")
    rule(0.927)
    label(0.08, 0.897, title, 24, ink, True, True)
    label(0.08, 0.837, textwrap.fill(sub, 76), 12, muted, linespacing=1.42)


def close(num, caption="", source=""):
    if caption:
        rule(0.204)
        label(0.08, 0.181, f"FIGURE  {num - 1:02}", 9, orange, True)
        label(0.08, 0.155, textwrap.fill(caption, 88), 10.4, ink, linespacing=1.4)
        label(0.08, 0.054, source, 8.2, muted)
    pdf.savefig(fig)
    if num <= 6:
        fig.savefig(P / f"plate-{num:02}.svg")
        fig.savefig(P / f"plate-{num:02}.png", dpi=170)
    plt.close(fig)


def ax(rect):
    a = fig.add_axes(rect)
    a.set_axisbelow(True)
    return a


# Cover. Original geometric drawing of a ball and stitched seams.
fig = plt.figure(figsize=(8.5, 11), facecolor=ink)
label(
    0.085,
    0.94,
    "PITCH LAB     /     RESEARCH REPORT                                      01",
    10,
    gold,
    True,
)
label(0.08, 0.855, "Reading\nthe pitch", 56, paper, True, True, linespacing=1.03)
label(
    0.09,
    0.645,
    "What a pitch tells us about the ball,\nthe observer and the model",
    17,
    paper,
    linespacing=1.35,
)
a = fig.add_axes([0, 0, 1, 0.56])
a.set(xlim=(0, 850), ylim=(0, 616), aspect="equal")
a.axis("off")
for j in range(28):
    t = np.linspace(0, 1, 180)
    a.plot(
        -20 + 880 * t,
        35 + j * 7 + 410 * t - (70 + 12 * j) * t * t,
        color="#28606a",
        lw=0.85,
    )
a.add_patch(Circle((554, 267), 237, color="#08232c", zorder=2))
a.add_patch(Circle((540, 286), 237, color=paper, zorder=3))
for sign in [-1, 1]:
    t = np.linspace(-1, 1, 301)
    x = sign * (86 + 83 * t * t)
    y = 174 * t

    def rot(x, y):
        return 540 + 0.866 * x - 0.5 * y, 286 + 0.5 * x + 0.866 * y

    valid = x * x + y * y < 234**2
    a.plot(*rot(x[valid], y[valid]), color="#b94326", lw=2, zorder=4)
    for i in range(10, 291, 10):
        for side in [-1, 1]:
            dx, dy = side * 13 + sign * t[i] * 7, sign * 7 - side * sign * 13 * t[i]
            a.plot(
                *rot(x[i] + np.array([0, dx]), y[i] + np.array([0, dy])),
                color="#b94326",
                lw=1.8,
                zorder=4,
            )
label(0.083, 0.098, "BAYESIAN INFERENCE\nIN BASEBALL", 11, gold, True, linespacing=1.5)
close(1)

start(
    2,
    "Empirical distribution",
    "Where pitches cross the plate",
    "Four-seam fastballs make up almost a third of this sample. Their vertical distribution differs sharply from that of changeups.",
)
names = {
    "CH": "Changeup",
    "CU": "Curve",
    "FC": "Cutter",
    "FF": "Four-seam",
    "FS": "Splitter",
    "FT": "Two-seam",
    "KC": "Knuckle curve",
    "SI": "Sinker",
    "SL": "Slider",
}
maps = counts.sum(1) / counts.sum((1, 2, 3))[:, None, None]
cm = LinearSegmentedColormap.from_list("sea", [paper, "#a2d4bf", teal, ink])
vm = np.ceil(maps.max() * 100) / 100
for j, i in enumerate(np.argsort(-counts.sum((1, 2, 3)))):
    x = 0.105 + 0.282 * (j % 3)
    y = 0.31 + 0.158 * (2 - j // 3)
    a = ax([x, y, 0.213, 0.124])
    im = a.imshow(maps[i].T, origin="lower", cmap=cm, vmin=0, vmax=vm, aspect="auto")
    a.add_patch(Rectangle((0.5, 0.5), 3, 3, fill=False, color=orange, lw=1.2))
    a.set(xticks=[], yticks=[])
    a.set_title(f"{names[kinds[i]]}   ·   {counts[i].sum()}", fontsize=10, loc="left")
cb = fig.colorbar(
    im,
    cax=ax([0.23, 0.265, 0.54, 0.012]),
    orientation="horizontal",
    format=mpl.ticker.PercentFormatter(1, 0),
)
cb.ax.tick_params(labelsize=8)
close(
    2,
    "Each panel shows the fraction of one pitch type in each of 25 location bins. Height increases up the page. Horizontal position runs from left to right in the catcher’s view. The outline marks a fixed nine-cell zone. Outer bins include all values beyond the cutoffs, so tile area does not measure physical area.",
    "Source   /   pybaseball test fixture [1], 4,220 records. Shared color scale. Counts appear above each panel.",
)


def vals(rows, k):
    return np.array([float(r[k]) for r in rows])


start(
    3,
    "Prediction",
    "When more detail costs accuracy",
    "The lowest average loss came from modeling speed and each coordinate separately within pitch type. Adding a spatial table changed little.",
)
order = ["conditional", "spatial", "pooled", "joint", "independent"]
names = ["By type", "Spatial", "Pooled", "Full joint", "Independent"]
groups = [vals([r for r in scores if r["model"] == m], "nll") for m in order]
a = ax([0.25, 0.43, 0.61, 0.31])
for j, g in enumerate(groups):
    a.scatter(
        g,
        np.full(len(g), 4 - j) + np.linspace(-0.12, 0.12, len(g)),
        color=teal,
        s=17,
        alpha=0.55,
    )
    a.scatter(g.mean(), 4 - j, marker="D", color=orange, s=38, zorder=4)
    a.text(6.76, 4 - j, f"{g.mean():.3f}", ha="right", va="center", weight="bold")
a.set(
    yticks=range(5),
    yticklabels=names[::-1],
    xlim=(5.81, 6.79),
    ylim=(-0.5, 4.5),
    xlabel="Negative log probability per test pitch  ·  nats",
)
a.grid(axis="x", color=grid)
label(0.12, 0.354, "HOW MUCH DOES PITCH TYPE HELP?", 10, teal, True)
gain = groups[-1] - groups[0]
label(0.12, 0.318, f"{gain.mean():.3f} nats", 20, orange, True, True)
label(
    0.46,
    0.322,
    "Average improvement over independence\non the same held-out observations.",
    10.5,
    linespacing=1.45,
)
close(
    3,
    "Each green point is a test split of 844 pitches. Diamonds and printed values show means over 12 splits. Lower loss means more probability assigned to observed cells. The same pitches can appear in several splits. Their spread describes split sensitivity and cannot supply independent confidence intervals.",
    "Source   /   scores.csv. Sampling without replacement within a split. Model formulas appear on page 7.",
)

start(
    4,
    "Synthetic observers",
    "What each observer can see",
    "A synthetic batter recognized 200 of 321 pitch types. With the same deliveries, the simulated catcher recognized 302. The experiment sets that difference in advance.",
)
channels.sort(key=lambda r: -float(r["mean"]))
roles = [r["label"] for r in channels]
for j, (column, title, xlim) in enumerate(
    [
        ("mean", "Correct type", (0, 1.04)),
        ("speed", "Speed error · mph", (0, 8)),
        ("position", "Location error · ft", (0, 1.3)),
    ]
):
    a = ax([0.2 + j * 0.246, 0.411, 0.205, 0.303])
    estimate = vals(channels, column)
    actual = [cfg["observers"][role][j] for role in roles]
    prefix = "" if j == 0 else column + "_"
    low, high = [vals(channels, prefix + e) for e in ("low", "high")]
    yy = np.arange(len(roles))[::-1]
    a.errorbar(
        estimate,
        yy,
        xerr=[estimate - low, high - estimate],
        fmt="o",
        ms=5,
        c=teal,
        lw=2,
        capsize=3,
    )
    a.scatter(actual, yy + 0.14, color=orange, marker="|", s=70, lw=2)
    a.set(
        xlim=xlim,
        yticks=yy,
        yticklabels=[x.title() for x in roles] if j == 0 else [],
        ylim=(-0.5, 5.6),
    )
    a.grid(axis="x", color=grid)
    a.set_title(title, fontsize=10, weight="bold", pad=12)
    if not j:
        a.xaxis.set_major_formatter(mpl.ticker.PercentFormatter(1, 0))
label(0.1, 0.363, "●   Estimate and 90% interval", 10, teal, True)
label(0.55, 0.363, "┃  Generating value", 10, orange, True)
label(
    0.1,
    0.306,
    "Read across a row. Smaller errors indicate more precise cues.\nA larger correct-type probability means better recognition.",
    11,
    linespacing=1.4,
)
close(
    4,
    "Type recognition uses a beta posterior with a uniform prior. Speed and position show root mean square errors with chi-square intervals under zero-mean Gaussian noise. Each fielder contributes one cue per pitch. Runners contribute only when present. These results characterize a simulator and cannot rank real players.",
    "Source   /   channels.csv. Seed 27. 321 cues per core role, 2,247 fielder cues and 260 runner cues.",
)

start(
    5,
    "Simulation-based calibration",
    "Do intervals cover the truth?",
    "Across 1,000 simulated experiments, the true rate fell inside a 90% interval about nine times in ten. More observations narrowed the intervals.",
)
a = ax([0.16, 0.50, 0.70, 0.23])
x = np.arange(4)
a.plot(x, vals(cal, "coverage"), color=teal, marker="o", lw=2)
a.axhline(0.9, color=orange, ls="--")
a.axhspan(
    0.9 - 1.96 * np.sqrt(0.09 / 250),
    0.9 + 1.96 * np.sqrt(0.09 / 250),
    color=grid,
    alpha=0.6,
)
for i, v in enumerate(vals(cal, "coverage")):
    a.text(i, v + 0.009, f"{v:.1%}", ha="center", weight="bold")
a.set(
    xticks=x,
    xticklabels=[r["n"] for r in cal],
    xlabel="Observations per experiment",
    ylim=(0.84, 0.96),
    ylabel="Interval coverage",
)
a.yaxis.set_major_formatter(mpl.ticker.PercentFormatter(1, 0))
a = ax([0.16, 0.287, 0.70, 0.115])
a.hist(vals(rec, "rank"), bins=np.arange(0, 101, 10), color=teal, rwidth=0.88)
a.axhline(100, color=orange, lw=1.5, ls="--")
a.set(
    xlim=(0, 100),
    xlabel="Rank of truth among 99 posterior draws",
    ylabel="Experiments",
    ylim=(0, 145),
)
close(
    5,
    "Top, each point summarizes 250 experiments. The band is an approximate 95% Monte Carlo range under 90% coverage. Bottom, each group of ten ranks has an expected count of 100 under calibration. The prior and likelihood match the generator by design. Neither check tests realism against game footage.",
    "Source   /   calibration.csv and recovery.csv. Beta(2, 4) prior. Simulation-based calibration follows [3, 4].",
)

start(
    6,
    "Computational complexity",
    "The cost of remembering",
    "A persistent pitch state can repeat or redraw from a fixed distribution. Exploiting this structure replaces a matrix multiplication with a vector update.",
)
ks = sorted({int(r["k"]) for r in timings})
med = {}
for j, (title, field) in enumerate(
    [
        ("Transition arithmetic", "transition_flops"),
        ("Measured filter time", "elapsed_ms"),
    ]
):
    a = ax([0.135 + 0.425 * j, 0.431, 0.325, 0.285])
    for method, color in [("dense", orange), ("structured", teal)]:
        groups = [
            vals(
                [r for r in timings if int(r["k"]) == k and r["method"] == method],
                field,
            )
            for k in ks
        ]
        lines = np.median(groups, axis=1)
        a.plot(ks, lines, color=color, marker="o", lw=2, ms=4, label=method.title())
        if j:
            med[method] = lines
            a.fill_between(
                ks, *np.percentile(groups, [25, 75], axis=1), color=color, alpha=0.2
            )
    a.set(
        xscale="log",
        yscale="log",
        xlabel="State count K",
        ylabel="Milliseconds" if j else "Operations",
    )
    a.set_xticks(ks[::2], labels=ks[::2])
    a.xaxis.set_minor_locator(mpl.ticker.NullLocator())
    a.grid(color=grid)
    a.set_title(title, weight="bold", fontsize=11, pad=12)
    if j == 0:
        a.legend(frameon=False, fontsize=9)
ratio = med["dense"][-1] / med["structured"][-1]
label(0.11, 0.343, f"{ratio:.1f}×", 26, teal, True, True)
label(
    0.36,
    0.344,
    f"At 1,024 states the median fell from {med['dense'][-1]:.2f} to\n{med['structured'][-1]:.2f} ms for the same 160 observations.",
    11,
    linespacing=1.45,
)
close(
    6,
    "Both axes are logarithmic. Left, counts cover the prediction step alone. Right, median wall times include setup, observation updates, normalization and decoding. Shading spans the middle half of nine runs. Python overhead dominates small problems. Absolute times depend on hardware and concurrent load.",
    "Source   /   timings.csv. NumPy CPU benchmark with one BLAS thread. Julia compilation is excluded.",
)


def section(y, title, body):
    label(0.08, y, title, 13, teal, True)
    label(0.08, y - 0.036, textwrap.fill(body, 84), 10.9, ink, linespacing=1.48)


def foot(text):
    rule(0.08)
    label(0.08, 0.06, text, 8.4, muted)


start(
    7,
    "Methods",
    "A family of pitch models",
    "Can partial pooling improve prediction when many combinations of pitch type, speed and location occur only a few times?",
)
section(
    0.747,
    "01    The observational unit",
    "We use one row per measured pitch in a public software test fixture [1]. The columns are pitch type K, initial speed V in mph, horizontal location X and height Z in feet. Each continuous variable has five bins. Speed cuts are 80, 86, 92 and 96. Horizontal cuts are −0.83, −0.28, 0.28 and 0.83. Height cuts are 1.50, 2.17, 2.83 and 3.50. The resulting 9 × 5 × 5 × 5 table contains 1,125 possible cells.",
)
section(
    0.535,
    "02    Estimation and factorization",
    "For training count c and total N, assign each joint cell probability (c + 0.02) / (N + 22.5). This is a symmetric Dirichlet posterior predictive distribution. All simpler fits use its marginals. Independence multiplies four univariate laws. The by-type model multiplies P(K) by the three separate conditional laws given K. The spatial model keeps X and Z together within type. The pooled model weights the joint fit by nₖ / (nₖ + 60) and assigns the remaining weight to the spatial fit.",
)
section(
    0.308,
    "03    Evaluation",
    "Each split draws 844 held-out rows without replacement from the counts and uses the remaining 3,376 to estimate all five models. We average negative log probability and the multiclass Brier score [2]. Both favor smaller values. The smallest mean log loss is a descriptive result. Model selection and scoring share these splits. With no pitcher IDs or dates, we cannot evaluate forecasts for unseen players or future games.",
)
foot(
    "PITCH LAB     /     Reproduce with study.py. The packaged aggregate preserves all four-way counts."
)
close(7)
start(
    8,
    "Methods",
    "From intent to observation",
    "The delivery is a shared hidden state. A call, an intended pitch and a measured pitch can differ even when the pitcher and catcher agree.",
)
section(
    0.745,
    "01    Information available at release",
    "Pitch history and the count tilt the public distribution. A catcher samples a call and the pitcher accepts with probability 0.90 or redraws. A command kernel spreads mass over nearby speed and location cells. Workload widens the location kernel. The pitcher knows the intent. The catcher uses a mixture centered on the call. The batter starts from the public prediction. Synthetic sensor readings arrive before the swing decision.",
)
section(
    0.537,
    "02    Updating beliefs",
    "For pitch h and private cue o, multiply the prior by the likelihood to form J(h). Normalize by the sum of J to obtain q(h). Type errors are uniform over the eight alternatives. Speed and position errors are Gaussian. At the exact posterior, the variational free energy Σ q(h) log[q(h) / J(h)] equals the negative log evidence [5]. This identity checks the calculation. It does not establish that players optimize a free energy objective.",
)
section(
    0.323,
    "03    Decisions and feedback",
    "A logistic link maps zone probability and count to swing probability. Contact depends on timing error and type recognition. A separate fielding law uses exit speed, spray, launch angle, park conditions and defensive readiness. Game transitions advance runners and update the lineup, score, inning and workload. Only after the decision does history receive the actual pitch cell. Tactical coefficients are assumptions. Substitution and runner advancement rules remain simplified.",
)
foot(
    "PITCH LAB     /     See game.py, pitches.py and study.toml for the full simulator and observer settings."
)
close(8)
start(
    9,
    "Methods",
    "Inference and verification",
    "The count model has a closed-form answer. That makes it possible to check message passing against an independent implementation.",
)
section(
    0.746,
    "01    A count as a likelihood message",
    "For y successes out of n, a uniform base measure gives the likelihood message Beta(1 + y, 1 + n − y) up to scale. Multiplication by a Beta(a, b) prior yields Beta(a + y, b + n − y). For each pitch type, a = 2.5 and b = 20 follow from summing the cell masses. For the fixed zone they are 8.1 and 14.4. With 1,346 four-seam pitches, the posterior mean is 31.79% and its central 90% interval is 30.61% to 32.97%.",
)
section(
    0.532,
    "02    Backend agreement",
    (
        f"RxInfer.jl {rx['version']} [6] used a custom count likelihood node and a beta prior. We compared posterior means and standard deviations with the Python reference for {rx['rows']:,} fits. The largest absolute discrepancy was {rx['max_error']:.2e}. "
        if rx
        else "No backend comparison is recorded for this run. "
    )
    + "The tests cover nine empirical type rates, zone membership, six synthetic cue channels and 1,000 simulated counts. The full pitch filter and game engine run in Python. A separate GNN model [7] isolates four-seam recognition.",
)
section(
    0.324,
    "03    Recovery and calibration",
    "Each trial draws a probability from Beta(2, 4), simulates a binomial count, and recomputes the posterior from that count alone. Given the truth, the number of 99 posterior draws below it is binomial with probability equal to the posterior CDF there. This generates exact ranks without storing draws [3, 4]. Root mean square error falls from 0.101 at 12 observations to 0.016 at 768. The model assumes independent trials and a fixed rate within each experiment.",
)
foot(
    "PITCH LAB     /     Empirical rates use marginal uncertainty. The ten rate estimates share the same pitches."
)
close(9)
start(
    10,
    "Discussion",
    "What the experiment resolves",
    "Pitch type carries predictive information. The observations leave substantial uncertainty about intent, learning and decision making.",
)
section(
    0.748,
    "01    Exact structure and its limits",
    "At each step a state repeats with probability ρ = 0.65 or redraws from p. A cue identifies it with probability 0.80. For a normalized belief q, prediction is ρq + (1 − ρ)p. A dense K-state transition uses 2K² − K arithmetic operations per step. The equivalent vector form needs 2K after precomputing the refresh term. Storage falls from 8K² to 8K bytes for the transition alone. From 160 synthetic cues the posterior mean for ρ was 0.673, with a 90% interval of 0.61 to 0.74. Cue accuracy was known.",
)
section(
    0.535,
    "02    What evidence would change the conclusion?",
    "The sample lacks pitch sequence, batter identity, targets and reactions. A missed target and a deliberate chase pitch may end in the same cell. Future studies should pair tracked deliveries with catcher targets, swing timing and elicited forecasts. Hold out entire pitchers and future games. Evaluate decision quality separately from recognition, and test calibration under sensor drift and changing pitch repertoires.",
)
label(0.08, 0.349, "References and data", 13, teal, True)
refs = [
    "[1] pybaseball. statcast_test_data.csv, revision e588989359059ba04a510cc12aefa972f0a715d6.",
    "[2] Gneiting & Raftery (2007). Strictly proper scoring rules, prediction, and estimation. JASA 102, 359–378.",
    "[3] Talts et al. (2018). Validating Bayesian inference algorithms with simulation-based calibration. arXiv:1804.06788.",
    "[4] Cook, Gelman & Rubin (2006). Validation of software for Bayesian models using posterior quantiles. JCGS 15.",
    "[5] Friston (2010). The free-energy principle. Nature Reviews Neuroscience 11, 127–138. doi:10.1038/nrn2787.",
    "[6] Bagaev, Podusenko & de Vries (2023). RxInfer. JOSS 8, 5161. doi:10.21105/joss.05161.",
    "[7] Active Inference Institute. Generalized Notation Notation. doi:10.5281/zenodo.7803313.",
]
for i, ref in enumerate(refs):
    label(0.08, 0.308 - 0.031 * i, ref, 8.25)
foot(
    "PITCH LAB     /     Research software and synthetic study. No player-level performance claims."
)
close(10)
pdf.close()
