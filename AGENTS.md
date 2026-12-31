# Working in this Jac project

This is a [Jac](https://www.jaseci.org/) project built with
[exojac](https://github.com/exojac/exojac). Jac's syntax is easily
confused with Python or JSX, and exojac is a clean break from jaclang (the
`jac` CLI): code and commands from jaclang's documentation do not apply.
Before writing or editing `.jac` files, consult the manual that ships with
the compiler.

## The manual

- `exojac docs` -- list every page; `exojac docs <page>` prints one
  (`exojac docs start/primer` is the language in one page)
- `exojac docs <word>` -- what defines a keyword, an operator, a diagnostic
  code (`E1307`), a module or a `jac.toml` key
- `exojac docs search <text>` -- the pages that mention a text
- `exojac skills` -- playbooks for common tasks; start with
  `exojac skills writing-jac` and, for the pages, `pages-and-components`

## The rules an exojac project keeps

- A source file holds declarations only: every body is in
  `impl/<module>.impl.jac` beside it, and every explanation in
  `notes/<module>.md` (`## <name>` per declaration). No comments in `.jac`
  files, and one docstring: the one a module's file opens with, which says
  what the module owns in a first paragraph of 120 characters at most.
- Imports between this project's own modules are wires in `archwire.jac`
  (`provider ++> consumer { names }`), never `import` statements.
- Never set `human_mode = true` or `kind = "fixtures"` in `jac.toml`.

## Validate your work

- `exojac check flowline` -- check the whole app (the server space and the
  site). A diagnostic's code is looked up with `exojac docs <code>`.
- `exojac check bridge` and `exojac test bridge` -- the same for the program
  that runs inside a sandbox (`bridge/`), after touching it.
- `exojac fmt --fix .` -- format and apply the fixes; CI runs
  `exojac fmt --check .`.
- `exojac build flowline` -- build the program and bundle the pages into
  `dist/`; this is what reports a page that fails to bundle.
- `dist/flowline-*/flowline` -- serve it (`JAC_FLOWLINE_LISTEN` is the
  address, default `127.0.0.1:8000`).
- `tests/smoke/` -- the gates CI runs against the served program; see
  "Verification" in `CLAUDE.md`.
- `exojac browse <action>` -- QA a running app in a browser:
  `exojac browse open http://127.0.0.1:8000`, then `snapshot` (accessibility
  tree with `@e1`-style refs), `click @e5`, `fill @e3 user@example.com`,
  `errors --clear`, `screenshot`, `close`.

## Don't work around exojac bugs: report them upstream

A core goal of Flowline is to exercise and improve Jac itself. Working
around a compiler or runtime bug hides the defect and defeats that goal.

When a reasonable Jac idiom (especially an Object-Spatial Programming
construct) fails, errors, or behaves unexpectedly:

1. First verify it is actually an exojac defect, not a misuse (check
   `exojac docs`, and `exojac skills resolving-diagnostics`).
2. If it is the language or runtime, isolate a minimal repro: the smallest
   project that shows it, the command, what was expected and what happened.
3. Report the defect with that repro and say what it blocks. Ask before
   opening an issue or a pull request on `exojac/exojac` or on a plugin's
   repository.
4. Do **not** rewrite app code to avoid the construct, and do not restore
   jaclang's meaning with a shim: where exojac means something else, port to
   what it means. If the affected work cannot go on, explain the concrete
   blocker and continue any independent work that remains possible.
