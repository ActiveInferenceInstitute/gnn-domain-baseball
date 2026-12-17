"""Read game JSONL from stdin and produce a self-contained browser replay."""

import json
import sys
from pathlib import Path

rows = []
for line in sys.stdin:
    row = json.loads(line)
    if "pitch" in row:
        for agent in row["beliefs"].values():
            agent.pop("prior_joint", None)
            agent.pop("posterior_joint", None)
        rows.append(row)
if not rows:
    raise ValueError("no pitches")
payload = json.dumps(rows, separators=(",", ":")).replace("<", "\\u003c")
print(Path(__file__).with_name("replay.html").read_text().replace("/*DATA*/", payload))
