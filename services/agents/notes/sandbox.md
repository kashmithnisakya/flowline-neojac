# sandbox

Starts, stops and reports the place one coding run works in, for coding.jac.
`start_sandbox`, `stop_sandbox` and `sandbox_alive` wait on a process, so call them
from a thread of their own, never from a tick or a route.

## SANDBOX_HOSTS

"fake" runs the bridge as a local process, so a gate can run the real bridge. It
is not a sandbox: an agent's commands run as the server's own user. Never set it
where a real workspace is. "docker" runs one container a run, from the image
`bridge/Dockerfile` builds, on the Docker the server's `docker` command reaches:
the agent then shares a machine with the store, which the security review accepted
(`docs/content/concepts/sandbox-review.md`).

"sandjac" asks a [Sandjac](https://github.com/kashmithnisakya/sandjac) host for the
sandbox over HTTP, so the server needs no Docker and the sandbox can be on another machine.

## HARDENED

What both containers of a sandbox are made with. The image is never pulled by a
start, which would time out on it: build or pull it first.

## DOCKER_OLDEST

28.0.0 brought the gateway mode "isolated". An older Docker takes the option and
ignores it, and the sandbox could then reach whatever listens on the server's
machine, the database included.

## children

The fake host's running bridges by name, as their process ids: a
`ConcurrentDict`, since a `Popen` cannot be handed to another thread (E1308), and
`fake_see_out` waits on the id instead. A server that restarts forgets them:
the bridge goes on, and ends at its first sync once its token is void.

## tidying

Two stops of one sandbox come together when its run ends: the host's own, and the
tick's. Docker refuses the second while the first is under way, so one waits.

## own_address

Where a sandbox reaches this server: JAC_AUTH_ORIGIN, else the address it listens on.

## sandbox_host

The host FLOWLINE_SANDBOX names, or "" for none or a name nobody knows. With
none, no coding agent can be saved.

## sandbox_name

Made from the run and its attempt, so nothing has to store it.

## start_sandbox

Answers the sandbox's name, or "" when it could not start, with the reason in
the log and nothing left behind. A sandbox that already runs is answered again.
The job holds secrets: it travels as a file only the bridge's user can read,
never in a log line, the environment or the image.

## stop_sandbox

Safe on a name that is gone. The host also does it when the bridge exits, but a
restart of the server loses that watch, so stop the sandbox of every run that
settles.

## sandbox_alive

False also when Docker does not answer.

## bridge_command

The fake host's bridge: FLOWLINE_BRIDGE, the program `exojac build bridge` makes
for the server's own machine. Without it the fake host starts nothing.

## fake_start

The bridge gets a folder of its own and none of the server's environment, which
holds FLOWLINE_SECRETS_KEY and the database's address. What it prints is in
`bridge.log` there until the folder goes.

## fake_see_out

Ends what the bridge left running too, so a bridge starts its agent in its own
process group.

## seen_from_docker

A container's own 127.0.0.1 is not the server's. On Linux the server also has to
listen where Docker's bridge network reaches it, not on 127.0.0.1 alone.

## way_out

The three addresses a sandbox may call: Flowline, which comes first since it
alone may be private, GitHub and the agent's model provider. Empty when one is
missing, and then nothing starts. GitHub carries the digest of the job's
`repo.proxy_key` (`#<sha256>`), so only who holds the key reaches it: the bridge's
git, never the agent, which shares the sandbox's network. So does the model's address
when the job lends the agent its key, since then only the bridge's door calls it.

## told_job

Makes the sandbox's proxy key, a new one each time, into the job it is given. The fake
host has no proxy, so its jobs carry none.

## sandjac

One call to the host. `state` is "" when it did not answer or knows no such sandbox, and
`why` never holds the job.

## sandjac_spec

What `docker_steps` gives a container, as Sandjac's API says it. Isolation is `gvisor`
unless FLOWLINE_SANDJAC_ISOLATION says otherwise, and a host that gives less refuses.
Sandjac ends the sandbox after a day if this server never does.

## docker_start

Copies in the job `told_job` makes.

## docker_steps

A network with no way out and no address on the machine, a proxy on it (the same
image, as `bridge egress`), then the sandbox on that network alone. The proxy's
way out is a second network of the run's own, never Docker's default one, where
any other container on the machine could use its port. Each run has its own
networks, so two sandboxes cannot reach each other or each other's proxy. The job is copied in before the start. The capabilities are the ones the
image's entry needs to become the bridge's user and to let it start the agent as
another.
