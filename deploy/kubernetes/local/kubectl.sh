#!/usr/bin/env bash
# kubectl against the kind cluster's flowline namespace and nothing else:
#   deploy/kubernetes/local/kubectl.sh get pods
set -euo pipefail
. "$(cd "$(dirname "$0")" && pwd)/env.sh"
k "$@"
