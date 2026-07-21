# ipfs-test

[priv-ipfs](https://github.com/hydrokhoos/priv-ipfs)向けのKuboノードイメージです。

https://hub.docker.com/r/hydrokhoos/ipfs-test

公式Kubo `v0.39.0`のバイナリを使用し、`linux/amd64`と`linux/arm64`に対応します。ネットワーク設定後、KuboはUID/GID 10001の`ipfs`ユーザーとして起動します。

## 必須条件

- ネットワーク設定用の`NET_ADMIN` capability
- Kuboで使用する追加インターフェース（既定値は`eth1`）
- `MY_IP`と`GATEWAY_IP`環境変数

```bash
docker run --rm \
  --cap-add NET_ADMIN \
  --network your-ipfs-network \
  -e MY_IP=10.0.0.2 \
  -e GATEWAY_IP=10.0.0.1 \
  -e NETWORK_INTERFACE=eth1 \
  -v ipfs-data:/data/ipfs \
  hydrokhoos/ipfs-test:latest
```

インターフェース名はDockerのネットワーク接続順によって変わるため、実際の名前を`NETWORK_INTERFACE`に指定してください。対象インターフェースが現れるまで最大30秒待機し、設定に失敗した場合はKuboを起動せず終了します。

## 設定

| 変数 | 必須 | 既定値 | 内容 |
| --- | --- | --- | --- |
| `MY_IP` | yes | - | Kubo用インターフェースのIPv4アドレス |
| `GATEWAY_IP` | yes | - | デフォルトゲートウェイ |
| `NETWORK_INTERFACE` | no | `eth1` | 設定対象インターフェース |
| `NETWORK_PREFIX_LENGTH` | no | `24` | IPv4 prefix length |
| `NETWORK_WAIT_SECONDS` | no | `30` | インターフェース待機上限 |
| `PRIVATE_ROUTES` | no | `192.168.0.0/16 10.0.10.0/24` | gateway経由のspace-separated CIDR一覧 |
| `DISABLE_ETH0` | no | `false` | `true`なら設定後に`eth0`をdown |
| `IPFS_API_ADDRESS` | no | `/ip4/127.0.0.1/tcp/5001` | Kubo RPC API listen address |
| `IPFS_GATEWAY_ADDRESS` | no | `/ip4/127.0.0.1/tcp/8080` | Gateway listen address |
| `IPFS_SWARM_ADDRESSES` | no | 全interfaceのTCP/QUIC | JSON配列形式のSwarm addresses |

APIやGatewayを`0.0.0.0`へ公開する場合は、信頼できないネットワークからアクセスできないように制限してください。

Kuboデータは`/data/ipfs`へ保存されます。既存repositoryがある場合は再初期化せず、必要なmigrationを有効にして起動します。
