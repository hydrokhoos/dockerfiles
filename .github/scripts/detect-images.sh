#!/bin/sh
set -eu

images=""

add_image() {
  case " ${images} " in
    *" $1 "*) ;;
    *) images="${images} $1" ;;
  esac
}

while IFS= read -r path; do
  case "${path}" in
    ndn-all/*) add_image ndn-all ;;
    ipfs-test/*) add_image ipfs-test ;;
    gen-cid/*) add_image gen-cid ;;
    .github/workflows/docker-image.yml | .github/scripts/detect-images.sh)
      add_image ndn-all
      add_image ipfs-test
      add_image gen-cid
      ;;
  esac
done

if [ -z "${images}" ]; then
  printf '[]\n'
  exit 0
fi

# Word splitting is intentional: image names cannot contain whitespace.
# shellcheck disable=SC2086
set -- ${images}
printf '%s\n' "$@" | jq -Rsc 'split("\n")[:-1]'
