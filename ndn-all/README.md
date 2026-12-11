# ndn-all
This Docker image includes some NDN software.

https://hub.docker.com/r/hydrokhoos/ndn-all

## Contents
- [python-ndn](https://github.com/named-data/python-ndn)
- [ndn-cxx](https://github.com/named-data/ndn-cxx)
- [NFD](https://github.com/named-data/NFD)
- [PSync library](https://github.com/named-data/PSync)
- [ndn-tools](https://github.com/named-data/ndn-tools)
- [NLSR](https://github.com/named-data/NLSR)
- [ndn-svs](https://github.com/named-data/ndn-svs)

## Usage
```bash
docker pull hydrokhoos/ndn-all:nfd24.07-r1
```

The `nfd24.07-r1` release uses NFD 24.07 and ndn-cxx 0.9.0 on Linux amd64 and arm64. Its multi-platform digest is `sha256:22a6cf71aba4deac88305f36627f566590e25e72efb46186e61a735de47aee1c`.

The previous image remains available as `hydrokhoos/ndn-all:202604291515@sha256:6b64d05e5e2e2440453235b7045746120599b4a11b1290d7b3d24d95c0dc581f`.

## Development snapshot (2026-12-12)

The snapshot uses Ubuntu 24.04 LTS and pins each NDN project's default branch to a commit. This includes the development versions of NFD, ndn-cxx, NLSR, PSync, python-ndn, ndn-svs and ndn-tools. ndn-traffic-generator already used its newest upstream commit. Ubuntu packages and Python dependencies are resolved at build time. To build from the repository root:

```bash
docker build --pull -f ndn-all/Dockerfile.ndnget -t ndn-all:dev-20261212 .
```

The newer python-ndn application API and NLSR Name LSA format may require changes in existing experiments. Use matching NLSR versions across routers. The snapshot includes ndn-svs with SVS v3 support. For experiments that need the old APIs, use the published r1 digest above.

With NFD running and a route to the producer, use separate producer and consumer terminals:

```bash
ndnserve /lab/file < input.bin
ndnget /lab/file > received.bin
```

ndn-tools also installs compatibility links for `ndnputchunks` and `ndncatchunks`.
