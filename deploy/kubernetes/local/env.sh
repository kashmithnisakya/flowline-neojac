# Sourced by the scripts here. Every call goes to the kind cluster through a
# kubeconfig of its own (.jac/kind/kubeconfig), with the context named, so the
# machine's own kubeconfig and its current context are never read or changed.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
CLUSTER="${FLOWLINE_KIND_CLUSTER:-flowline}"
IMAGE="flowline:kind"
export KUBECONFIG="$ROOT/.jac/kind/kubeconfig"
TIMELINE="$ROOT/.jac/kind/timeline.log"

k() {
    kubectl --context "kind-$CLUSTER" --namespace flowline "$@"
}

# step "<what happens>" command...: run it, say how long it took, and add a
# line to the timeline: start | script | seconds | result | what happened.
# A command may leave more to say in NOTE.
step() {
    local what="$1" at began took code=0
    shift
    at="$(date '+%Y-%m-%d %H:%M:%S')"
    began="$(date +%s)"
    NOTE=""
    echo "== $what"
    "$@" || code=$?
    took="$(($(date +%s) - began))"
    mkdir -p "$(dirname "$TIMELINE")"
    printf '%s | %-5s | %4d s | %s | %s%s\n' "$at" "$(basename "$0" .sh)" "$took" \
        "$([ "$code" = 0 ] && echo ok || echo "failed ($code)")" "$what" "${NOTE:+: $NOTE}" >> "$TIMELINE"
    echo "   $took s${NOTE:+, $NOTE}"
    return "$code"
}
