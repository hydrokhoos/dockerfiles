# ndn-all

NDN関連ソフトウェアをまとめた開発・実験用イメージです。

https://hub.docker.com/r/hydrokhoos/ndn-all

## Contents

- [python-ndn](https://github.com/named-data/python-ndn)
- [ndn-cxx](https://github.com/named-data/ndn-cxx)
- [NFD](https://github.com/named-data/NFD)
- [PSync](https://github.com/named-data/PSync)
- [ndn-tools](https://github.com/named-data/ndn-tools)
- [NLSR](https://github.com/named-data/NLSR)
- [ndn-svs](https://github.com/named-data/ndn-svs)
- [ndn-traffic-generator](https://github.com/named-data/ndn-traffic-generator)

再現可能なビルドにするため、各upstreamはDockerfile内のcommit SHAへ固定しています。更新時はすべてのコンポーネントを同時にビルドし、互換性を確認してください。

## Usage

```bash
docker pull hydrokhoos/ndn-all:latest
docker run --rm -it hydrokhoos/ndn-all:latest
```
