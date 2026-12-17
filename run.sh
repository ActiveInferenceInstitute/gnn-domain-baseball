#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
exec julia --project="$root/julia" "$root/julia/play.jl" "$@"
