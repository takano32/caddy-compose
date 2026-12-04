# caddy-compose

箱の前に立つ HTTPS の入口。公式の Caddy に WebDAV（[mholt/caddy-webdav](https://github.com/mholt/caddy-webdav)）を xcaddy で足したイメージを、`network_mode: host` で動かす。

```sh
cd ~/opt/caddy-compose
cp Caddyfile.example Caddyfile    # 名前を直す。Caddyfile は版管理の外
docker compose build              # Caddy を上げるときもこれで組み直す（webdav は公式の配布物に入っていない）
docker compose up -d
docker compose exec -w /etc/caddy caddy caddy reload   # Caddyfile を直したら
```

- 版管理の外：`Caddyfile`、`data/`（証明書と秘密鍵。消すと取り直し）、`config/`。
- `network_mode: host` なのは、外からの 80/443 を箱の iptables の INPUT に素直に通すため（Docker の公開ポートは FORWARD を通る）。
  ファイアウォールの開け閉めは nilkani06 の `skills/ops/firewall/`。
- 中から 127.0.0.1 の各サービスにそのまま `reverse_proxy` できる。
- `Caddyfile` はファイル1つを bind mount している。`sed -i` やエディタの「別名で書いてから置き換え」で直すと、
  ファイルが別物（別の inode）になり、動いているコンテナには前の中身が見えたままになる（`caddy reload` しても変わらない）。
  直すときは中身だけを上書きする（`cat 新しい中身 > Caddyfile` など）。置き換えてしまったら、
  `cp Caddyfile config/x && docker compose exec caddy caddy reload --config /config/x --adapter caddyfile && rm config/x` で読ませる。
  コンテナを起こし直すと、そのときのファイルを見に行く。
- `nilkani06.no32.tk` の `/vault`（WebDAV）と `/wiki`（Markdown を HTML で読む口）は、basic_auth を掛けて
  後段の `~/opt/obsidian-vault-compose` へ渡す（形は `Caddyfile.example`）。

## 確かめたこと（2026-11-22）

`a1-free.no32.tk` で起こし、Let's Encrypt の証明書を tls-alpn-01 で取れた（検証は外の複数の地点から 443 に来た）。
外向きのプロキシ経由で `https://a1-free.no32.tk/` が 200、`http://` は https へ 308。`caddy list-modules` に `http.handlers.webdav` がある。
