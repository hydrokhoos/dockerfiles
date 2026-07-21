#!/bin/sh
set -eu

target="${1:-/target}"

if [ ! -f "${target}" ]; then
  echo "target is not a regular file: ${target}" >&2
  exit 1
fi

if [ ! -s "${IPFS_PATH}/config" ]; then
  ipfs init --profile=server --empty-repo >/dev/null 2>&1
fi

exec ipfs add \
  --only-hash \
  --cid-version=1 \
  --raw-leaves=true \
  --chunker=size-262144 \
  --trickle=false \
  --quiet \
  "${target}"
