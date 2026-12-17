#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
if [ "$#" -eq 0 ]; then set -- check; fi
case "$1" in
    quick|full|simulate|study|check|audit|validate) ;;
    -h|--help) echo 'run.sh quick|full|simulate [OUTPUT [CONFIG [DATA [OBSERVATIONS]]]] | study primary|second OUTPUT | audit OUTPUT [DRAWS] | validate | check'; exit 0 ;;
    *) set -- simulate "$@" ;;
esac
exec julia --startup-file=no --project="$root" "$root/scripts/domain.jl" "$@"
