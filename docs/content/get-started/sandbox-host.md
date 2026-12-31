# Run a sandbox host

[Coding runs](../concepts/coding-runs.md) and the [chat](../api/chat.md) work
in a sandbox: a container made for one run or one chat session and removed
after it. This page sets a server up to start them, on the Docker of its own
machine. A server without one has no coding agents and no chat.
{ .fl-lede }

!!! note "What the security review accepted"

    The sandbox's [security review](../concepts/sandbox-review.md) is done: each
    finding is fixed or accepted, and its checks have run with the real Claude and
    the real Codex. What it accepted, for whoever turns this on:

    - The sandbox shares a machine with the server and whatever else runs
      there, and on Linux its kernel too.
    - The coding agent reads text anyone may have written, such as an issue or
      a file in the repository, and Codex follows what a repository's
      `AGENTS.md` asks. Whatever it reads goes to the model provider.
    - Codex holds the workspace's OpenAI key while it works, and a steered Codex
      can use OpenAI's API with another account's key. Claude's key stays with
      the bridge. Save keys made for Flowline, with a spending limit.
    - Codex runs any command inside the sandbox without asking. Claude runs
      ones that only read without asking, and on Building asks a person before any other.
    - A run on Building changes files in its copy of the repository, and once a
      person says yes Flowline pushes a branch and opens a pull request. On a
      project that [runs on its own](../concepts/coding-runs.md#a-project-that-runs-on-its-own)
      nobody is asked: the change is pushed with no hold, and In review's agent
      can have Flowline merge it into the base branch. Turn that on for test
      repositories only.
    - A sandbox has no disk limit: give Docker a disk of its own (below).
    - The switch is for the whole server. Once it is on, every workspace on it
      can save a coding agent.

    With `FLOWLINE_SANDBOX` unset, which is the default, none of this runs.

## What you need

| Need | Why |
| --- | --- |
| Docker Engine 28 or newer | An older one cannot close a sandbox's network to the machine it runs on, so the server refuses it |
| The `docker` command, usable by the server's user | The server starts sandboxes with it. Whoever can use it controls the machine, so keep that user to the server. |
| `FLOWLINE_SECRETS_KEY` set | The workspace's model key is saved sealed with it |
| The [GitHub App](github-app.md), with **Contents: read and write** | A run works in a repository the workspace has connected, and clones it with a token for that repository alone ([Contents](github-app.md#contents-read-and-write)). Without the permission, a run on Building is skipped and the others clone public repositories only. |
| About 4 GB of memory for each run | The most a sandbox may use; three may run at once for each workspace, two runs and one chat |
| Branch protection on each repository's base branch | A run on Building pushes a `flowline/` branch only, but its token can write any branch of the repository. Protection on the base branch keeps it there even if a sandbox were taken. |
| A disk of Docker's own | A sandbox has no disk limit (accepted in the [review](../concepts/sandbox-review.md)), so a run can write until Docker's disk is full. Give Docker's data folder (`/var/lib/docker` on Linux) a disk or partition the server does not use, so a full one stops only the sandboxes. |

## Set it up

1.  **Build the bridge**, the program that runs in the sandbox, for the
    processor Docker runs on. It is Linux also on a Mac.

    === "Intel or AMD"

        ```bash
        exojac build bridge --target linux-x86_64
        ```

    === "ARM, Apple silicon included"

        ```bash
        exojac build bridge --target linux-aarch64
        ```

2.  **Build the image** from what that wrote to `dist/`. It holds the bridge,
    `git` and the coding agents, Claude's and Codex's, at the versions
    `bridge/Dockerfile` pins. Codex is most of its size.

    ```bash
    docker build -t flowline-bridge -f bridge/Dockerfile dist
    ```

    A start never pulls an image, so it has to be on the machine. Build it
    again when you update Flowline: one from before Codex was offered fails every
    run on Codex, and one from before Claude's key moved to the bridge (S11) fails
    every run and chat on Claude, since its bridge starts Claude with no key.

3.  **Set the variables** and start the server again.

    ```bash
    export FLOWLINE_SANDBOX=docker
    export JAC_AUTH_ORIGIN=https://flowline.example.com
    ```

    | Variable | Sets | If missing |
    | --- | --- | --- |
    | `FLOWLINE_SANDBOX` | `docker` starts each sandbox as a container | No coding agents: the Agents page says so and `StartAgents` refuses |
    | `FLOWLINE_SANDBOX_IMAGE` | Another name for the image | `flowline-bridge` |
    | `FLOWLINE_SANDBOXES_AT_ONCE` | The sandboxes the whole server runs at once, coding runs and chats together | This machine's memory over 4 GB, at least one. Docker Desktop's VM has less memory than the machine, so set it there |
    | `JAC_AUTH_ORIGIN` | The address a sandbox calls back to, which is also the one people reach the app at | The address the server listens on |

    !!! note "On a Sandjac host"

        [Sandjac](https://github.com/kashmithnisakya/sandjac) runs the same image in gVisor, and
        the server then needs no Docker. Build or pull the image on that host, and set
        `FLOWLINE_SANDBOX=sandjac`, `FLOWLINE_SANDJAC_URL` and `FLOWLINE_SANDJAC_KEY`.
        `FLOWLINE_SANDJAC_ISOLATION` is the least isolation accepted, `gvisor` if unset. Use
        HTTPS unless the host is this machine: the job carries the workspace's model key.

    !!! note "With no public address"

        A sandbox reaches a server on its own machine too. On Docker Desktop
        the default `127.0.0.1:8000` works. On Linux the server has to listen
        where containers reach it, for example
        `JAC_FLOWLINE_LISTEN=0.0.0.0:8000`, which also opens it to your
        network.

4.  **Start the agents.** Connect a repository under **Settings** (⌘,),
    **GitHub**. Then open the **Agents** page, pick Claude or Codex, paste your key for
    it and press **Start agents**. Every role's agent is on from then, and each one runs when a
    task lands on a step of its role (Model Pilot Engineer owns Building). What it
    does is its [skill file](../api/ai-agents.md#the-skill-file), beside it. In a
    project with several repositories, pick the main one on the project's **Settings**
    tab. To stop them, press **Pause all agents** on the Agents page, or remove the key
    they run on (the Agents page's **Settings** tab).

5.  **Try it.** Move a task onto the agent's step and open the task. The run
    shows as a card, first Queued, then Working. While it works, `docker ps`
    lists its two containers, `flowline-run-...` and the same name with
    `-egress`. The **Chat** button in the page's header needs only an Anthropic key: its first
    message waits about 5 seconds on "Starting the agent", and its sandbox
    stops after 10 quiet minutes.

## What a sandbox is

Each run gets two containers and two networks of its own, all removed when it
ends: one with no way out, which the sandbox and the proxy share, and one with a
way out for the proxy alone. No other container can reach the proxy.

```mermaid
flowchart LR
    subgraph net["The run's own network, with no way out"]
        subgraph box["The sandbox"]
            bridge["Bridge<br/><small>user bridge</small>"]
            agent["Coding agent<br/><small>user agent</small>"]
            work[("/work<br/><small>the checkout</small>")]
            bridge -- "starts, and refuses its asks" --> agent
            bridge -- "clones into" --> work
            agent -- "reads" --> work
        end
        proxy["Proxy<br/><small>a container of its own</small>"]
    end
    box --> proxy
    proxy -- "the run's second network" --> flowline["Flowline"]
    proxy -- "the bridge's git alone" --> github["GitHub"]
    proxy --> model["Model provider"]
```

**Two users.** The bridge and the coding agent share the checkout, which the agent
can read and not write, and nothing else. The run's job, which holds the bridge's token, is a file only the
bridge's user can read, and the agent runs with no capabilities. So the agent
cannot report as the bridge, or read what the bridge holds.

| The sandbox has | |
| --- | --- |
| Memory | 4 GB, with no swap. Past it, the process that asked is stopped and the run goes on. |
| Disk | No limit: see [What you need](#what-you-need) |
| Processors, and processes | 2, and 512 |
| Capabilities | All dropped but four, which start the bridge as its own user and the agent as the other |
| Open ports, mounted folders | None. The Docker socket is not in it. |
| Server secrets | None: not the database's address, `FLOWLINE_SECRETS_KEY` or the GitHub App's key |
| The workspace's model key | Claude's stays with the bridge, which puts it on each of Claude's model calls: Claude holds a stand-in that works only through the bridge. Codex is handed its key as it signs in |

## What a sandbox may reach

Three addresses, through the proxy. Everything else is refused, the machine it
runs on and its private network included.

| Address | For |
| --- | --- |
| Flowline's own | The bridge's reports and the agent's `/mcp` calls. The only one that may be a private address. |
| `github.com` | The bridge's git alone: the clone and the push. Each sandbox has a key of its own, in the job only the bridge can read, and the proxy holds only its digest. The agent is refused (`407`) |
| The model provider's, `api.anthropic.com` for Claude or `api.openai.com` for Codex | The model calls. A run reaches its own agent's only. Claude's go through the bridge, which holds the key the proxy asks for, so Claude itself is refused (`407`); Codex calls OpenAI itself |

A package registry is not among them, so nothing can be installed during a run.

## Look after it

The server removes a sandbox when its run ends, also after a restart of the
server. To see what is there:

```bash
docker ps -a --filter label=flowline.sandbox
docker network ls --filter label=flowline.sandbox
```

| You see | Look at |
| --- | --- |
| The Agents page says "This server can't run agents yet" | `FLOWLINE_SANDBOX` is unset or misspelled in the server's environment |
| "The sandbox could not be started." | The server's output, a line that starts with `sandbox`: Docker is not answering or is older than 28, or the image is not on the machine (`No such image`) |
| "The coding agent could not sign in. Check the model key.", or "Anthropic refused this key" (or OpenAI) on the Agents page | The key saved on the Agents page's **Settings** tab is wrong, or was revoked. No agent starts on it again until it is replaced |
| "The coding agent could not be started." for Codex alone | The image was built before Codex was offered. Build it again. |
| "The sandbox stopped answering." | The sandbox cannot reach the server: `JAC_AUTH_ORIGIN`, or the address it listens on. Or the container ran out of memory. |
| "The repository could not be cloned: it is private, or there is no such repository" | The workspace has no GitHub connection, or GitHub gave no token for a run that only reads: a private repository needs both, and **Contents** accepted by the installation |
| A run skipped with "GitHub has not been given the Contents permission." | The App does not ask for **Contents: read and write**, or the installation has not accepted it ([Contents](github-app.md#contents-read-and-write)) |
| "GitHub did not give a token for the repository." | GitHub did not answer when the run started. It is tried again like a sandbox that could not start; the server's output has a line that starts with `github:` |
| A run stays Queued | Two others of the workspace are running, someone pressed Pause all agents on the Agents page, or `FLOWLINE_AGENTS_PAUSED` is set |
| The chat says "Starting the agent" and nothing comes | The same causes as a run's: the server's output, a line that starts with `chat sandbox` |

**To stop new runs** at once, set `FLOWLINE_AGENTS_PAUSED=1` and start the
server again. New chat sessions stop too; runs and sessions under way finish. Unset
`FLOWLINE_SANDBOX` only after they have: with it unset the server no longer
removes their containers.

!!! warning "`FLOWLINE_SANDBOX=fake` isolates nothing"

    It runs the bridge and the coding agent as plain processes of the server's
    own user, with the program `FLOWLINE_BRIDGE` names. The gates use it with a
    scripted agent. Never set it where a real agent or a real workspace is.
