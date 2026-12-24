---
title: 【開発】portlessでローカルHTTP/HTTPS環境を快適にする
pubDate: 2026-02-19
categories: ["開発"]
---

こんにちは、フリーランスエンジニアのmohです。

portlessを使い、Next.jsのアプリを `myapp.localhost` という名前のHTTPとHTTPSで開けるようにしました。hostsの編集や証明書の用意は要りません。ただし、HTTPSではブラウザに証明書の警告が出ました。

## portlessで解決できること

次のどれかに困っているなら、試す価値があります。

- **クッキーの共有**：プロジェクトごとに別のドメインを割り当てるので、クッキーが分かれます。HTTPのままでも効果があります
- **HTTPSの準備**：OAuthなどでHTTPSが必要なときも、証明書の管理やhostsの編集を手作業でせずに済みます
- **チームへの周知**：npmパッケージなので、Caddyやnginxなどのセットアップを各自に頼まずに済みます

portlessは、Vercelの開発チーム（vercel-labs）によるツールなので安心感があります。リリースからまだ日が浅いですが、記事の執筆時点でスターは1.3Kを超えています。

https://github.com/vercel-labs/portless

## インストール

ここではNext.jsで進めます。最初に試したViteはPORT環境変数の設定が要りそうだったので、公式説明にもあるNext.jsにしました。Viteでも環境変数を設定すれば大丈夫かとは思いますが、確かめていません。

```
pnpm create next-app@latest portless-test --yes
cd portless-test
pnpm i -D portless
```

## HTTPでの起動

クッキーを分けたいだけなら、HTTPで足ります。以下のコマンドで起動します。`myapp`の部分には任意の名前を指定できます。

```
pnpm portless myapp next
```

```
portless

-- myapp.localhost (auto-resolves to 127.0.0.1)
-- Proxy is running
-- Using port 4687

  -> http://myapp.localhost:1355

Running: PORT=4687 next

▲ Next.js 16.1.6 (Turbopack)
- Local:         http://localhost:4687
- Network:       http://192.168.10.119:4687
```

`myapp.localhost:1355` でアクセスできるようになります。portlessが空いているポートを自動で割り当て、プロキシ（通信の中継役）経由でアプリにつなぐので、アプリのポートを自分で決める必要はありません。

## HTTPSでの起動

OAuthなどでHTTPSが必要な場合は、先にプロキシを立ち上げます。初回だけ、起動の途中でパスワードの入力があります。

```
pnpm portless proxy start --https
```

```
Ensuring TLS certificates...
Generated local CA certificate.
Adding CA to system trust store...
CA added to system trust store. Browsers will trust portless certs.
HTTPS/2 proxy started on port 1355
```

プロキシはバックグラウンドで動くため、すぐにターミナルが戻ってきます。そのまま、通常通りportlessでアプリを起動します。

```
pnpm portless myapp next
```

```
portless

-- myapp.localhost (auto-resolves to 127.0.0.1)
-- Proxy is running
-- Using port 4113

  -> https://myapp.localhost:1355

Running: PORT=4113 next

▲ Next.js 16.1.6 (Turbopack)
- Local:         http://localhost:4113
- Network:       http://192.168.10.119:4113

✓ Starting...
✓ Ready in 339ms
```

URLが `https://` になっていれば成功です。

自己証明書の生成・管理と、システムの信頼ストア（信頼する証明書の保管場所）へのCA（証明書の発行元）の登録は、portlessが自動で行います。それでもブラウザで開くと証明書の警告が出ました。開くかどうかは、自分で判断してください。

## プロキシの停止

使い終わったら、以下のコマンドでプロキシを停止します。

```
pnpm portless proxy stop
```

## クッキーが分かれる理由

`localhost`で複数のプロジェクトを動かすと、ポートが違っても同じドメインなので、クッキーが共有されてしまいます。portlessなら `myapp.localhost`、`otherapp.localhost` のようにドメインが異なるので、クッキーは自然と分離されます。プロジェクトが増えても、hostsの編集は不要です。

## チームでの共有

`devDependencies`に入れてしまえば、チーム全員が同じ環境を使えます。システムレベルのツールの入れ方をREADMEに書いて各自インストールしてもらう必要がなく、`pnpm install`だけで済むのは大きいです。

npmパッケージとして手軽に導入できるので、とりあえず入れておいて損はなさそうです。
