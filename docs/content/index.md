---
title: flowline documentation
template: home.html
hide:
  - navigation
  - toc
---

# flowline documentation

<div class="grid cards" markdown>

-   :material-rocket-launch-outline:{ .lg .middle } **Run it locally**

    ---

    Install exojac, pull dependencies and serve the app on
    `127.0.0.1:8000` in a few minutes.

    [:octicons-arrow-right-24: Get started](get-started/index.md)

-   :material-graph-outline:{ .lg .middle } **Understand the graph**

    ---

    Boxes, containers and typed edges: how a workspace is stored, and why one
    tenant can never reach another.

    [:octicons-arrow-right-24: Data graph](concepts/data-graph.md)

-   :material-api:{ .lg .middle } **Call the API**

    ---

    All {{ walker_count }} endpoints, with request fields generated straight
    from the walker source, report shapes and examples.

    [:octicons-arrow-right-24: API reference](api/index.md)

-   :material-cloud-upload-outline:{ .lg .middle } **Deploy**

    ---

    One program beside Postgres, configured by environment variables, and
    the notes from the earlier jaclang deployment.

    [:octicons-arrow-right-24: Deploy](deploy/index.md)

</div>

## What flowline does

In flowline a workspace runs on one flow line, the steps a software team's
work really takes (loops and branches included), and **the board becomes
those steps**: one project's work, stacked
step by step down the page. Every move lands in the task's activity log, so
the standup note is already there. Dated tasks are followed on a roadmap.

![A tour of Flowline: sign in to the board, tick a task's checklist and read how it got there, a move the next step's rule refuses, the flow line with its automatic arrows and its role lanes, the roadmap and the Overview](assets/demo/flowline-demo.gif){ .fl-demo loading=lazy }

<div class="grid cards fl-features" markdown>

-   :material-transit-connection-variant:{ .lg } **One flow line, set by Flowline**

    Every workspace runs on the Software team line: seven steps from a new
    GitHub issue to Done, with a role on each. Each step carries a *kind*
    (start, active, handoff, blocked, done) behind its name, and the app
    keys behaviour on the kind.

    [:octicons-arrow-right-24: Flow lines](concepts/flow-lines.md)

-   :material-notebook-edit-outline:{ .lg } **Task events write the log**

    Creating a task and every move land in the log with timestamps, issue and
    PR links and the role that owns the step. A task's sheet shows its travel, and
    the Overview counts the week.

    [:octicons-arrow-right-24: The activity log](concepts/activity-log.md)

-   :material-github:{ .lg } **GitHub, live**

    Install a GitHub App on the repos you choose. Issues and pull requests
    reach an open board within seconds through signed webhooks.

    [:octicons-arrow-right-24: GitHub sync](concepts/github-sync.md)

-   :material-creation-outline:{ .lg } **A chat that reads your work**

    Claude, in a sandbox, reads the workspace through Flowline's own
    tools, answers questions and writes the standup note. Ask, and it creates a
    task or moves one.

    [:octicons-arrow-right-24: Chat](api/chat.md)

</div>

## How the pieces fit

flowline is one Jac project, built by exojac into one program. That program
serves the React client and the walker API, and keeps a graph per account in
its store, Postgres: `jac.toml` names the Postgres store plugin.

```mermaid
flowchart LR
    ui["Browser<br/><small>React client</small>"]
    gh["GitHub"]
    ui ~~~ gh

    subgraph server["flowline (one program)"]
        direction TB
        api["/__jac/spawn/api/*<br/><small>services/</small>"]
        auth["/__jac/auth/*<br/><small>accounts, sign-in</small>"]
        hook["/webhook/GithubEvent<br/><small>signature-checked</small>"]
    end

    box["Sandbox<br/><small>coding runs, the chat</small>"]
    db[("Store<br/><small>a graph per account</small>")]

    ui -- "session token" --> api
    ui -- "login" --> auth
    gh -- "deliveries" --> hook
    api -- "starts" --> box
    box -- "run API, /mcp" --> api
    api --> db
    auth --> db
    hook -- "queue" --> db
```

Walkers call GitHub with a short-lived installation token minted per request;
the webhook receiver only queues, and each workspace applies its own queue.

| You want to | Start here |
| --- | --- |
| Run the app on your machine | [Install exojac](get-started/install-jac.md), then [Run locally](get-started/run-locally.md) |
| Turn on Google or GitHub sign-in | [Single sign-on](get-started/sso.md) |
| Connect a GitHub App | [Connect GitHub](get-started/github-app.md) |
| Build against the API | [API overview](api/index.md) |
| Learn the stored graph | [Data graph](concepts/data-graph.md) |
| Ship a build | [Deploy](deploy/index.md) |
| Change the code | [Contributing](contributing/index.md) and [Jac gotchas](contributing/jac-gotchas.md) |
