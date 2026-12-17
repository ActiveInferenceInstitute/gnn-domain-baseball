#!/bin/sh
set -eu
root=$(cd "$(dirname "$0")" && pwd)
cd "${1:?path to GeneralizedNotationNotation}"
PYTHONPATH=src${PYTHONPATH:+:$PYTHONPATH} python -c 'from gnn.cli import main; raise SystemExit(main())' validate "$root/pitch.gnn.md" --strict
