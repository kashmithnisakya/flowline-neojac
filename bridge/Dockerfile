# A sandbox for one coding run: the bridge as one user, the coding agent as another.
#   neojac build bridge --target linux-x86_64     (linux-aarch64 on an ARM machine)
#   docker build -t flowline-bridge -f bridge/Dockerfile dist
ARG TARGETARCH
FROM scratch AS program-amd64
COPY bridge-linux-x86_64 /bridge
FROM scratch AS program-arm64
COPY bridge-linux-aarch64 /bridge
FROM program-${TARGETARCH} AS program

# The base by digest, so every machine builds the same one. A new base is a new digest here.
FROM node:22-bookworm-slim@sha256:c88745c2d38bc82ba20d2bdfdb18423b1d2b8968dbcfc6dbae140044ed14b31e
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates git \
    && rm -rf /var/lib/apt/lists/*
# The coding agents of ACP_AGENTS, each pinned to the version it was tried with.
RUN npm install -g --no-fund --no-audit \
        @agentclientprotocol/claude-agent-acp@0.117.1 \
        @agentclientprotocol/codex-acp@2.16.1 \
    && npm cache clean --force
# Codex reads this for every session, and the agent's user can't write it. "untrusted" keeps a
# repository's own .codex settings, hooks and rules off, as `settingSources` does for Claude.
COPY <<"SETTINGS" /etc/codex/config.toml
cli_auth_credentials_store = "ephemeral"
check_for_update_on_startup = false
web_search = "disabled"

[projects."/work"]
trust_level = "untrusted"

[history]
persistence = "none"

[analytics]
enabled = false

[feedback]
enabled = false

[features]
apps = false
hooks = false
plugins = false
SETTINGS
# The two users share /work through the group `checkout`, and nothing else.
RUN groupadd -g 10000 checkout \
    && groupadd -g 10001 bridge && useradd -m -u 10001 -g bridge -G checkout bridge \
    && groupadd -g 10002 agent && useradd -m -u 10002 -g agent -G checkout agent \
    && chmod 700 /home/bridge /home/agent \
    && install -d -m 0700 -o bridge -g bridge /run/flowline \
    && install -d -m 2770 -o bridge -g checkout /work
# No program keeps a set-user-ID or set-group-ID bit. NoNewPrivs already makes them do nothing,
# so this is a second wall.
RUN find / -xdev -perm /6000 -type f -exec chmod a-s {} +
# git refuses a checkout another user owns, and the agent works in the bridge's.
RUN git config --system --add safe.directory /work
COPY --from=program --chmod=755 /bridge /opt/flowline/bridge
ENV HOME=/home/bridge
WORKDIR /work
# The bridge keeps three capabilities and no way to gain more: it has to start the agent as the
# other user, and end it. The agent is started with none.
ENTRYPOINT ["setpriv", "--reuid", "bridge", "--regid", "bridge", "--init-groups", \
    "--inh-caps=-all,+setuid,+setgid,+kill", "--ambient-caps=-all,+setuid,+setgid,+kill", \
    "--bounding-set=-all,+setuid,+setgid,+kill", "--no-new-privs", "--"]
CMD ["/opt/flowline/bridge", "run", "/run/flowline/job.json", "/work", "agent"]
