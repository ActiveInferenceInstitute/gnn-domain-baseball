#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
if [ "$#" -eq 0 ]; then set -- check; fi
usage='run.sh quick [OUTPUT [CONFIG [DATA [OBSERVATIONS]]]] | full [OUTPUT [CONFIG [DATA [OBSERVATIONS]]]] | simulate OUTPUT [CONFIG [DATA [OBSERVATIONS]]] | study primary|second OUTPUT | audit OUTPUT [DRAWS] | validate | check'
case "$1" in
    quick|full|simulate|study|check|audit|validate) ;;
    -h|--help) echo "$usage"; exit 0 ;;
    *) echo "unknown command: $1" >&2; echo "usage: $usage" >&2; exit 2 ;;
esac
if [ "$1" = simulate ] && [ "$#" -lt 2 ]; then
    echo "simulate requires an output path" >&2
    echo "usage: $usage" >&2
    exit 2
fi
exec julia --startup-file=no --project="$root" "$root/scripts/domain.jl" "$@"
