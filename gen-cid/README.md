# gen-cid

ファイルからKubo互換のUnixFS CIDv1を生成するイメージです。

https://hub.docker.com/r/hydrokhoos/gen-cid

Kubo `v0.39.0`の`ipfs add --only-hash`を使用し、次のパラメータを固定しています。

- CID version: 1
- raw leaves: enabled
- chunker: fixed 262144 bytes
- DAG layout: balanced

そのため、単一blockに収まらない大きなファイルもUnixFS DAGのroot CIDを返します。

## Usage

```bash
docker pull hydrokhoos/gen-cid:latest
docker run --rm \
  -v "$(pwd)/path/to/file:/target:ro" \
  hydrokhoos/gen-cid:latest
```

任意のコンテナ内パスも指定できます。

```bash
docker run --rm \
  -v "$(pwd)/path/to/file:/input/file:ro" \
  hydrokhoos/gen-cid:latest /input/file
```
