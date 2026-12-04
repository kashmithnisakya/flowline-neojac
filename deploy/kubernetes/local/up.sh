#!/usr/bin/env bash
# Flowline as two pods on a kind cluster, at http://127.0.0.1:8080: make the
# cluster if it is not there, build the image for the Kubernetes place, load
# it and apply the manifests. --no-build keeps the image. Needs docker, kind,
# kubectl and openssl. Each step's time goes to .jac/kind/timeline.log.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
. "$here/env.sh"
cd "$ROOT"

make_cluster() {
    mkdir -p "$(dirname "$KUBECONFIG")"
    kind create cluster --name "$CLUSTER" --config "$here/cluster.yaml" --kubeconfig "$KUBECONFIG"
}

build_image() {
    docker build -f deploy/kubernetes/Dockerfile -t "$IMAGE" .
    NOTE="$(docker images "$IMAGE" --format '{{.Size}}')"
}

# Only the app's image is loaded: the nodes pull Postgres and Python.
load_image() {
    kind load docker-image "$IMAGE" --name "$CLUSTER"
}

# The settings CI gives the server for the gates (.github/workflows/ci.yml),
# with the stand-in's address inside the cluster. The App key is kept from
# one run to the next, so pods of two rollouts sign with the same one.
make_settings() {
    kubectl --context "kind-$CLUSTER" apply -f "$here/namespace.yaml"
    k create configmap github-stub --from-file="$ROOT/tests/smoke/github_stub.py" \
        --dry-run=client -o yaml | k apply -f -
    if k get secret flowline-env > /dev/null 2>&1; then
        NOTE="the Secret flowline-env was kept"
        return
    fi
    k create secret generic flowline-env \
        --from-literal=DATABASE_URL="postgresql://flowline:local-postgres@postgres:5432/flowline" \
        --from-literal=JAC_STORE_TLS=off \
        --from-literal=JAC_AUTH_TLS=off \
        --from-literal=JAC_LIMITS_TLS=off \
        --from-literal=JAC_FILES_TLS=off \
        --from-literal=JAC_TRANSPORT_CLIENT_HEADER=x-gate-client \
        --from-literal=GITHUB_API_BASE=http://github-stub:8099 \
        --from-literal=GITHUB_WEB_BASE=http://github-stub:8099 \
        --from-literal=GITHUB_APP_ID=1 \
        --from-literal=GITHUB_APP_SLUG=ci-app \
        --from-literal=GITHUB_APP_CLIENT_ID=ci-client \
        --from-literal=GITHUB_APP_CLIENT_SECRET=ci-secret \
        --from-literal=GITHUB_APP_PRIVATE_KEY="$(openssl genrsa 2048 2>/dev/null | base64 | tr -d '\n')" \
        --from-literal=GITHUB_APP_WEBHOOK_SECRET=ci-webhook-secret \
        --from-literal=FLOWLINE_SYNC_INTERVAL_SECONDS=30 \
        --from-literal=FLOWLINE_SYNC_MAX_WORKSPACES=2 \
        --from-literal=FLOWLINE_FAKE_LLM=1 \
        --from-literal=FLOWLINE_AI_INTERVAL_SECONDS=5 \
        --from-literal=FLOWLINE_AI_BACKOFF_SECONDS=2 \
        --from-literal=FLOWLINE_AI_LEASE_SECONDS=8 \
        --from-literal=FLOWLINE_SECRETS_KEY=ci-secrets-key \
        --from-literal=GRAFANA_ADMIN_PASSWORD=ci-grafana
    NOTE="a new Secret flowline-env, with a new App key"
}

# The image's tag does not change, so the pods are replaced to take a new one.
roll_app() {
    k rollout restart deployment/flowline
    k rollout status deployment/flowline --timeout=180s
    NOTE="$(k get pods -l app.kubernetes.io/name=flowline --no-headers -o wide \
        | awk '$3 == "Running" {printf "%s%s on %s", (n++ ? ", " : ""), $1, $7}')"
}

if ! kind get clusters 2>/dev/null | grep -qx "$CLUSTER"; then
    step "Create the kind cluster: a control plane and two workers" make_cluster
elif [ ! -s "$KUBECONFIG" ]; then
    mkdir -p "$(dirname "$KUBECONFIG")"
    kind export kubeconfig --name "$CLUSTER" --kubeconfig "$KUBECONFIG"
fi
if [ "${1:-}" != "--no-build" ]; then
    step "Build the image for the Kubernetes place" build_image
fi
step "Load the app's image into the three nodes" load_image
step "Namespace, the stand-in's ConfigMap and the app's settings" make_settings
step "Apply the manifests (rights, Deployment, Services, Postgres, stand-in)" k apply -k "$here"
step "Wait for Postgres to be ready" k rollout status statefulset/postgres --timeout=180s
step "Wait for the GitHub stand-in to be ready" k rollout status deployment/github-stub --timeout=120s
step "Replace the app's pods and wait until both are ready" roll_app
k get pods -o wide
echo "Flowline: http://127.0.0.1:8080   GitHub stand-in: http://127.0.0.1:8099"
