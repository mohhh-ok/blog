---
title: 【AI】ClaudeCodeの並列実行PlanModeでタスク管理させる
pubDate: 2026-03-03
categories: ["AI"]
---

こんにちは、フリーランスエンジニアのmohです。

Claude Codeを複数のウィンドウで並列に動かすと、PlanModeでは同じタスクを取り合ってしまうことがあります。そこで、タスクを管理する小さなHTTPサーバーを立て、PlanModeでも使える`curl`のGETで操作させました。これで、複数のClaude Codeがタスクを重複なく処理できるようになりました。

## タスクが重なる原因

Claude Codeを並列実行すると、開発スピードが格段に上昇します。ただ、次のような使い方をPlanModeですると、それぞれのタスクが被ってしまう可能性があります。

- タスクをとりあえずメモしておく
- それを並列で消化していく

PlanMode(実行の前に計画を立てるモード)はファイル操作ができず、どのタスクに着手したかをほかのウィンドウと共有する手段がないためです。

## 解決の仕組み

PlanModeでも`curl`のGET系は使えます。そこで、GETで呼ばれたらタスクの追加や状態の変更まで行うサーバーを立てます。

Claude CodeのWebFetch(Webページを取得する機能)はlocalhostに使用できないため、`curl`でAPIを叩かせます。

## セットアップ

1. 下のプロンプトをClaude Codeに渡して、サーバーを構築する
2. サーバーを起動する: `cd agent-task-server && pnpm start`
3. スキル(Claude Codeに手順を覚えさせるファイル)が`.claude/skills/agent-task-server/SKILL.md`に生成される
4. 別ウィンドウのClaude Codeから`/agent-task-server`で呼び出せる

私は、以下のようなプロンプトでサーバーを作り、目的を達成できました。

````md
# Claude Code マルチエージェント タスクサーバー実装

## 背景・課題
- Claude Codeで並列エージェント実行時のアトミックなタスク管理手段がない
- Taskツール（TaskCreate/TaskUpdate）はセッション内限定で永続化されない

## 解決
**WebFetchのGETリクエストに副作用を持たせる**ことで、plan modeのワーカーCCも含めた全インスタンスがタスクの読み書きをできる。

```
ワーカーCC → GET /tasks/next   （タスク取得）
ワーカーCC → GET /tasks/claim  （担当登録）
ワーカーCC → GET /tasks/done   （完了通知）
```

## アーキテクチャ
- **pull型**: ワーカーが自律的にタスクを取りに行く
- **HTTPサーバーがアトミック性を担保**

## 実装仕様
- パッケージマネージャー: pnpm
- スタック: TypeScript + Hono + Node.js + SQLite
- パッケージは最新版を使用するためinstallコマンドで入れる
- ポート: 2999

```json
"pnpm": {
  "onlyBuiltDependencies": ["better-sqlite3"]
},
```

## エンドポイント（全てGET）
```
GET /tasks          一覧取得
GET /tasks/next     次の未割当タスク取得
GET /tasks/add      タスク追加（?title=&description=）
GET /tasks/claim    担当登録（?id=&agent=）
GET /tasks/done     完了マーク（?id=）
GET /tasks/reset    pendingに戻す（?id=）
GET /tasks/status   進捗サマリー
```

## 作成場所
`./agent-task-server/`

## 設定ファイル

以下の設定ファイルを保存

./agent-task-server/config.json
```json
{ port: 2999 }
```

## SKILLファイル

以下のSKILLファイルを保存し、ユーザーの利便性に役立てる。保存箇所はプロジェクトディレクトリを起点とする。

./.claude/skills/agent-task-server/SKILL.md
```md
---
name: agent-task-server
description: >
  Use this skill when operating as a worker agent that needs to autonomously
  pick up tasks, claim ownership, and report completion via the agent task server
  running at http://localhost:2999. Triggered automatically when working in
  multi-agent mode, or when phrases like "次のタスクを取る", "タスクを担当する",
  "タスクを完了にする", "pull next task", "claim task", "mark done",
  "task server", "マルチエージェント作業" appear.
---

Claude Code用のタスク管理サーバー。GETで操作するためplan mode中も使用可能。curl使用。

1. 基本ワークフロー（必ず順守）
GET /tasks/next          → 次の pending タスク確認
GET /tasks/claim?id=&agent=  → 自分の名前で担当登録（失敗=競合→再度 next へ）
（作業実施）
GET /tasks/done?id=      → 完了マーク

2. agent 名の付け方: オーケストレーターなしの純粋 pull 型。ワーカーは作業開始時に
worker-{ランダム6文字} 形式のIDを自己生成し、セッション中一貫して使う

3. 競合時の処理: claim が {"error": "already claimed"} を返したら、再び /tasks/next を叩く

4. 作業前の確認: /tasks/status でサマリーを確認してから開始

## エンドポイント（全てGET）
GET /tasks          一覧取得
GET /tasks/next     次の未割当タスク取得
GET /tasks/add      タスク追加（?title=&description=）
GET /tasks/claim    担当登録（?id=&agent=）
GET /tasks/done     完了マーク（?id=）
GET /tasks/reset    pendingに戻す（?id=）
GET /tasks/status   進捗サマリー
```
````

## 使い方

PlanModeでも使えます。タスクは次のように追加します。

```
/agent-task-server タスクXXを追加して
/agent-task-server タスクYYを追加して
/agent-task-server タスクZZを追加して
```

実行するには、下記のように単に呼び出せばOKです。

```
/agent-task-server
```

並列で消化するには、複数のClaude Codeウィンドウを開き、それぞれで`/agent-task-server`を実行します。各ウィンドウのClaude Codeが、`/tasks/next` → `/tasks/claim` → `/tasks/done`の順でタスクを消化していきます。

HTTPサーバーは、タスクの確保の途中にほかの要求を割り込ませない(アトミック性)ため、同じタスクを2つのClaude Codeが取り合うことがなくなります。

## ほかの並列実行の方法

並列実行にはほかの方法もありますが、それぞれ次の手間があります。

- **worktree**(Gitの作業ディレクトリを分ける機能): ローカルのnodeモジュールや設定ファイルが引き継がれず、環境構築が必要になるケースがある
- **tmux**(端末を複数の画面に分けるツール): UI自体が使いにくく、複数のClaude Codeの管理が煩雑になりがち
