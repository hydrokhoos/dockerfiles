#!/bin/sh
set -eu

ROOT="$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)"
TMPDIR_ROOT="$(mktemp -d)"
trap 'rm -rf "${TMPDIR_ROOT}"' EXIT HUP INT TERM

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

assert_contains() {
  grep -F -- "$2" "$1" >/dev/null || fail "missing '$2' in $1"
}

assert_not_contains() {
  if grep -F -- "$2" "$1" >/dev/null; then
    fail "unexpected '$2' in $1"
  fi
}

echo "[1/4] shell syntax"
sh -n "${ROOT}/.github/scripts/detect-images.sh"
sh -n "${ROOT}/ipfs-test/src/start.sh"
sh -n "${ROOT}/gen-cid/src/gen-cid.sh"

echo "[2/4] image change detection"
detected="$({
  printf '%s\n' 'ipfs-test/src/start.sh'
  printf '%s\n' 'ndn-all/Dockerfile'
  printf '%s\n' 'ipfs-test/README.md'
  printf '%s\n' 'gen-cid/src/gen-cid.sh'
} | "${ROOT}/.github/scripts/detect-images.sh")"
printf '%s' "${detected}" | jq -e \
  'length == 3 and (sort == ["gen-cid", "ipfs-test", "ndn-all"])' >/dev/null \
  || fail "unexpected image list: ${detected}"

all_images="$(printf '%s\n' '.github/workflows/docker-image.yml' \
  | "${ROOT}/.github/scripts/detect-images.sh")"
printf '%s' "${all_images}" | jq -e \
  'sort == ["gen-cid", "ipfs-test", "ndn-all"]' >/dev/null \
  || fail "workflow changes must rebuild all images"

empty="$(printf '%s\n' 'README.md' | "${ROOT}/.github/scripts/detect-images.sh")"
[ "${empty}" = '[]' ] || fail "unrelated files must not select an image"

echo "[3/4] ipfs-test startup"
MOCK_BIN="${TMPDIR_ROOT}/mock-bin"
MOCK_LOG="${TMPDIR_ROOT}/commands.log"
mkdir -p "${MOCK_BIN}"
: > "${MOCK_LOG}"

cat > "${MOCK_BIN}/ip" <<'EOF'
#!/bin/sh
printf 'ip %s\n' "$*" >> "${MOCK_LOG}"
exit 0
EOF

cat > "${MOCK_BIN}/chown" <<'EOF'
#!/bin/sh
printf 'chown %s\n' "$*" >> "${MOCK_LOG}"
exit 0
EOF

cat > "${MOCK_BIN}/setpriv" <<'EOF'
#!/bin/sh
while [ "$#" -gt 0 ]; do
  if [ "$1" = "--" ]; then
    shift
    break
  fi
  shift
done
exec "$@"
EOF

cat > "${MOCK_BIN}/ipfs" <<'EOF'
#!/bin/sh
printf 'ipfs %s\n' "$*" >> "${MOCK_LOG}"
case "${1:-}" in
  init)
    mkdir -p "${IPFS_PATH}"
    printf '{}\n' > "${IPFS_PATH}/config"
    ;;
  add)
    printf '%s\n' 'bafy-test-cid'
    ;;
esac
exit 0
EOF

chmod +x "${MOCK_BIN}/ip" "${MOCK_BIN}/chown" \
  "${MOCK_BIN}/setpriv" "${MOCK_BIN}/ipfs"

IPFS_PATH="${TMPDIR_ROOT}/ipfs-test-repo"
export IPFS_PATH MOCK_LOG
PATH="${MOCK_BIN}:${PATH}" \
MY_IP=10.10.0.2 \
GATEWAY_IP=10.10.0.1 \
NETWORK_INTERFACE=eth9 \
PRIVATE_ROUTES='192.168.0.0/16 10.0.10.0/24' \
DISABLE_ETH0=false \
  sh "${ROOT}/ipfs-test/src/start.sh"

assert_contains "${MOCK_LOG}" 'ip addr replace 10.10.0.2/24 dev eth9'
assert_contains "${MOCK_LOG}" 'ip route replace default via 10.10.0.1 dev eth9'
assert_contains "${MOCK_LOG}" 'ipfs init --profile=server'
assert_contains "${MOCK_LOG}" 'ipfs daemon --migrate=true --agent-version-suffix=docker'
assert_not_contains "${MOCK_LOG}" 'ip link set eth0 down'

: > "${MOCK_LOG}"
PATH="${MOCK_BIN}:${PATH}" \
MY_IP=10.10.0.2 \
GATEWAY_IP=10.10.0.1 \
NETWORK_INTERFACE=eth9 \
  sh "${ROOT}/ipfs-test/src/start.sh"
assert_not_contains "${MOCK_LOG}" 'ipfs init --profile=server'

if PATH="${MOCK_BIN}:${PATH}" GATEWAY_IP=10.10.0.1 \
  sh "${ROOT}/ipfs-test/src/start.sh" >/dev/null 2>&1; then
  fail 'ipfs-test must reject a missing MY_IP'
fi

echo "[4/4] gen-cid command"
TARGET="${TMPDIR_ROOT}/target.bin"
GEN_IPFS_PATH="${TMPDIR_ROOT}/gen-cid-repo"
printf 'test payload\n' > "${TARGET}"
: > "${MOCK_LOG}"

output="$(PATH="${MOCK_BIN}:${PATH}" IPFS_PATH="${GEN_IPFS_PATH}" \
  sh "${ROOT}/gen-cid/src/gen-cid.sh" "${TARGET}")"
[ "${output}" = 'bafy-test-cid' ] || fail "unexpected CID output: ${output}"
assert_contains "${MOCK_LOG}" 'ipfs init --profile=server --empty-repo'
assert_contains "${MOCK_LOG}" "ipfs add --only-hash --cid-version=1 --raw-leaves=true --chunker=size-262144 --trickle=false --quiet ${TARGET}"

if PATH="${MOCK_BIN}:${PATH}" IPFS_PATH="${GEN_IPFS_PATH}" \
  sh "${ROOT}/gen-cid/src/gen-cid.sh" "${TMPDIR_ROOT}/missing" >/dev/null 2>&1; then
  fail 'gen-cid must reject a missing target'
fi

echo 'All tests passed.'
