#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
if [ "$#" -eq 0 ]; then set -- check; fi
usage='run.sh quick [OUTPUT [CONFIG [DATA [OBSERVATIONS]]]] | full [OUTPUT [CONFIG [DATA [OBSERVATIONS]]]] | simulate OUTPUT [CONFIG [DATA [OBSERVATIONS]]] | study primary|second OUTPUT | audit OUTPUT [DRAWS] | validate | check'
fail() {
    echo "$1" >&2
    echo "usage: $usage" >&2
    exit 2
}
case "$1" in
    quick|full)
        [ "$#" -le 5 ] || fail "$1 accepts at most OUTPUT [CONFIG [DATA [OBSERVATIONS]]]"
        ;;
    simulate)
        [ "$#" -ge 2 ] || fail "simulate requires an output path"
        [ "$#" -le 5 ] || fail "simulate accepts at most OUTPUT [CONFIG [DATA [OBSERVATIONS]]]"
        ;;
    study)
        [ "$#" -eq 3 ] || fail "study requires primary|second and an output path"
        ;;
    audit)
        [ "$#" -ge 2 ] || fail "audit requires an output path"
        [ "$#" -le 3 ] || fail "audit accepts at most OUTPUT [DRAWS]"
        ;;
    validate|check)
        [ "$#" -eq 1 ] || fail "$1 takes no arguments"
        ;;
    -h|--help) echo "$usage"; exit 0 ;;
    *) fail "unknown command: $1" ;;
esac
exec julia --startup-file=no --project="$root" "$root/scripts/domain.jl" "$@"
