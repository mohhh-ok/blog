---
title: 【Multica】GCEにランタイムを構築してみた
pubDate: 2026-04-28
categories: ["AI"]
---

こんにちは、フリーランスエンジニアのmohです。

AIエージェントをローカルマシンで動かすと、暴走した時が怖いです。そこで、Google Cloudの仮想マシン（GCE、Compute Engine）をMulticaの実行場所（ランタイム）にしてみました。MulticaからReactページを作らせ、配信するところまでできました。

Multicaは、AIエージェントと人間がタスクボード上で共同作業するためのツールです。以前の記事でご紹介しました。

https://mohhh-ok.github.io/blog/posts/2026/04-27-aimultica%E3%81%A7ai%E3%82%BF%E3%82%B9%E3%82%AF%E7%AE%A1%E7%90%86%E3%82%92%E3%81%97%E3%81%A6%E3%81%BF%E3%81%9F/

## 結論

- **ローカルマシンへの影響**: 実行場所をGCEに分けることで、ローカルで動かすより安全に使えました。これならチーム運用にも耐えられそうです。
- **APIキーの危険**: GCEに分けても残ります。GitHubなどと連携するなら、渡すキーに注意が必要です。

## GCEの構成

ひとまず無料枠で試しました。

- name: claude-code-runtime
- machine-type: e2-micro
- region/zone: us-central1-a（無料枠中で最安定・低レイテンシ）
- image: ubuntu-2404-lts
- disk: pd-standard 30GB
- network tag: なし

Multicaの常駐プログラム（multica daemon）が外向きに通信するだけなら、外からの通信を受けるポートを開ける必要はありません。ページをホストするなら、別途開けます。

## 構築の手順

`gcloud`コマンド（Google Cloudを操作するコマンド）をインストールしておけば、あとはAIに任せて大丈夫です。このブログを読み込ませるだけでいけると思います。ログインなど、一部は手動です。

### AIに任せる作業

- Google Cloudにプロジェクトを作成
- Compute Engineインスタンスを作成
- Swap（メモリ不足を補うディスク領域）を4GBに設定。メモリが多ければ不要
- Node.js 22 LTS インストール
- Claude Code インストール
- Multica インストール

### 手動の作業

1. https://multica.ai の設定からAPIトークンを発行する
2. sshでCompute Engineに入る（AIがコマンドを教えてくれる）
3. `claude`を実行してログインする（ローカルでURLを開き、ターミナルにコードを貼り付ける）
4. `multica login --token`でAPIトークンを貼り付ける
5. `multica daemon start`を実行する
6. Multicaのページにランタイムが追加されるので、それを用いてAgentを作成する

### 常時起動の設定

常に起動させておきたいので、AIに次のように投げておくとベターです。

```
GCEでMulticaをsystemdのサービスとして登録。envは自由に設定できるように
```

## Reactページの配信

動作を試すため、Multicaから世界時計を作らせました。色々考えて、ひとまず失敗しなさそうな、ブラウザ側だけで動くページを選びました。

### ポートの開放

ページを公開するには、80/443ポートを開ける必要があります。ローカルのAIに次のように投げます。

```
先ほど作ったGCEの80,443ポートを開いて
```

### 権限の設定

VM（仮想マシン）内なので、Claude Codeに全権限を渡します。ローカルのAIに指示します。

```
Claude Codeのsettings.json に defaultMode: "bypassPermissions"を追加して。
```

これでClaude CodeがVM内で無双状態となります。APIキーなどを渡す時は十分気をつけてください。

### タスクの依頼と結果

Multicaでissue（タスク）を投げます。assignee（割り当て先）にはGCEのAgentを指定します。

```
Vite + React + TypeScriptで世界時計を配信して。

- ディレクトリ: ~/world-watch にプロジェクト作成
- ポート: 80（外部公開）
- 配信元: ビルドした ~/world-watch/dist の中身を /var/www/html/ に rsync で配置
  （Caddyに home ディレクトリを直接読ませない）
- Caddy: apt で公式リポジトリからインストール、/etc/caddy/Caddyfile を以下に書き換え:
    :80 {
      root * /var/www/html
      encode gzip
      try_files {path} /index.html
      file_server
    }
- /var/www/html を caddy:caddy 所有・755
- sudo systemctl enable --now caddy で起動

確認:
- curl -sI http://localhost/ が 200
- 外部IPに curl して 200:
    EXT=$(curl -sH "Metadata-Flavor: Google" \
      http://metadata.google.internal/computeMetadata/v1/instance/network-interfaces/0/access-configs/0/external-ip)
    curl -sI http://$EXT/

失敗したら journalctl -u caddy で原因確認・修正。
完了時に外部URLを返答に書く。
```

無事に世界時計が配信されました。感動です。

## 残る危険と対策

GitHubなど色々なサービスと連携することになると思うので、APIキーの危険性はまだあります。特に今回は権限の確認（Permission）を迂回しているため、AIの暴走に気づけません。そこはトレードオフになりそうです。

対策として、こうした用途のためにGitHubの別アカウントを作るのも手かもしれません。別サービスも同様です。Slack Bot程度なら、別アカウントにしなくても問題ないと思います。
