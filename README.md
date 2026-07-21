# dockerfiles

NDN・Kubo・CID生成に使用するmulti-architecture Dockerイメージを管理するリポジトリです。

| イメージ | 用途 | Docker Hub |
| --- | --- | --- |
| `ndn-all` | NDN関連ツール一式 | [hydrokhoos/ndn-all](https://hub.docker.com/r/hydrokhoos/ndn-all) |
| `ipfs-test` | 独自ネットワーク構成で動作するKuboノード | [hydrokhoos/ipfs-test](https://hub.docker.com/r/hydrokhoos/ipfs-test) |
| `gen-cid` | Kubo互換のUnixFS CIDv1生成 | [hydrokhoos/gen-cid](https://hub.docker.com/r/hydrokhoos/gen-cid) |

各イメージは`linux/amd64`と`linux/arm64`向けにビルドされます。詳しい実行方法は各ディレクトリのREADMEを参照してください。

## 公開ルール

- Pull Requestではビルド検証のみを行い、Docker Hubには公開しません。
- `main`へのpush、または`main`上での手動実行だけがイメージを公開します。
- 公開時は`latest`、日時タグ、完全なGit commit SHAタグを付けます。
- GitHub Actionsと主要なupstream依存はcommit SHAまたはimage digestで固定しています。

## ローカル検証

スクリプトとイメージ変更検出のテストを実行します。

```bash
make test
```

単一イメージをビルドする例：

```bash
docker buildx build \
  --platform linux/amd64,linux/arm64 \
  --file ipfs-test/Dockerfile \
  .
```
