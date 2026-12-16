# main

A program of its own, app `bridge` in `archwire.jac`: it shares the project with
Flowline and no module with it, opens no store, and runs inside a sandbox.
`neojac build bridge --target linux-x86_64` (or `linux-aarch64`) makes one file,
which `bridge/Dockerfile` puts in the image. A module that neojac does not have
natively (`traceback` is one) embeds CPython, and the build is a folder then: CI
refuses that.

## command

`bridge run <job file> <work folder> [<agent's user>]` is the bridge. With no
user the agent runs as the bridge's own, which only the fake host does.
`bridge egress <Flowline's host:port> <host:port>...` is the proxy, which runs in
a container of its own. Anything else answers the usage and 2.
