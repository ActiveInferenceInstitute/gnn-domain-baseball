#!/bin/bash
set -eu
here=$(cd "$(dirname "$0")" && pwd)
cd "${1:?path to Generalized_Notation_Notation}"
expected=$(METHODS_LOCK="$here/methods.lock.json" python3 -c \
  'import json, os; print(json.load(open(os.environ["METHODS_LOCK"]))["model_language"]["commit"])')
actual=$(git rev-parse HEAD)
if [ "$actual" != "$expected" ]; then
  echo "GNN checkout $actual does not match methods.lock.json $expected" >&2
  exit 1
fi
for path in "$here"/models/*.gnn.md; do
  PYTHONPATH=src${PYTHONPATH:+:$PYTHONPATH} python -c 'from gnn.cli import main; raise SystemExit(main())' validate "$path" --strict
done
