"""Render the seed-27 edition from audited RxInfer output. No fitting here."""
import hashlib
import json
import sys
import textwrap
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np
from matplotlib.backends.backend_pdf import PdfPages
from matplotlib.patches import Circle, Rectangle

def model_digest(root):
    """Recompute the source digest that GNNBaseball.simulate records."""
    models = root / "models"
    sources = [p for p in models.iterdir()
               if p.name.endswith(".gnn.md") or p.name == "composition.toml"]
    sources += [p for p in (root / "src").iterdir() if p.name.endswith(".jl")]
    sources += [root / "Manifest.toml", root / "Project.toml",
                root / "settings" / "study.toml", root / "data" / "empirical.json"]
    hashes = {p.name: hashlib.sha256(p.read_bytes()).hexdigest() for p in sources}
    return hashlib.sha256("".join(sorted(hashes.values())).encode()).hexdigest()

run = Path(sys.argv[1])
root = Path(__file__).resolve().parents[1]
out = root / "evidence"
out.mkdir(exist_ok=True)
paper = root / "paper"
paper.mkdir(exist_ok=True)
meta = json.loads((run / "manifest.json").read_text())
study = json.loads((run / "studies.json").read_text())
bench = json.loads((out / "benchmark.json").read_text())
if meta["artifacts"]["nodes.jsonl"] != "3c2a6b104511370f0f187c9473a76a15ea1aa7f79d38fd0cc93aaee81a15a06b":
    raise ValueError("The fixed captions describe only the archived trajectory")
for name, expected in meta["artifacts"].items():
    if hashlib.sha256((run / name).read_bytes()).hexdigest() != expected:
        raise ValueError(name)
if (study["trace_sha256"] != meta["artifacts"]["nodes.jsonl"] or
        study["model_sha256"] != meta["model_sha256"] or
        meta["seed"] != 27 or not meta["complete_game"] or meta["observations"]):
    raise ValueError("Expected the original seed-27 game and matching study")
if sorted(bench["results"], key=int) != ["8", "16", "32"]:
    raise ValueError("benchmark must measure the 8, 16 and 32 event prefixes")
bench_digests = {row["model_sha256"] for row in bench["results"].values()}
if len(bench_digests) != 1:
    raise ValueError("benchmark horizons disagree on model_sha256")
bench_digest = next(iter(bench_digests))
run_digest = meta["model_sha256"]
if bench_digest != run_digest:
    raise ValueError(
        f"evidence/benchmark.json was measured for model {bench_digest}, but this run "
        f"uses {run_digest}. Regenerate the timing from the same sources before "
        "rendering: julia --startup-file=no --project=. -O0 scripts/benchmark.jl "
        "runs/timing.json "
        "&& cp runs/timing.json evidence/benchmark.json")
current_digest = model_digest(root)
if run_digest != current_digest:
    pins = {"benchmark.json": bench_digest}
    for name in ("primary.json", "second.json"):
        path = out / name
        pins[name] = (json.loads(path.read_text()).get("model_sha256")
                      if path.exists() else None)
    if set(pins.values()) != {run_digest}:
        details = ", ".join(f"{k}={v}" for k, v in sorted(pins.items()))
        raise ValueError(
            f"Run model {run_digest} does not match current repository digest "
            f"{current_digest} and is not the consistent archived evidence provenance "
            f"({details}). Re-run `sh run.sh full runs/seed27` against the current sources.")

events = [json.loads(line) for line in (run / "events.jsonl").open()]
rows = [{} for _ in events]
with (run / "nodes.jsonl").open() as f:
    for line in f:
        r = json.loads(line)
        if r["status"] != "inactive":
            rows[r["t"] - 1][r["node"]] = r
pitches = [r for r in rows if "delivery" in r]
def series(node, field="value"):
    return np.array([r[node][field] for r in pitches])

for key, result in study["results"].items():
    for metric in ("brier", "logloss"):
        for arm in ("baseline", "full"):
            value = series(result.get(arm, arm) + "_" + metric).mean()
            if abs(value - result[metric][arm]) > 1e-10:
                raise ValueError("Inconsistent study summary")
    record = {k:v for k,v in study.items() if k != "results"}
    record.update(result)
    (out / (key + ".json")).write_text(json.dumps(record, indent=2) + "\n")

navy, teal, rust, gold, cream = "#102c3d","#007568","#bb452c","#ffc979","#faf8f0"
plt.rcParams.update({"text.color":navy,"axes.labelcolor":navy,"xtick.color":navy,
                     "ytick.color":navy,"axes.spines.top":False,"axes.spines.right":False,
                     "axes.edgecolor":"#aababa","font.size":11,"axes.facecolor":cream})
pdf = PdfPages(paper / "gnn-domain-baseball.pdf",
               metadata={"Title":"Reading the pitch","CreationDate":None})
def page(n, section, title, intro):
    f = plt.figure(figsize=(8,10),facecolor=cream)
    f.text(.09,.93, f"GNN BASEBALL     /     {section.upper()}",color=teal,weight="bold")
    f.text(.91,.93,f"{n:02}   /   07",ha="right")
    f.text(.09,.84,title,fontsize=27,fontfamily="serif")
    f.text(.09,.795,textwrap.fill(intro,75),va="top",fontsize=12,linespacing=1.5)
    f.text(.09,.044,"ACTIVE INFERENCE INSTITUTE     /     DOMAIN STUDIES                                      SEED 27",size=9)
    return f
def finish(f,caption):
    f.text(.09,.176,textwrap.fill(caption,83),va="top",linespacing=1.5)
    pdf.savefig(f)
    plt.close(f)
def panel(f):
    ax = f.add_axes([.16,.29,.73,.37])
    ax.set_axisbelow(True)
    ax.grid(axis="y",alpha=.22)
    return ax

f=plt.figure(figsize=(8,10),facecolor=navy)
f.text(.09,.92,"GNN BASEBALL    /    COMPUTATIONAL STUDY",color=gold,weight="bold")
f.text(.085,.795,"Reading the pitch",fontfamily="serif",fontsize=44,color=cream)
f.text(.09,.738,"One simulated game through fourteen points of view",fontsize=16,color=cream)
a=f.add_axes([.15,.16,.7,.52],aspect="equal")
a.set(xlim=(-1,1),ylim=(-1,1))
a.axis("off")
a.add_patch(Circle((0,0),.91,color=cream))
for s in [-1,1]:
    t=np.linspace(-.7,.7,100)
    a.plot(s*(.32+.53*t*t),t,color=rust,lw=2)
    for y in np.linspace(-.67,.67,19):
        x=s*(.32+.53*y*y)
        a.plot([x-.06,x,x+.06],[y+.03,y-.015,y+.03],lw=2,color=rust)
for e in events:
    v=int(e["delivery"])-1
    a.scatter(((v//5)%5-2)*.086, (v%5-2)*.086, s=45,color=teal,alpha=.12)
a.add_patch(Rectangle((-.129,-.129),.258,.258,fill=False,ec=navy,lw=1.6))
f.text(.09,.102,"240 pitches   /   1,125 possible states   /   3,050 belief updates",color=gold,fontsize=14)
f.text(.09,.063,"Darker marks indicate more deliveries in a location bin. The box marks the zone.",color=cream,size=10)
pdf.savefig(f)
f.savefig(paper/"cover.png",dpi=150)
plt.close(f)

f=page(2,"Game state","A lead changes on the last pitch",
       "The visitors led 3–2 in the bottom of the ninth. A two-run homer ended the game. Each step carries the score, count, runners, batting order and pitch history into the next decision.")
a=panel(f)
for i,label in enumerate(["Visitors","Home"]):
    a.step(range(1,len(events)+1),[e["score"][i] for e in events],where="post",
           color=[rust,teal][i],lw=2.6,ls=["--","-"][i],label=label)
a.legend(frameon=False)
a.set(xlabel="Event number",ylabel="Runs after the event",yticks=range(5))
finish(f,"Figure 1. Lines overlap while the clubs are tied. Each vertical step records a scoring event. A walk-off stops the simulation immediately. This trajectory uses a population distribution derived from 4,220 measured pitches. All actions and scores are synthetic.")

f=page(3,"Primary study","What the batter learns",
       "The batter starts with a forecast conditioned on the count and pitcher history. A noisy pitch label, velocity and two location cues update that forecast. We score both distributions against the same hidden delivery.")
a=panel(f)
gain=series("prior_logloss")-series("full_logloss")
a.axhline(0,color=navy,lw=1)
a.scatter(np.arange(1,len(gain)+1),gain,c=np.where(gain>0,teal,rust),s=13)
a.set(xlabel="Pitch in game order",ylabel="Joint log loss reduction (nats)")
finish(f,f"Figure 2. Positive values favor the posterior. Private evidence lowered log loss on {(gain>0).sum()} of {len(gain)} pitches by an average of {gain.mean():.3f} nats across all deliveries. Points below zero show occasions when a cue drew probability away from the delivered cell.")

f=page(4,"Cue ablation","A label helps one target",
       "In a second pass the type channel gives every label equal probability. The batter retains the same speed and location readings. We compare each loss with the loss under the full cue model.")
for i,(metric,title) in enumerate([("logloss","Joint log loss (nats)"),("brier","Zone Brier score")]):
    a=f.add_axes([.12+.44*i,.3,.32,.34])
    vals=[series(k+"_"+metric).mean() for k in ["prior","masked","full"]]
    a.bar(["Prior","Masked","Full"],vals,color=[navy,rust,teal],width=.65)
    a.set_title(title,pad=16)
    a.set_ylim(0,max(vals)*1.2)
    for j,v in enumerate(vals):
        a.text(j,v*1.03,f"{v:.4f}",ha="center",size=10)
finish(f,"Figure 3. Lower scores are better. Restoring the label reduces joint log loss by 0.532 nats but raises squared error for the zone by 0.004. A sharper forecast for the complete pitch can still misallocate probability across the zone boundary. Both studies share a single game.")

f=page(5,"Observer diagnostics","Different views of one delivery",
       "A noisy categorical channel and three Gaussian measurements define each observer’s likelihood. Normalizing prior times likelihood yields a posterior over nine types and five bins on each of three continuous axes.")
a=panel(f)
roles=["pitcher","catcher","batter","umpire"]
for i,role in enumerate(roles):
    v=series(role+"_belief","entropy")
    a.scatter(i+np.linspace(-.14,.14,len(v)),v,alpha=.32,s=9,color=teal)
    a.hlines(np.median(v),i-.25,i+.25,color=rust,lw=3)
a.set(xticks=range(4),xticklabels=[s.title() for s in roles],ylabel="Posterior entropy (nats)")
finish(f,"Figure 4. Each cloud spans pitches in temporal order from left to right within a role. Bars mark medians. Lower entropy means greater concentration. Accuracy also depends on whether the belief places mass on the actual delivery. Channel precision is configured for each role.")

f=page(6,"Scaling","How simulation time grows",
       "A fixed graph emits 302 records per event. With A active observers and K cells, belief updates cost O(AK) per delivery. Scanning and copying growing histories can add O(T²) work over T events.")
a=panel(f)
xs=[8,16,32]
for field,label,style in [("linear_estimate_s","Linear projection","--"),("median_s","Measured median","o-")]:
    a.plot(xs,[bench["results"][str(x)][field] for x in xs],style,label=label,color=navy if style=="--" else teal)
for x in xs:
    a.scatter([x]*3,bench["results"][str(x)]["seconds"],s=24,color=rust)
a.legend(frameon=False)
a.set(xlabel="Events in prefix",ylabel="Elapsed seconds",xticks=xs)
finish(f,"Figure 5. Three warm runs per horizon include simulation and trace writes. The dashed line extrapolates the eight-event median. Compilation and the independent audit are excluded. Short prefixes cannot determine the long-run scaling exponent. See evidence/benchmark.json for the raw measurements.")

f=page(7,"Methods and sources","What the audit establishes",
       "The local inference graph couples a predictive law to an evidence factor. Julia samples or clamps the resulting variate. Only declared lag bindings carry state forward. The evaluation branch cannot influence play.")
for y,h,body in [
    (.65,"Numerical agreement","For normalized q and evidence Z, local variational free energy F equals KL(q ‖ p(h|o)) − log Z. The largest absolute gap between F and surprise at a belief site was %.2g nats. Agent costs share observations and cannot be summed into a game likelihood."%meta["max_identity_error"]),
    (.485,"Scope of the evidence","The numerical audit compares posterior vectors with direct Bayes updates. Replay checks events and binary vectors. Neither test identifies human sensory noise. A predictive study needs held-out games split by pitcher and date, with uncertainty estimated across games."),
    (.32,"Sources and replication","Gneiting & Raftery (2007), Strictly Proper Scoring Rules, Prediction, and Estimation, JASA 102, 359–378. Blei, Kucukelbir & McAuliffe (2017), Variational Inference, JASA 112, 859–877. Data come from the pybaseball Statcast fixture pinned in data/README.md.")]:
    f.text(.09,y,h,size=15,color=teal,weight="bold")
    f.text(.09,y-.025,textwrap.fill(body,83),va="top",linespacing=1.35)
finish(f,"Julia 1.11.9   /   RxInfer 6.2.0   /   GNN Baseball\n   Reproduction commands and source hashes are recorded in docs/release.md and methods.lock.json.")
pdf.close()
