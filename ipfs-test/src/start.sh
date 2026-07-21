#!/bin/sh
set -eu

: "${MY_IP:?MY_IP is required}"
: "${GATEWAY_IP:?GATEWAY_IP is required}"

NETWORK_INTERFACE="${NETWORK_INTERFACE:-eth1}"
NETWORK_PREFIX_LENGTH="${NETWORK_PREFIX_LENGTH:-24}"
NETWORK_WAIT_SECONDS="${NETWORK_WAIT_SECONDS:-30}"
PRIVATE_ROUTES="${PRIVATE_ROUTES:-192.168.0.0/16 10.0.10.0/24}"
DISABLE_ETH0="${DISABLE_ETH0:-false}"
IPFS_SWARM_ADDRESSES="${IPFS_SWARM_ADDRESSES:-[\"/ip4/0.0.0.0/tcp/4001\",\"/ip4/0.0.0.0/udp/4001/quic-v1\",\"/ip4/0.0.0.0/udp/4001/quic-v1/webtransport\"]}"
IPFS_API_ADDRESS="${IPFS_API_ADDRESS:-/ip4/127.0.0.1/tcp/5001}"
IPFS_GATEWAY_ADDRESS="${IPFS_GATEWAY_ADDRESS:-/ip4/127.0.0.1/tcp/8080}"

waited=0
until ip link show "${NETWORK_INTERFACE}" >/dev/null 2>&1; do
  if [ "${waited}" -ge "${NETWORK_WAIT_SECONDS}" ]; then
    echo "network interface ${NETWORK_INTERFACE} was not available after ${NETWORK_WAIT_SECONDS}s" >&2
    exit 1
  fi
  sleep 1
  waited=$((waited + 1))
done

ip link set "${NETWORK_INTERFACE}" up
ip addr replace "${MY_IP}/${NETWORK_PREFIX_LENGTH}" dev "${NETWORK_INTERFACE}"

# Word splitting is intentional: PRIVATE_ROUTES is a space-separated CIDR list.
# shellcheck disable=SC2086
for route in ${PRIVATE_ROUTES}; do
  ip route replace "${route}" via "${GATEWAY_IP}" dev "${NETWORK_INTERFACE}"
done

ip route replace default via "${GATEWAY_IP}" dev "${NETWORK_INTERFACE}"

if [ "${DISABLE_ETH0}" = "true" ] && [ "${NETWORK_INTERFACE}" != "eth0" ]; then
  ip link set eth0 down
fi

mkdir -p "${IPFS_PATH}"
chown -R ipfs:ipfs "${IPFS_PATH}"

run_as_ipfs() {
  setpriv --reuid=ipfs --regid=ipfs --init-groups -- "$@"
}

if [ ! -s "${IPFS_PATH}/config" ]; then
  run_as_ipfs ipfs init --profile=server
fi

run_as_ipfs ipfs config --json Addresses.Swarm "${IPFS_SWARM_ADDRESSES}"
run_as_ipfs ipfs config Addresses.API "${IPFS_API_ADDRESS}"
run_as_ipfs ipfs config Addresses.Gateway "${IPFS_GATEWAY_ADDRESS}"
run_as_ipfs ipfs bootstrap rm --all

exec setpriv --reuid=ipfs --regid=ipfs --init-groups -- \
  ipfs daemon --migrate=true --agent-version-suffix=docker
