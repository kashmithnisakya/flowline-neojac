# Flowline on Kubernetes

Manifests for the server image a release pushes (`kashmithnisakya/flowline`), as kustomize
folders. They run the board, the flow line, GitHub, MCP and sign-in. Coding agents and the
chat do not run in the cluster ([below](#coding-agents)).

| Folder | What it holds |
| --- | --- |
| `base/` | The server: a Deployment of one pod, its Service, and a 1 GiB claim for `/data` |
| `postgres/` | A component: Postgres 17 as a StatefulSet with a 10 GiB claim, its Service, a NetworkPolicy that lets only the server in, the server's `DATABASE_URL` built from its Secret, and an init container that holds the server until Postgres answers |
| `example/` | A deployment to fill in, or copy inside `k8s/`: the namespace `flowline`, an Ingress, the image tag, and the two Secrets made from `flowline.env` and `postgres.env` |

## Deploy

```bash
cp -r k8s/example k8s/mine && cd k8s/mine
cp flowline.env.example flowline.env      # JAC_AUTH_ORIGIN, FLOWLINE_SECRETS_KEY, GitHub, sign-in
cp postgres.env.example postgres.env      # POSTGRES_PASSWORD=$(openssl rand -hex 24)
# ingress.yaml: your ingress class, host and TLS Secret
# kustomization.yaml: newTag, the release to run (latest moves only on a full release)
kubectl apply -k .
kubectl -n flowline rollout status deployment/flowline
```

Keep the copy inside `k8s/`, where its `../base` and `../postgres` resolve. This repository's
`.gitignore` keeps `k8s/mine/` and every `*.env` under `k8s/` out of git. A copy anywhere else needs those two
paths changed to point at this folder.

- **The server exits when it cannot reach the database at start**, and Kubernetes restarts it.
  Its message says to move the data directory aside: do not, the accounts are in it. The
  Postgres component's init container keeps the server from starting first.
- **A managed Postgres** (17 or newer, password sign-in): remove `../postgres` from
  `components`, the `postgres-env` generator, and set `DATABASE_URL` in `flowline.env`. Leave
  `JAC_STORE_TLS` unset so the connection uses TLS.
- **The in-cluster Postgres has no TLS.** The password and the graph cross the pod network in
  the clear, and the NetworkPolicy holds only where the cluster's network plugin enforces
  policies (minikube's default, kindnet, does not). A managed Postgres with TLS is the better choice for real data.
- **The address.** `JAC_AUTH_ORIGIN` is the Ingress's `https://` host. The sign-in callbacks
  (`<origin>/__jac/auth/google`, `/github`) and the GitHub App's URLs (`<origin>/github`,
  `<origin>/webhook/GithubEvent`) are built on it.
- **Request size.** GitHub's webhook can send up to 25 MB; let the ingress pass that.
- **An upgrade** is a new `newTag` and `kubectl apply -k .`. The pod is replaced, not rolled:
  a short gap while it starts.

## Why one pod

- The accounts are a file, `accounts.db`, on the `/data` claim, which one pod mounts.
- The scheduled GitHub sync and the agent queue run inside the process.

So `replicas` stays 1 and the strategy is `Recreate`. Back up the `/data` claim with the
database: without it nobody can sign in.

## The pod

| Setting | Value |
| --- | --- |
| User | 10001, not root, no capabilities, no privilege escalation |
| Root filesystem | Read only. `/tmp` is a 256 MiB `emptyDir` |
| Init container | With the Postgres component: `wait-for-postgres` (`postgres:17`), until `pg_isready` answers |
| Probes | `GET /` on port 8000 (startup up to 5 minutes, then readiness and liveness) |
| Resources | Requests 250m and 256 MiB, a 1 GiB memory limit. It used about 90 MiB with a small workspace |
| Settings | Every value from the Secret `flowline-env`. `JAC_FLOWLINE_LISTEN` and `JAC_FLOWLINE_DATA` are set by the Deployment and win over it |

## Coding agents

A sandbox is a Docker container the server starts, and a pod has no Docker. Leave
`FLOWLINE_SANDBOX` unset in the cluster: the board and everything but agents and the chat work.

To run agents, give the server a Linux machine with Docker 28 or newer outside the cluster:
`FLOWLINE_SANDBOX=docker`, `DOCKER_HOST` naming that machine's Docker over TLS (with its
certificates mounted and `DOCKER_TLS_VERIFY=1`, `DOCKER_CERT_PATH`), `FLOWLINE_SANDBOX_IMAGE`
set to `kashmithnisakya/flowline-bridge:<tag>` pulled on that machine, and a `JAC_AUTH_ORIGIN`
its containers reach. This is untried in a cluster, and coding agents are for test workspaces
only until the sandbox's security review is done (`docs/content/get-started/sandbox-host.md`).
Never mount a node's Docker socket into the pod: that is root on the node.

## Removing it

`kubectl delete -k .` deletes the namespace with everything in it, the `/data` claim and the
database's claim among them: the accounts and the graph are gone. Back them up first.
