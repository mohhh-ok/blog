---
title: "M2のcompose.ymlをM1で動かした話"
emoji: "🐳"
type: "tech"
topics: ["docker", "macos", "colima", "ssh"]
published: true
---

Mac Mini M2 に置いた `compose.yml` を、別の Mac Mini M1 の Docker で動かせました。使ったのは、Docker の操作先を切り替える context という機能です。途中で `command not found: docker` が出ましたが、M1 側の PATH の設定で解決しました。

## 構成と動機

- 普段使い: Mac Mini M2 (24GB)
- アシスト: Mac Mini M1 (8GB)

M2 でモノレポの Next.js 開発をしていると、すぐにメモリが枯渇してしまいます。そうなると気になるのが、SSD への大量書き込みによる寿命劣化です。速度的には、SSD なのでそれほど問題はありません。夢は Mac Studio ですが、メモリ高騰のこのご時世、厳しいものがあります。そこで、以前使っていた M1 を引っ張り出してきました。

Docker を M1 で動かし、M2 から呼び出します。サービスの接続先は `localhost` から `xxx.local` に変わります。作業は基本的に Claude Code 頼みです。

![M2のcompose.ymlをM1のDockerで動かす構成図](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/06-01-docker-m1-remote-context.svg)

## M1の準備

M1 に要るのは、M2 から SSH でつながることと、Docker が動いていることの 2 つです。

### SSH接続

ここが一番の山場でした。

1. M1 にモニター・キーボード・マウスをつなぎ、真っ先に macOS をアップデートしました。ずっと使っておらず、脆弱性の宝庫のはずだからです。
2. M1 に Claude Code をインストールし、ログインしました。
3. M2 から接続できるように、M1 の Claude Code にお願いしました。M2 の公開鍵を要求されたので、Mac のメモ経由で送りました。モニターは幸い 2 つありましたが、キーボードとマウスは泣く泣く往復させました。
4. `ssh m1` だけでつながるように、M2 の SSH の config を書きました（AI が）。接続先は IP アドレスではなく、ホスト名で指定しています。M1 のホスト名は `Mac-mini-m1.local` に変更しました。

私は Wi-Fi でつないでいます。ルーターが自分専用なので問題ありませんが、共用ルーターの場合は、セキュリティを考えて有線が良いと思います。

### Dockerの導入

ここからは、M2 の Claude Code から SSH で M1 を操作できます。

まず、古いアプリケーションやデータを掃除してもらいました。Xcode も M1 には不要なので削除し、最終的にボリュームの使用率は 24% 程度になりました。続いて `brew` などもアップデートしました。壊しても良い環境の整理は、脳汁がたくさん出ました。

Docker を動かすためには、Colima をインストールしました。Docker Desktop の代わりになるソフトで、私は CLI しか使わないため、これを採用しました。`colima start` で起動しておきます。

## 操作先の切り替え

Docker の context を使うと、M2 で打った Docker のコマンドを、SSH の向こう側にある M1 の Docker で実行できます（AI に教えてもらいました）。`compose.yml` を M1 に移す必要はありません。先ほどの `ssh m1` でつながる設定が前提です。

```sh
docker context create m1 --docker host=ssh://m1
docker --context m1 ps      # ← 向こうのコンテナ一覧が出る
```

### PATHのエラー

最初は `command not found: docker` で失敗しました。SSH 越しにコマンドだけを実行すると、対話用のシェルにならず、Homebrew の `/opt/homebrew/bin` が PATH に乗らないのが原因です。

同じエラーが出たら、M1 の `~/.zshenv` に下記を追加します。対話用でないシェルでも、Homebrew の PATH が乗るようになります。

```sh
# M1 の ~/.zshenv（新規作成）
if [[ ":$PATH:" != *":/opt/homebrew/bin:"* ]]; then
  export PATH="/opt/homebrew/bin:$PATH"
fi
```

```sh
# 確認
ssh m1 'docker --version'   # Docker version 29.5.2 → PATH 通った
docker --context m1 ps      # OK
```

### エイリアス

普段使い用に、M2 の `~/.zshrc` に下記を追加しました。

```sh
alias dockerm1='docker --context m1'
```

これで、下記のように使えます。便利ですね。

```sh
dockerm1 compose up -d
```

## 起動の確認

`compose.yml` を M2 に置いたまま、コンテナを M1 で動かせました。

```yaml
# 手元の docker-compose.yml
services:
  web:
    image: nginx:latest
    ports:
      - "8081:80"
  redis:
    image: redis:alpine
    command: ["redis-server", "--save", "", "--appendonly", "no"]
```

```sh
dockerm1 compose -f ./docker-compose.yml up -d
dockerm1 compose ps
# コンテナの中身を覗くと VM の Linux:
dockerm1 exec <web-container> uname -a   # aarch64 GNU/Linux
```

手元の `compose.yml` を使うときの注意点は、次の 2 つです（AI 様より）。

- **bind mount（`./foo:/bar`）は、そのままでは手元のファイルが見えません。** パスは、コンテナを動かす側のファイルシステムを基準に解決されます。ローカルファイルをマウントしたいなら、named volume にするか、事前に動かす側へ転送します。
- **`build:` はそのまま動きます。** ビルドに使うファイルは、手元から tar で送られます。

## サービスへのアクセス

M2 からは、`http://localhost:8080` の代わりに `http://xxx.local:8080` のようなホスト名でアクセスします。同じ LAN 内なので `http://xxx.x.x.x:8080` のような IP アドレスでもつながりますが、IP アドレスは変化するため、ホスト名が無難です。

ただし、プライベートな LAN で使うことが前提です。

## .localの安全性

信頼できる LAN の中で使うのが無難です。以下は AI 様の説明です。

### 同名ホストの扱い

`.local` は、RFC 6762（mDNS）で予約された名前です。mDNS は、同じ LAN の機器に直接名前を尋ねるしくみで、**通常の DNS には一切問い合わせません**。

- 応答できるのは同じ LAN にいる機器だけなので、インターネット上の同名ホストに誤ってつながることはありません。
- 同じ LAN の中で名前が衝突した場合は、後発の名前が `...-2.local` に自動で変わります。

### なりすましの危険

mDNS には認証が無く、信頼できない LAN では応答を詐称される余地があります。影響は接続の方法で変わります。

- **SSH と docker context は安全側です。** known_hosts に記録したホスト鍵と照合するので、詐称先に当たると鍵が一致せず、つながりません。
- **素の HTTP や暗号化していない DB 接続は無防備です。** TLS 等が無いと、詐称先につながる余地があります。
- **IP アドレスの直接指定にも落とし穴があります。** M1 のようなサーバー側がオフラインの隙に、DHCP がその IP アドレスを別の端末へ割り当てると、別のマシンに当たることがあります。同じ相手につながり続けやすいのは、ホスト名のほうです。

## 感想

ローカルの `compose.yml` を別マシンの Docker に渡せるのかと、目から鱗でした。AI 様のおかげで、全体を通してすんなりと実現できました。
