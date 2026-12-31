# flowline

Your GitHub issues on one line, with an agent for every role. Built in
[Jac](https://www.jaseci.org/) on [exojac](https://github.com/exojac/exojac).
The full documentation is at <https://kashmithnisakya.github.io/flowline-neojac/>.

![The board: tasks grouped by the flow line's steps, with a task's sheet open beside it](assets/screenshots/board.png)

| Flow line | Roadmap |
| --- | --- |
| ![The flow line: seven steps, each owned by a role, with the GitHub events that move work between them](assets/screenshots/flow-line.png) | ![The roadmap: each dated task a bar from its start to its due date](assets/screenshots/roadmap.png) |

![Agents: one coding agent for each role, at work once you add a key](assets/screenshots/agents.png)

## Install exojac

The app is written for exojac 0.8.8 (`jac.toml`, and the release CI runs):

```bash
curl -fsSL https://github.com/exojac/exojac/releases/download/v0.8.8/install.sh \
  | bash -s -- --version 0.8.8
exojac --version
```

## Run

You need Postgres 17 or newer, with a user that signs in with a password.

```bash
exojac install                  # the packages jac.toml lists
cp .env.example .env            # then fill in DATABASE_URL at least
set -a; . ./.env; set +a        # the server reads its environment, not the file
exojac run flowline             # build and serve at http://127.0.0.1:8000
```

`exojac dev flowline` rebuilds as you edit. `exojac build flowline` writes one
program to `dist/flowline-<os>-<arch>/`, run as `dist/flowline-*/flowline`.

Coding agents and the chat run in a Docker container. Build its image once,
then set `FLOWLINE_SANDBOX=docker`:

```bash
exojac build bridge --target linux-x86_64     # or linux-aarch64
docker build -t flowline-bridge -f bridge/Dockerfile dist
```

### From the images

A published release pushes two images to Docker Hub, built for amd64:
`kashmithnisakya/flowline`, the server with no settings in it, and
`kashmithnisakya/flowline-bridge`, the sandbox. Give the server its environment
as it starts, and keep `/data`, where the accounts are, on a volume:

```bash
docker run -p 8000:8000 -v flowline-data:/data --env-file .env kashmithnisakya/flowline:<tag>
```

In a container `127.0.0.1` is the container itself, so `DATABASE_URL` names the
database's own host. For coding agents, pull the sandbox image on the machine
whose Docker starts them and set `FLOWLINE_SANDBOX_IMAGE` to it; the server image
holds the `docker` client, so `DOCKER_HOST` can name that machine.

For Kubernetes, `k8s/` holds kustomize manifests for the server image and an optional
Postgres (`k8s/README.md`).

## Environment

Only `DATABASE_URL` is required. `.env.example` says how to fill in each value.

| Variable | What it is for |
| --- | --- |
| `DATABASE_URL` | **Required.** The Postgres address, `postgresql://user:password@host:5432/db` |
| `JAC_STORE_TLS` | `off` for a local Postgres without TLS |
| `JAC_FLOWLINE_LISTEN` | The address to serve on (default `127.0.0.1:8000`) |
| `JAC_FLOWLINE_DATA` | The data directory (accounts live there) |
| `HOST` | The public origin, read at build time for the link preview |
| `JAC_AUTH_ORIGIN` | The origin people reach the app at; sign-in callbacks are built from it |
| `SSO_GOOGLE_CLIENT_ID`, `SSO_GOOGLE_CLIENT_SECRET` | Google sign-in (also needs `JAC_AUTH_ORIGIN`) |
| `SSO_GITHUB_CLIENT_ID`, `SSO_GITHUB_CLIENT_SECRET` | GitHub sign-in |
| `GITHUB_APP_ID`, `GITHUB_APP_SLUG`, `GITHUB_APP_CLIENT_ID`, `GITHUB_APP_CLIENT_SECRET`, `GITHUB_APP_PRIVATE_KEY`, `GITHUB_APP_WEBHOOK_SECRET` | The GitHub App that syncs issues and pull requests (its settings are in `.env.example`) |
| `FLOWLINE_SECRETS_KEY` | Seals each workspace's Anthropic and OpenAI keys; set once, never change (`openssl rand -hex 32`) |
| `FLOWLINE_SANDBOX` | `docker` or `sandjac` to run coding agents and the chat |
| `FLOWLINE_SANDJAC_URL`, `FLOWLINE_SANDJAC_KEY` | The address and key of the [Sandjac](https://github.com/kashmithnisakya/sandjac) host, for `sandjac` |
| `FLOWLINE_SANDBOX_IMAGE` | The sandbox image (default `flowline-bridge`) |
| `FLOWLINE_MCP_ORIGINS` | Other origins allowed to call `/mcp`, comma-separated |

## License

[MIT](LICENSE)
