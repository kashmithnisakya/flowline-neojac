# The Flowline server: the built program and the docker client, no settings. Every value is read
# from the environment as it starts, so one image serves any deployment.
#   neojac build flowline --target linux-x86_64 -o <out>/flowline     (linux-aarch64 on ARM)
#   docker build --platform linux/amd64 -t flowline -f docker/server.Dockerfile <out>/flowline
FROM docker:29-cli AS docker

FROM ubuntu:24.04
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --uid 10001 --user-group --no-create-home --home-dir /data flowline \
    && mkdir /data \
    && chown flowline:flowline /data
# Only for a server that starts sandboxes: DOCKER_HOST names the sandbox machine's Docker.
COPY --from=docker /usr/local/bin/docker /usr/local/bin/docker
COPY . /opt/flowline/
USER 10001:10001
ENV JAC_FLOWLINE_LISTEN=0.0.0.0:8000 \
    JAC_FLOWLINE_DATA=/data
VOLUME /data
EXPOSE 8000
ENTRYPOINT ["/opt/flowline/flowline"]
