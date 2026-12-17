#!/bin/bash
set -eu
here=$(cd "$(dirname "$0")" && pwd)
cd "${1:?path to GeneralizedNotationNotation}"
for path in "$here"/gnn/*.gnn.md; do
  PYTHONPATH=src${PYTHONPATH:+:$PYTHONPATH} python -c 'from gnn.cli import main; raise SystemExit(main())' validate "$path" --strict
done
