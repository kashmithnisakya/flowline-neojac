# GithubStep

Setup's GitHub step (#291 item 10). Connect leaves for GitHub to install the App and
comes back here (`INSTALL_BACK`, `installFromAddress`); a server with no App set up says
so and goes on. Once connected, the free repository with the most open issues is picked
first, and its open issues come in before the next step (`linkRepo`), on
the flow line's first step. A project that has one already says so.
