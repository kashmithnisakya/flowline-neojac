# Tenancy and security

One account is one organization, and one organization must never
see another's data. Most of that is guaranteed by how walkers run. The rest is
one rule that every mutation follows by hand.
{ .fl-lede }

## Isolation is structural

Every walker endpoint is declared `walker:prot`, so it requires a signed-in
caller's session token (an untagged walker is not served to a browser at all).
The server finds the caller's root from the token and spawns the walker **on
that root**. A traversal such as
`[root --> ...]` can only reach nodes reachable from there, so a list walker
cannot return another tenant's rows no matter how it filters. There are no
public (`:pub`) walkers.

## Resolution is not authorization

The weak spot is an id in a request body. `jobj(id)` turns a jid into
whatever it names: nothing, an edge, or a node of any type. flowline does not
treat that as permission. **Every jid-addressed mutation checks ownership
explicitly** before touching anything:

```jac title="impl/models.impl.jac"
impl owned(holder: Node, target: Node) -> bool {
    frontier: list[Node] = [target];
    for hop in range(3) {
        higher: list[Node] = [];
        for node_ in frontier {
            for owner in [node_ <--] {
                if jid(owner) == jid(holder) {
                    return True;
                }
                if is_container(owner) {
                    higher.append(owner);
                }
            }
        }
        frontier = higher;
    }
    return False;
}
```

Does this node belong to the caller's root? `owned` climbs container edges, at
most three hops (task, project, Projects box; responsibility, role, Roles
box). Typed in-edges never lead to a container, so they drop out. "My root" is
the tenant line.

Most mutations inherit the check from a **lookup base** that resolves, checks
and only then visits:

```jac title="services/tasks/tasks.jac"
walker find_task {
    has task_id: str = "";

    can locate with Root entry;
}

walker:prot DeleteTask(find_task) {
    can remove with Task entry;
}
```

```jac title="services/tasks/impl/tasks.impl.jac"
impl find_task.locate with Root entry {
    target = resolve(self.task_id);
    if isinstance(target, Task) and owned(here, target) {
        chosen: Task = target;
        visit [chosen];
    }
}
```

`DeleteTask.remove` then runs on the task itself, and never runs at all for an
id the caller does not own.

The same pattern covers `find_project` and `find_step`. A walker that takes a
second id (a target step or project) resolves and checks that one too.

!!! info "A foreign id is a silent no-op"

    An unknown, malformed or foreign id visits nothing, so the walker reports
    nothing (an empty `reports`) with HTTP 200. The response is deliberately the
    same for "does not exist" and "not yours", so ids cannot be probed.

!!! danger "`here` is not always the root"

    Inside a `Task` or `LogDay` entry ability, `here` is the task or day. The
    caller's root is `root`. Passing `here` to `owned` or a box helper there
    silently drops project links instead of raising.

## Webhooks never touch a tenant graph

GitHub's deliveries arrive with no user attached. The receiver is a route of
its own, not a walker (`github_event` in `services/github/events.jac`): it
checks `X-Hub-Signature-256` against the webhook secret itself and runs for
**no caller**, so there is no workspace root for it to reach. It does not
apply anything:

1. It looks the delivery's installation id up in the `gh_installations` index,
   which only a completed, ownership-proven connection writes.
2. It drops the App's own echoes and unsupported events.
3. It adds the delivery to the shared `gh_deliveries` queue, keyed by
   GitHub's delivery id, so a redelivery is answered `duplicate` and queued
   once.

The workspace applies its own queue later, **in its own session**
(`DrainGithubEvents`, or the start of `SyncGithub`), and only when the index
binds that installation to its root. No walker ever writes a foreign root.
[GitHub sync](github-sync.md) walks through it.

## An AI client reaches one workspace, by a token

The [MCP endpoint](../api/mcp.md) is the other route with no signed-in caller.
An AI client sends an access token instead, and the route has only the shared
root until it has found the token's workspace:

1. The token's SHA-256 digest is looked up in the shared index. The token
   itself is stored nowhere, and is shown once, to the person who made it.
2. The row names one workspace's root. Every tool is a walker spawned on that
   root, so its `Root` ability starts there and `owned()` checks every id the
   client sends against it, exactly as for a signed-in caller.
3. A `read` token is listed, and may call, only the tools that read.

Reading `root` raises in a call with no caller, so a walker an MCP tool
spawns takes its workspace from where it stands (`home_of(here)`), never from
`root`. A walker that forgot would fail closed: the call raises and nothing
it changed is kept.

A token cannot make or revoke tokens: those walkers take a signed-in session.
Revoking deletes the row, so the next call is `401`.

## A coding run reports on itself, by a token of its own

The [run API](../api/run-api.md) works the same way, with a token made for one
[coding run](coding-runs.md). The route still checks that the run is the named
workspace's own, that it is open, and that the token belongs to the bridge and not
to the coding agent. The tokens are made when the run starts. They are deleted when
it ends, and when it is started again.

The coding agent has the other token. It opens the MCP endpoint, where the agent
may read the workspace but change only the run's own task. It may not create a
task or move one, and it is shut out as soon as someone cancels the run.

A repository cannot widen what the agent in it may do. Its own agent settings
(hooks, allowed commands, tool servers, a key helper, a model) are not loaded. The
sandbox it works in reaches three addresses and holds none of the server's secrets
([Run a sandbox host](../get-started/sandbox-host.md#what-a-sandbox-is)).

### A person says yes before a change leaves the sandbox

A run on Building that changed files waits for a person before anything is pushed,
whichever coding agent made the change, and shows them the whole diff.

- The bridge commits and pushes, never the agent, after the agent has ended. The
  commit and the push run on the bridge's own copy of `.git`, with the remote address
  and the branch on the command line and every hook and helper of the repository off.
- Only the run's own `flowline/*` branch is pushed, and never forced.
- A change that holds the workspace's key or one of the run's tokens is not pushed.
- The pull request's title and body come from the task and the agent's summary, which
  the bridge has already cleaned of the key and the tokens. The pull request is
  public wherever the repository is.
- A pushed branch runs the repository's workflows before anyone reviews it. A branch
  protection rule on the base branch keeps the change out of it until a person has
  read it.

### Agents start when a person says so

Flowline sends nothing to a model provider until someone in the workspace has pressed
**Start agents**, or written to the chat, with a key of the workspace's own.

- What it means is said beside the key field: the provider bills the workspace, and
  sees the task, the code an agent reads and the changes it makes. **What is sent** lists it whole.
- A key that was saved while AI was off starts nothing by itself, an update of
  Flowline included.
- Removing the key is the way to stop. It cancels the runs that are working, and the
  sandbox that held the key is removed with each.
- No agent has a switch, so an agent runs on every step its role owns once they start.
  A run costs the workspace money, and 50 runs and 500,000 tokens a day is the most
  it can start on (the tokens are the workspace's to change).

### A skill file is words, not permission

A role's [skill file](../api/ai-agents.md#the-skill-file) says what its agent should
do. Anyone signed in to the workspace can write one, by hand or from a file, so
nothing an agent may do is decided there:

- Its tools and its access come from its role's duty. No save changes them.
- The rule for the run (to read only, or on Building to change files but nothing under
  `.git`) comes after the skill file in every prompt, and the bridge decides every ask
  by its own table whatever the file says.
- The file goes to the model provider with each run, so it is no place for a key or
  a password.

!!! warning "What this does not stop"

    The agent reads every task of its own task's project, and it reads text
    other people wrote: an issue, a file in the repository. Text that tries to
    steer it could have it copy what it read into its own task, its summary,
    or on Building a file it pushes, which a person sees in the diff first.
    The [sandbox's security review](sandbox-review.md) accepted these:

    - The model provider sees everything a run reads, and a steered Codex can
      use OpenAI's API with another account's key. Claude reaches Anthropic only
      through the bridge, on the workspace's own key.
    - Codex follows what a repository's `AGENTS.md` asks. The sandbox holds
      it, not the agent.
    - An encoded secret can be pushed. A person sees the diff before it leaves.
    - A project that runs on its own pushes and merges with nobody looking: for
      test repositories.
    - A sandbox can sign up on the server like any visitor.
    - A sandbox has no disk limit, and the switch is the whole server's.

## GitHub credentials

| Concern | How it is handled |
| --- | --- |
| Long-lived secrets | None stored in the graph. A workspace stores an installation id; each request mints a one-hour installation token from the App's private key and caches it in the program's memory only. |
| A coding run's repository token | Minted for one repository and one permission (Contents write for a run that may change files, read otherwise), never cached or stored, and handed to that run's sandbox only. The bridge gives it to git through its environment, so it is not in the checkout's `.git`, and hides it in everything it sends. It is what pushes the run's branch; the pull request is opened on the server with the installation token, which never reaches a sandbox. A run past 45 minutes is handed a fresh one through its sync. |
| Forged install callbacks | `StartGithubInstall` stores a one-shot nonce. `CompleteGithubInstall` burns it before any check, requires it to match, and expires it after 15 minutes. |
| Claiming someone else's installation | Installation ids are small integers, so completing a connection exchanges GitHub's OAuth code for the installer's user token and requires that installation to be visible to that user. The user token is then dropped. |
| Repo names in API paths | `valid_full_name` accepts exactly `owner/repo` with alphanumerics and `-_.`, so `..`, `?` or `#` cannot redirect a request. |
| The App's own writes | Closing or reopening an issue as a card crosses Done, a step's label, and a coding run's pull request come back as webhooks; the receiver drops them by sender login so none is applied twice. |

## Errors do not leak internals

An **uncaught** walker exception is answered `500` with nothing but
`<walker> failed`: the exception and the calls it passed through are printed
on the server's output and never sent. A page can explain nothing from that,
so anything that can fail outside the app's control is caught inside the
walker, logged server-side with an operator hint, and reported as an empty
result or an `{"ok": false, "error": ...}` dict:

- Every GitHub call goes through `gh_request`, which maps failures to
  `not_connected`, `network`, `rate_limited`, `unauthorized`, `forbidden`,
  `not_found`, `invalid` or `request_failed`, and never passes exception text,
  headers or raw bodies back.

## Verifying isolation

Before merging a change to walkers or `owned()`, run an API gate that signs up
**two** accounts and asserts:

- cross-account reads return nothing;
- foreign-jid `UpdateTask`, `MoveTask`, `DeleteTask`, `SaveProject`,
  `SaveFilterSet` and `DeleteFilterSet` are no-ops, and `SetBoardFilters`
  stores no foreign set;
- every list filter (`project_id`, `step_id`, `task_id`) yields
  nothing for a foreign id, and `RoadmapSnapshot` with a foreign project reads
  empty.

CI's webhook gate additionally checks that three workspaces stay isolated
through the connect, poll and delivery paths, and its MCP gate that one
workspace's access token reads and writes nothing of another's through any
tool. Its coding run gate does the same for a run's two tokens. See
[Verification and CI](../contributing/verification.md).
