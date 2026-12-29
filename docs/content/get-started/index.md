# Get started

From a clean machine and a Postgres database to a running board in three
commands. Everything past that (sign-in providers, GitHub, the chat and the
coding agents) is optional and switches on through environment variables.
{ .fl-lede }

## Prerequisites

| Need | Why |
| --- | --- |
| macOS or Linux with `bash` and `curl` | The neojac installer is a shell script that downloads a native binary |
| `git` | To clone the repo |
| Postgres 17 or newer | The app keeps its graph there ([The database](run-locally.md#the-database)) |
| Nothing else | `neojac` carries its own CPython and Node, and `neojac install` fetches the Python and npm packages and the store plugin `jac.toml` lists |

!!! tip "Optional credentials"

    None of these are needed to run the app. Each one lights up one feature.
    Only the database's address, `DATABASE_URL`, is required.

    - A [sandbox host](sandbox-host.md) for the coding agents and the [chat](../api/chat.md)
    - A Google or GitHub OAuth client for [single sign-on](sso.md)
    - A GitHub App for the [GitHub integration](github-app.md)

## Quickstart

1.  **Install neojac**

    ```bash
    curl -fsSL https://github.com/jaseci-labs/neojac/releases/download/v0.6.13/install.sh \
      | bash -s -- --version 0.6.13
    ```

    `jac.toml` says the oldest release the project builds with
    (`neojac = "{{ jac_version }}"`), and CI formats, checks and builds with
    the exact release named by `NEOJAC_VERSION` in
    `.github/workflows/ci.yml`, so match that one locally.
    See [Install neojac](install-jac.md).

2.  **Clone and install dependencies**

    ```bash
    git clone https://github.com/kashmithnisakya/flowline-neojac.git
    cd flowline-neojac
    neojac install
    ```

3.  **Build and serve**

    ```bash
    export DATABASE_URL=postgresql://flowline:<password>@127.0.0.1:5432/flowline
    export JAC_STORE_TLS=off      # only for a database that speaks no TLS
    neojac run flowline
    ```

    The first build compiles the server and bundles the client, then prints
    `listening on http://127.0.0.1:8000/`. The database's address is the only
    thing a first run needs ([The database](run-locally.md#the-database));
    [Configuration](configuration.md) lists what each other environment
    variable switches on.

4.  **Sign up**

    Open <http://127.0.0.1:8000> and choose **Sign up**. Setup asks for the
    workspace's name and its first project, and gives it the Software team
    flow line and its four roles; the board then opens with a new task ready
    to type.

## Next steps

<div class="grid cards" markdown>

-   :material-console:{ .lg .middle } **[Run locally](run-locally.md)**

    Running the built program or working on it with rebuilds, the address,
    the Postgres database it needs and where the data is kept.

-   :material-tune-variant:{ .lg .middle } **[Configuration](configuration.md)**

    Every environment variable and every `jac.toml` table, with what each one
    changes.

-   :material-account-key-outline:{ .lg .middle } **[Single sign-on](sso.md)**

    Google and GitHub sign-in, and the callback URLs each provider needs.

-   :material-github:{ .lg .middle } **[Connect GitHub](github-app.md)**

    Create the GitHub App, set its webhook, and test deliveries locally.

-   :material-connection:{ .lg .middle } **[Connect an AI client](mcp.md)**

    Let Claude, Cursor or another MCP client read a workspace and work its
    tasks.

-   :material-cube-outline:{ .lg .middle } **[Run a sandbox host](sandbox-host.md)**

    Let AI agents work on a repository in a container, and open pull requests.

</div>
