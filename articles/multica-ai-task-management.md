---
title: "MulticaでAIタスク管理をしてみた（GCEランタイム構築まで）"
emoji: "🤝"
type: "tech"
topics: ["ai", "claudecode", "googlecloud", "gce", "aiエージェント"]
published: true
---

AIエージェントにissueを割り当てて作業させる「Multica」を、クラウド版とMacのCLIで試しました。ローカルのClaude Codeはissueどおりに動きましたが、初期ディレクトリの外にも移動できました。便利な反面、メインマシンで動かすのはお勧めしません。

## 結論

- **避けたい使い方**: 秘密情報のあるマシンでの実行です。チーム運用でのローカル実行が最も危険です。
- **問題ないかもしれない使い方**: 個人プロジェクトで、かつ別PCで動かす場合です。クラウドVMやコンテナに分ける方法もあります。

とても便利だと思って試しましたが、私が使うにはまだ勇気がいりそうです。実店舗をAIに運営させるような、実験的なプロジェクトにはマッチしそうです。

## Multicaの機能

Multicaは、issueなどのタスクボードを人間とAIエージェントが共同で管理・消化するツールです。

https://github.com/multica-ai/multica

- **Agents as Teammates**: エージェントをチームメイトのようにアサインできます。エージェントはプロフィールを持ってボードに登場し、コメントの投稿、issueの作成、作業を妨げている問題の報告を自分から行います。
- **Autonomous Execution**: タスクの登録・引き受け・開始・完了・失敗までを管理し、進捗をWebSocketでリアルタイムに表示します。
- **Reusable Skills**: 一度実装した解決策を、再利用できる手順（Skill）としてチーム全体に蓄積します。Skillは自動で更新され、一度完了したタスクは次回からスムーズに消化できます。対象はデプロイ・マイグレーション・コードレビューなどです。
- **Unified Runtimes**: ローカルとクラウドの実行環境（ランタイム）を1つのダッシュボードで管理します。使えるCLIを自動検出し、リアルタイムでモニタリングできます。
- **Multi-Workspace**: チームごとにワークスペースを分けられます。エージェント・issue・設定はワークスペースごとに独立しています。

## Claude Managed Agentsとの比較

MulticaはClaude Managed Agentsと非常に似た特徴も持っています。

|                          | Claude Managed Agents | Multica                       |
| ------------------------ | --------------------- | ----------------------------- |
| エージェントの定義・再利用       | ○                     | ○ (Skills)                    |
| 長時間タスクの実行           | ○ (Anthropicクラウド)    | ○ (ローカルデーモン)              |
| セッション管理               | ○                     | ○                             |
| 複数モデル対応               | Claudeのみ             | Claude/Codex/Gemini など       |
| 実行場所                   | Anthropic のクラウド     | あなたのマシン or 自前サーバー    |
| チームコラボUI (issue board) | ×                     | ○                             |

## 環境構築

Windowsでも使え、セルフホストも可能です。ここではmacOSのCLIとクラウド版を使います。

```sh
brew install multica-ai/tap/multica
multica setup
```

ログインします。

```sh
multica login
```

ランタイムを起動します。

```sh
multica daemon start
```

これで、エージェントを動かす常駐プログラム（daemon）がバックグラウンドで起動しました。ポーリングで通信する軽いGoバイナリで、用途によりますが、基本的には動かしっぱなしで良いそうです。

止める時は以下のコマンドを打ちます。

```sh
multica daemon stop
```

## issueの実行手順

デスクトップアプリもありますが、Electronなのでメモリが気になる私はWeb UIを使いました。

### ランタイムの確認

daemonを起動すると、ランタイムが自動で登録されます。インストール状況を見て登録してくれるようで、私の場合はCursor、Claude Code、Codexが並びました。daemonを止めても残っていたため、デバイスごとに残しているようです。

### エージェントの作成

自分のマシンのClaude Codeを「Local Claude Code」として登録しました。公開範囲はTeammateとPrivateから選べるため、チームで使う場合の選択肢が広がります。

作成後、以下の情報も登録できます。

- **Instructions**: システムプロンプト
- **Custom Env**: CLIに渡す環境変数（`ANTHROPIC_API_KEY`, `ANTHROPIC_BASE_URL`, `CLAUDE_CODE_USE_BEDROCK` など）
- **Custom Args**: CLI起動時の追加引数（`--model`, `--thinking` など）
- **Skills**: ワークスペースのSkill

### issueの作成

issueには以下のステータスがあります。

- Backlog: 蓄積
- Todo: 実行待ち
- In Progress: 実行中
- In Review: レビュー待ち
- Done: 完了

担当者（Assignee）にLocal Claude Codeを指定し、以下のissueを作成しました。

```sh
Say hello
```

すぐにClaude Codeがissueのステータスを変更しました。しばらく経って「hello」と返事があり、issueはIn Reviewに移りました。

## ローカルでの実行範囲

ローカルのClaude Codeは、初期ディレクトリの外でも作業できました。

まず実行場所を調べるため、現在のディレクトリを表示する`pwd`を使ったissueを投げました。

```
Show me pwd
```

結果は以下の通りです。

```
/Users/masaaki/multica_workspaces/10ecbf59-dd7a-4068-b94a-a0c1d23fea30/e427aa83/workdir
```

このディレクトリは、エージェントとissueの組み合わせごとに別になるそうです。

次に、他のディレクトリも読めるかを試しました。

```
Move to User Directory. And show me pwd.
```

結果は以下の通りです。

```
Moved to user directory. pwd output: /Users/masaaki

Note: Shell state (including cwd) does not persist between commands in this environment, so the working directory was reset back to the workdir after the command.
```

初期ディレクトリからユーザーディレクトリに移動できています。結果にはClaude Codeの注記（Note）も出ています。コマンドを一行で実行したためのようですが、実用上は問題ないかと思います。

## セキュリティリスク

初期ディレクトリの外で作業できることは、セキュリティリスクにもなり得ます。AIが暴走すると、ローカルデータが消えることも考えられます。最も恐ろしいのは、ローカルにある秘密情報を使って、GitHubリポジトリなどを破壊されることです。

**ローカル運用はお勧めしません。**

保護のレベルは、使うCLIによっても変わります。

- **Claude Code**: ファイルシステムサンドボックスなし（OS権限に依存）
- **Codex**: バージョン依存の独自サンドボックスあり（Multica公式ドキュメントでも言及されている）
- **Cursor Agent / Gemini など**: 各CLIの実装次第

## 安全に動かす方法

Multicaは「サーバー（issueボード）」と「daemon（エージェントの実行環境）」が分かれています。危険なのは後者なので、daemonをメインマシン以外で動かします。

![Multicaのアーキテクチャとランタイム隔離](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/04-27-multica-runtime-isolation.svg)

| 選択肢                              | 隔離度 | 手間 | コメント                                                |
| ----------------------------------- | ------ | ---- | ------------------------------------------------------- |
| 自分のメインMac                     | 最低   | 0    | 秘密情報すべてに到達できる              |
| 専用ユーザー（同マシン）            | 低     | 小   | macOSの別ユーザーでdaemon起動。ホームディレクトリを分離 |
| Docker / コンテナ                   | 中     | 中   | daemon＋CLIをコンテナ化。ホストのファイルはマウント分のみ       |
| 専用マシン（古いMac miniなど）      | 高     | 中   | ハードウェア隔離。秘密情報を一切置かない                |
| クラウドVM（EC2 / Hetzner など）    | 高     | 中   | Linux VMにdaemonを入れる。壊れても再作成可能            |
| Kubernetes (agent-sandbox)          | 最高   | 大   | Kubernetesの実行単位（Pod）ごとに完全隔離。チーム運用向け |

当面の解決方法は次の通りです。

- HetznerやVultrで月数百円のLinux VMを借り、そこで`multica daemon start`を実行する。鍵類は一切置かず、PRだけ作らせて、マージは人間がGitHubで行う
- Docker / KubernetesでdaemonとCLIをコンテナ化し、マウントするボリュームを限定する
- issueに書く内容は、そのVMで実行されて良いことだと割り切る

## 用途の例

### 個人での利用

完全に自分専用なら最もシンプルです。好きなディレクトリを指定して、そこで様々なタスクを実行できます。

### チームでの運用

チームでは個人利用と違い、作業のたびにワーキングディレクトリへデータを持ってくる必要があります。たとえば、毎回git cloneしてコードを修正し、PRを出す使い方が想定されます。

**チーム運用でローカル実行するのは最も危険です。**

### 役割ごとの分担

公式やレビュー記事でよく挙げられているのが、役割を分けた複数のエージェントを同時に走らせる構成です。たとえば「Frontend Agent」「Backend Agent」「Security Agent」「QA Agent」を別々のInstructions・Skillで作り、issueのラベルやAssigneeで振り分けます。1人で開発していても、担当を分けるだけでSkillが混ざらず、精度が安定します。

### 後回しにしがちな作業

リファクタリング、依存ライブラリの一括アップデート、テスト追加、ドキュメント整備などをissueに溜めておき、空き時間にまとめてアサインします。人が触らない夜間や週末にAIが進めてくれます。

### 定期運用（Autopilot）

Autopilotは、決まった時刻などをきっかけにissueを自動で作成・アサインする機能です。以下のような運用に使えます。

- 毎朝、未対応issueを集めて優先度などを仕分ける
- 毎週月曜、依存パッケージの脆弱性チェックとPR作成
- PRが立つたびに別のエージェントが自動レビュー
- 定時バックアップ・ヘルスチェック・レポート生成

### ナレッジの蓄積

タスクをこなすほどSkillが増えていきます。属人化しがちな「デプロイ手順」「マイグレーションのお作法」「障害対応の手順書」などを教え込むと、チーム全体の共有資産になります。新メンバーが入ったときも、エージェントが同じSkillで動くため、立ち上がりが早くなります。

## GCEにランタイムを構築する

AIエージェントをローカルマシンで動かすと、暴走した時が怖いです。そこで、Google Cloudの仮想マシン（GCE、Compute Engine）をMulticaの実行場所（ランタイム）にしてみました。MulticaからReactページを作らせ、配信するところまでできました。

### GCEに分けた効果

- **ローカルマシンへの影響**: 実行場所をGCEに分けることで、ローカルで動かすより安全に使えました。これならチーム運用にも耐えられそうです。
- **APIキーの危険**: GCEに分けても残ります。GitHubなどと連携するなら、渡すキーに注意が必要です。

### GCEの構成

ひとまず無料枠で試しました。

- name: claude-code-runtime
- machine-type: e2-micro
- region/zone: us-central1-a（無料枠中で最安定・低レイテンシ）
- image: ubuntu-2404-lts
- disk: pd-standard 30GB
- network tag: なし

Multicaの常駐プログラム（multica daemon）が外向きに通信するだけなら、外からの通信を受けるポートを開ける必要はありません。ページをホストするなら、別途開けます。

### 構築の手順

`gcloud`コマンド（Google Cloudを操作するコマンド）をインストールしておけば、あとはAIに任せて大丈夫です。このブログを読み込ませるだけでいけると思います。ログインなど、一部は手動です。

#### AIに任せる作業

- Google Cloudにプロジェクトを作成
- Compute Engineインスタンスを作成
- Swap（メモリ不足を補うディスク領域）を4GBに設定。メモリが多ければ不要
- Node.js 22 LTS インストール
- Claude Code インストール
- Multica インストール

#### 手動の作業

1. https://multica.ai の設定からAPIトークンを発行する
2. sshでCompute Engineに入る（AIがコマンドを教えてくれる）
3. `claude`を実行してログインする（ローカルでURLを開き、ターミナルにコードを貼り付ける）
4. `multica login --token`でAPIトークンを貼り付ける
5. `multica daemon start`を実行する
6. Multicaのページにランタイムが追加されるので、それを用いてAgentを作成する

#### 常時起動の設定

常に起動させておきたいので、AIに次のように投げておくとベターです。

```
GCEでMulticaをsystemdのサービスとして登録。envは自由に設定できるように
```

### Reactページの配信

動作を試すため、Multicaから世界時計を作らせました。色々考えて、ひとまず失敗しなさそうな、ブラウザ側だけで動くページを選びました。

#### ポートの開放

ページを公開するには、80/443ポートを開ける必要があります。ローカルのAIに次のように投げます。

```
先ほど作ったGCEの80,443ポートを開いて
```

#### 権限の設定

VM（仮想マシン）内なので、Claude Codeに全権限を渡します。ローカルのAIに指示します。

```
Claude Codeのsettings.json に defaultMode: "bypassPermissions"を追加して。
```

これでClaude CodeがVM内で無双状態となります。APIキーなどを渡す時は十分気をつけてください。

#### タスクの依頼と結果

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

### 残る危険と対策

GitHubなど色々なサービスと連携することになると思うので、APIキーの危険性はまだあります。特に今回は権限の確認（Permission）を迂回しているため、AIの暴走に気づけません。そこはトレードオフになりそうです。

対策として、こうした用途のためにGitHubの別アカウントを作るのも手かもしれません。別サービスも同様です。Slack Bot程度なら、別アカウントにしなくても問題ないと思います。
