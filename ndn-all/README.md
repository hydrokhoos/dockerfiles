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

## ndnget and ndnserve

The published `nfd24.07-r1` image includes ndn-tools 24.07 (`ndncatchunks` and `ndnputchunks`). To use the newer command names, build the variant from the repository root:

```bash
docker build -f ndn-all/Dockerfile.ndnget -t ndn-all:ndnget .
```

This variant uses the same NFD and ndn-cxx as `nfd24.07-r1`, with ndn-tools pinned to [65e2bfa4](https://github.com/named-data/ndn-tools/commit/65e2bfa4ecae6062da3a55e9514e679ea34418eb). With NFD running and a route to the producer, run these commands in separate terminals:

```bash
# Producer
ndnserve /lab/file < input.bin
# Consumer
ndnget /lab/file > received.bin
```

The upstream installation also provides the older command names as symbolic links.
