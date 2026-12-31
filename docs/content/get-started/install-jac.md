# Install exojac

flowline is written entirely in [Jac](https://www.jaseci.org/): the graph
model, the walker API and the React client. It is built with **exojac**, the
Jac compiler and toolchain. exojac ships as a single native binary with its own
CPython and Node, so there is no Python, pip or Node to set up first.
{ .fl-lede }

## Install the release CI uses

`jac.toml` says the oldest release the project builds with:

```toml title="jac.toml"
[project]
exojac = "{{ jac_version }}"
```

CI installs one exact release, named by `EXOJAC_VERSION` in
`.github/workflows/ci.yml`. Install the same one:

```bash
curl -fsSL https://github.com/exojac/exojac/releases/download/v0.8.8/install.sh \
  | bash -s -- --version 0.8.8
```

The binary lands in `~/.local/bin/exojac`. Make sure that directory is on your
`PATH`, then confirm:

```console
$ exojac --version
```

!!! warning "Format with the release CI installs"

    The formatter's output is the release's. CI runs `exojac fmt --check .`
    with the release in `.github/workflows/ci.yml`, so a newer `exojac` on
    your `PATH` can produce formatting that CI rejects. If you keep several
    binaries around, check which one runs with `which -a exojac`.

Take the installer from that release, as above. exojac was called neojac until
0.8.5 (27 December 2026). The app built with neojac 0.6.13 until 29 December
2026, and a release from before the rename installs `neojac`, which no longer
builds it.

## The documentation ships with the compiler

Jac's syntax looks like Python and JSX but is neither. The `exojac` binary
carries the documentation for its own release, so read it before writing
`.jac`:

```bash
exojac docs                    # the map: every section and its pages
exojac docs start/primer       # the language in one page
exojac docs search walker      # find pages by text
exojac docs E1308              # what a diagnostic code means
exojac skills                  # playbooks for common tasks
```

A page is named by its path (`apps/server`) or the last part of it, and a
keyword, a builtin, a `jac.toml` key or an environment variable is answered
with what defines it.

## The commands you will use

Run them from the project's root, the directory with `archwire.jac`.

| Command | What it does |
| --- | --- |
| `exojac install` | Installs the PyPI and npm packages `jac.toml` lists and records them in `jac.lock` |
| `exojac check flowline` | Checks the app's programs for errors without building: syntax, names, types and the project's rules |
| `exojac fmt --fix .` | Formats every `.jac` file and rewrites what has a fix |
| `exojac fmt --check .` | Changes nothing and lists the files that would change, the form CI enforces |
| `exojac build flowline` | Builds the app into `dist/flowline-<platform>/`: the program `flowline`, with the pages inside it, and the Python it loads beside it |
| `exojac run flowline` | Builds the app as `build` does, then runs it |
| `exojac dev flowline` | Builds it, starts it, and builds again what each edit reaches |
| `exojac browse <action>` | Drives a browser against a running app: `open`, `snapshot`, `click`, `fill`, `errors` |

flowline is one app, `flowline`, declared in `archwire.jac`: it runs the
server's space (`api`) and serves the client's (`site`).

## Moving to another release

1. Change `EXOJAC_VERSION` in `.github/workflows/ci.yml` and
   `.github/workflows/release.yml` (and `exojac` in `jac.toml` when the
   sources stop building on the release it names).
2. Install that release with the command above.
3. Run `exojac fmt --fix .` and commit the formatting diff with the change.
4. Run `exojac check flowline`, then build, start the built program and run
   the smoke gates ([Verification and CI](../contributing/verification.md)).

!!! danger "Kept data is typed by the program that wrote it"

    A node type that is renamed, moved to another module or given a field
    without a default no longer fits the data a store already holds, and the
    server then stops at start and says what does not fit. Give a new field a
    default, and never move an archetype. `exojac docs apps/data` has the
    rules.
