#!/usr/bin/env bash
# Run the gates against Flowline on the kind cluster: all of them, or those
# named (api webhook automation agents cluster browser). The browser gate is
# only run by name, with FLOWLINE_GATE_PYTHON naming a Python with Playwright.
# Lines carry seconds since the gate began; times go to .jac/kind/timeline.log.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
. "$here/env.sh"
cd "$ROOT"

app="http://127.0.0.1:8080"
stub="http://127.0.0.1:8099"
# What up.sh gave the server, for the gates that read the same settings.
export FLOWLINE_SYNC_INTERVAL_SECONDS=30 FLOWLINE_SYNC_MAX_WORKSPACES=2
export GRAFANA_ADMIN_PASSWORD=ci-grafana
# Never the single-server restart: it kills whatever listens on the port,
# and here that is the container runtime's own forwarder.
unset FLOWLINE_GATE_RESTART
# Every pod is deleted by force, and the command returns when the new pods
# are ready: an old pod can answer for a second or two after its deletion.
export FLOWLINE_GATE_KILL="'$here/kubectl.sh' delete pod -l app.kubernetes.io/name=flowline --grace-period=0 --force && '$here/kubectl.sh' rollout status deployment/flowline --timeout=120s"
export FLOWLINE_GATE_KUBECTL="$here/kubectl.sh"

what() {
    case "$1" in
        api) echo "API gate: register, sign in, every walker, 16 calls at once" ;;
        webhook) echo "Webhook gate: connect, back-fill, signed deliveries, drain, isolation, the scheduled pass" ;;
        automation) echo "Automation gate: entry rules, label, merge and review triggers, PR linking" ;;
        agents) echo "Agents gate: AI runs queued on a move, the runner, every pod killed mid review" ;;
        cluster) echo "Cluster gate: session, graph and limit across pods, turns once, the holder killed, every pod replaced" ;;
        browser) echo "Browser gate: 33 steps in Chromium against the pods" ;;
        *) return 1 ;;
    esac
}

run_gate() {  # name
    local log="$ROOT/.jac/kind/gate-$1.log" began code=0
    local -a cmd=("${FLOWLINE_GATE_PYTHON:-python3}" -u "tests/smoke/${1}_gate.py" "$app" "$stub")
    began="$(date +%s)"
    set +o pipefail
    "${cmd[@]}" 2>&1 | while IFS= read -r line; do
        printf '%4ds %s\n' "$(($(date +%s) - began))" "$line"
    done | tee "$log"
    code="${PIPESTATUS[0]}"
    set -o pipefail
    NOTE="$(grep -cE '^ *[0-9]+s ok ' "$log" || true) ok, $(grep -cE '^ *[0-9]+s FAIL ' "$log" || true) failed"
    # The browser gate counts steps, not checks.
    if [ "$1" = browser ]; then
        NOTE="$(grep -cE '^ *[0-9]+s step ' "$log" || true) steps"
    fi
    return "$code"
}

failed=0
for name in ${*:-api webhook automation agents cluster}; do
    what "$name" > /dev/null || { echo "no such gate: $name" >&2; exit 2; }
    step "$(what "$name")" run_gate "$name" || failed=1
done
exit "$failed"
