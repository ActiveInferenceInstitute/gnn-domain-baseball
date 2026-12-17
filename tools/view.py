"""Package recorded diagnostics for a local browser. No model code."""
import base64
import gzip
import json
import sys
from pathlib import Path

root = Path(sys.argv[1])
meta = json.loads((root/'manifest.json').read_text())
fields = 'status value prediction prediction_error surprise vfe energy entropy kl innovation vfe_gap'.split()
rows = []
with (root/'nodes.jsonl').open() as f:
    for t in range(1,meta['steps']+1):
        step = []
        for s in meta['nodes']:
            row = json.loads(next(f))
            assert row['t']==t and row['node']==s['name']
            step.append([row[k] for k in fields])
        rows.append(step)
    assert not f.read()
payload = json.dumps(dict(meta=meta,rows=rows,fields=fields),separators=(',',':')).encode()
token = base64.b64encode(gzip.compress(payload,compresslevel=5,mtime=0)).decode()
print(Path(__file__).with_name('view.html').read_text().replace('__PAYLOAD__',token))
