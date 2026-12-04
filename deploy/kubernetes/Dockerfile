# syntax=docker/dockerfile:1
# Builds Flowline for the Kubernetes place (deploy/kubernetes) and puts the
# program in an image. The context is the repository's root:
#   docker build -f deploy/kubernetes/Dockerfile -t flowline:kind .
FROM ubuntu:24.04 AS build
ARG NEOJAC_VERSION=0.5.9
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl git gzip \
    && rm -rf /var/lib/apt/lists/*
RUN curl -fsSL https://github.com/jaseci-labs/neojac/releases/latest/download/install.sh \
    | bash -s -- --version "$NEOJAC_VERSION"
ENV PATH="/root/.local/bin:${PATH}"
WORKDIR /src

# The plugins and the packages change far less often than the sources, so
# they are fetched first and their layers are reused.
COPY deploy/kubernetes/fetch-plugins.sh deploy/kubernetes/
RUN deploy/kubernetes/fetch-plugins.sh
COPY jac.toml jac.lock ./
RUN --mount=type=cache,target=/root/.cache/neojac neojac install
COPY . .

# HOST is the origin written into the link preview's image address.
ARG HOST=http://localhost:8000
RUN --mount=type=cache,target=/root/.cache/neojac \
    HOST="$HOST" neojac build flowline --place deploy/kubernetes \
    && mv dist/flowline-linux-* /opt/flowline

# A native program needs glibc, OpenSSL 3 and the system's CA certificates.
FROM ubuntu:24.04
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/*
COPY --from=build /opt/flowline /opt/flowline
USER 1000:1000
ENV JAC_FLOWLINE_LISTEN=0.0.0.0:8000 \
    JAC_FLOWLINE_DATA=/data
EXPOSE 8000
ENTRYPOINT ["/opt/flowline/flowline"]
