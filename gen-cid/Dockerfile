# syntax=docker/dockerfile:1.7

FROM ipfs/kubo:v0.39.0@sha256:41ad6d8c6ecaa3ba163d808a59679fa63cc44b50547179cef391d27a028d005e

COPY --chmod=0755 gen-cid/src/gen-cid.sh /usr/local/bin/gen-cid

ENV IPFS_PATH=/tmp/ipfs

RUN mkdir -p "${IPFS_PATH}" \
  && chown ipfs:users "${IPFS_PATH}"

USER ipfs

ENTRYPOINT ["/sbin/tini", "--", "/usr/local/bin/gen-cid"]
CMD ["/target"]
