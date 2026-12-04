#!/usr/bin/env bash
# Delete the kind cluster and everything in it, and its kubeconfig. The
# timeline (.jac/kind/timeline.log) is kept.
set -euo pipefail
. "$(cd "$(dirname "$0")" && pwd)/env.sh"
step "Delete the kind cluster" kind delete cluster --name "$CLUSTER" --kubeconfig "$KUBECONFIG"
rm -f "$KUBECONFIG"
