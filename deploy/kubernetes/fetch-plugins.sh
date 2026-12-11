#!/usr/bin/env bash
# Fetch the plugin repositories the Kubernetes place builds from, at the
# commits pinned here, into deploy/kubernetes/eco (ignored by git). They are
# used by path: a git package is a whole repository, and these hold several.
set -euo pipefail
cd "$(dirname "$0")"

fetch() {  # repository tag commit
    local dir="eco/$1"
    if [ "$(git -C "$dir" rev-parse HEAD 2>/dev/null || true)" = "$3" ]; then
        return
    fi
    rm -rf "$dir"
    git -c advice.detachedHead=false clone --quiet --depth 1 --branch "$2" "https://github.com/MusabMahmoodh/$1" "$dir"
    local got
    got="$(git -C "$dir" rev-parse HEAD)"
    if [ "$got" != "$3" ]; then
        echo "$1 $2 is $got, not the pinned $3" >&2
        exit 1
    fi
}

mkdir -p eco
fetch neojac-kubernetes v0.1.0 3e453da128987e19e540382c7505bb9cfe6b843c
fetch neojac-postgres v0.2.2 8027b829d87ede3124db99947f11e9cb47a04e97
