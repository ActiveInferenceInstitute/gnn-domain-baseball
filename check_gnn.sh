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
if ! ORIGIN="$origin" EXPECTED="$expected_repo" python3 - <<'PY'
import os
import re
import sys
from urllib.parse import urlsplit

def repository(origin):
    if re.search(r"[\s\\\x00-\x1f\x7f?#]", origin):
        return None
    scp = re.fullmatch(r"git@github\.com:(.+)", origin, re.ASCII | re.IGNORECASE)
    if scp:
        return scp[1].rstrip("/").lower().removesuffix(".git")
    ports = {"http": 80, "https": 443, "ssh": 22, "git": 9418}
    try:
        url = urlsplit(origin)
        if (url.netloc.count("@") > 1 or url.username == "" or url.password == ""
                or url.netloc.endswith(":")):
            return None
        canonical = (url.scheme in ports and url.hostname == "github.com"
                     and url.port in (None, ports[url.scheme]))
        ssh_over_443 = (url.scheme == "ssh"
                        and url.netloc.rsplit("@", 1)[-1].lower() == "ssh.github.com:443")
        if canonical or ssh_over_443:
            return url.path.removeprefix("/").rstrip("/").lower().removesuffix(".git")
    except ValueError:
        pass
    return None

sys.exit(repository(os.environ["ORIGIN"]) != os.environ["EXPECTED"].lower())
PY
then
  echo "GNN checkout origin does not match methods.lock.json repository 'github.com/$expected_repo'" >&2
  exit 1
fi
actual_commit=$(git rev-parse HEAD)
if [ "$actual_commit" != "$expected_commit" ]; then
  echo "GNN checkout $actual_commit does not match methods.lock.json $expected_commit" >&2
  exit 1
fi
dirty=$(git status --porcelain=v1 --untracked-files=all)
if [ -n "$dirty" ]; then
  echo "GNN checkout has uncommitted changes; expected a clean worktree" >&2
  printf '%s\n' "$dirty" >&2
  exit 1
fi
for path in "$here"/models/*.gnn.md; do
  PYTHONDONTWRITEBYTECODE=1 PYTHONPATH=src${PYTHONPATH:+:$PYTHONPATH} python3 -c 'from gnn.cli import main; raise SystemExit(main())' validate "$path" --strict
done
