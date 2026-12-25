#!/bin/bash
set -eu
here=$(cd "$(dirname "$0")" && pwd)
if [ "$#" -ne 1 ]; then
  echo "usage: $0 /path/to/Generalized_Notation_Notation" >&2
  exit 2
fi
cd "$1"
if ! git rev-parse --git-dir >/dev/null 2>&1; then
  echo "GNN checkout $1 is not a git repository" >&2
  exit 1
fi
lock="$here/methods.lock.json"
expected_repo=$(METHODS_LOCK="$lock" python3 -c \
  'import json, os; print(json.load(open(os.environ["METHODS_LOCK"]))["model_language"]["repository"])')
expected_commit=$(METHODS_LOCK="$lock" python3 -c \
  'import json, os; print(json.load(open(os.environ["METHODS_LOCK"]))["model_language"]["commit"])')
origin=$(git remote get-url origin 2>/dev/null || true)
if [ -z "$origin" ]; then
  echo "GNN checkout has no origin remote; expected repository $expected_repo" >&2
  exit 1
fi
normalized=$(ORIGIN="$origin" python3 - <<'PY'
import os
url = os.environ["ORIGIN"].strip().rstrip("/")
if url.endswith(".git"):
    url = url[:-4]
if url.startswith("git@"):
    rest = url.split("@", 1)[1]
    path = rest.replace(":", "/", 1) if ":" in rest else rest
    path = path.split("/", 1)[1] if "/" in path else path
elif "://" in url:
    rest = url.split("://", 1)[1]
    if "@" in rest:
        rest = rest.split("@", 1)[1]
    path = rest.split("/", 1)[1] if "/" in rest else rest
else:
    path = url
print(path)
PY
)
expected_norm=$(EXPECTED="$expected_repo" python3 -c \
  'import os; print(os.environ["EXPECTED"].strip().rstrip("/").removesuffix(".git").lower())')
actual_norm=$(NORMALIZED="$normalized" python3 -c \
  'import os; print(os.environ["NORMALIZED"].strip().lower())')
if [ "$actual_norm" != "$expected_norm" ]; then
  echo "GNN checkout origin '$origin' does not match methods.lock.json repository '$expected_repo'" >&2
  exit 1
fi
actual_commit=$(git rev-parse HEAD)
if [ "$actual_commit" != "$expected_commit" ]; then
  echo "GNN checkout $actual_commit does not match methods.lock.json $expected_commit" >&2
  exit 1
fi
dirty=$(git status --porcelain)
if [ -n "$dirty" ]; then
  echo "GNN checkout has uncommitted changes; expected a clean worktree" >&2
  printf '%s\n' "$dirty" >&2
  exit 1
fi
for path in "$here"/models/*.gnn.md; do
  PYTHONDONTWRITEBYTECODE=1 PYTHONPATH=src${PYTHONPATH:+:$PYTHONPATH} python3 -c 'from gnn.cli import main; raise SystemExit(main())' validate "$path" --strict
done
