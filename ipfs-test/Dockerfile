# syntax=docker/dockerfile:1.7

FROM ipfs/kubo:v0.39.0@sha256:41ad6d8c6ecaa3ba163d808a59679fa63cc44b50547179cef391d27a028d005e AS kubo

FROM ubuntu:24.04@sha256:4fbb8e6a8395de5a7550b33509421a2bafbc0aab6c06ba2cef9ebffbc7092d90

ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    bc \
    ca-certificates \
    iproute2 \
    iputils-ping \
    tini \
    traceroute \
    util-linux \
  && rm -rf /var/lib/apt/lists/*

RUN groupadd --gid 10001 ipfs \
  && useradd --uid 10001 --gid ipfs --create-home --home-dir /home/ipfs \
    --shell /usr/sbin/nologin ipfs \
  && mkdir -p /data/ipfs \
  && chown ipfs:ipfs /data/ipfs

COPY --from=kubo /usr/local/bin/ipfs /usr/local/bin/ipfs
COPY --chmod=0755 ipfs-test/src/start.sh /usr/local/bin/start-ipfs-test

RUN ipfs --version

ENV HOME=/home/ipfs \
    IPFS_PATH=/data/ipfs \
    XDG_CONFIG_HOME=/home/ipfs/.config

VOLUME ["/data/ipfs"]
EXPOSE 4001/tcp 4001/udp 5001/tcp 8080/tcp

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
  CMD ipfs --api=/ip4/127.0.0.1/tcp/5001 id >/dev/null || exit 1

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/start-ipfs-test"]
