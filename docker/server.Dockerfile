# The Flowline server: the built program and the docker client, no settings. Every value is read
# from the environment as it starts, so one image serves any deployment.
#   neojac build flowline --target linux-x86_64 -o <out>/flowline     (linux-aarch64 on ARM)
#   docker build --platform linux/amd64 -t flowline -f docker/server.Dockerfile <out>/flowline
# Both bases by digest, so every machine builds the same image. A new base is a new digest here.
FROM docker:29-cli@sha256:cc8dfc3346c62e18fef4a763004e6a4a09edbe23c2796b5a531bc416fea27439 AS docker

FROM ubuntu:24.04@sha256:541f4bc68ba6724c7bbf055e3f8e9fd1be134f690a5521a22e7904249ed82f09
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
