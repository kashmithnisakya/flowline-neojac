# A sandbox for one coding run: the bridge as one user, the coding agent as another.
#   docker build -t flowline-bridge bridge
FROM node:22-bookworm-slim
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates git python3 \
    && rm -rf /var/lib/apt/lists/*
# The two users share /work through the group `checkout`, and nothing else.
RUN groupadd -g 10000 checkout \
    && groupadd -g 10001 bridge && useradd -m -u 10001 -g bridge -G checkout bridge \
    && groupadd -g 10002 agent && useradd -m -u 10002 -g agent -G checkout agent \
    && chmod 700 /home/bridge /home/agent \
    && install -d -m 0700 -o bridge -g bridge /run/flowline \
    && install -d -m 2770 -o bridge -g checkout /work
COPY egress.py main.py /opt/flowline/
ENV HOME=/home/bridge
WORKDIR /work
# The bridge keeps three capabilities and no way to gain more: it has to start the agent as the
# other user, and end it. The agent is started with none.
ENTRYPOINT ["setpriv", "--reuid", "bridge", "--regid", "bridge", "--init-groups", \
    "--inh-caps=-all,+setuid,+setgid,+kill", "--ambient-caps=-all,+setuid,+setgid,+kill", \
    "--bounding-set=-all,+setuid,+setgid,+kill", "--no-new-privs", "--"]
CMD ["python3", "/opt/flowline/main.py", "/run/flowline/job.json", "/work"]
