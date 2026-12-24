---
title: "Claude Code + freee-mcpで請求書作成してみた"
emoji: "🧾"
type: "tech"
topics: ["claudecode", "mcp", "freee", "ai"]
published: true
---

Claude Codeとfreee-mcpで、freeeの請求書を作成できました。ただ、最初のデータ読み込みには思ったより時間がかかりました。請求書のPDFはダウンロードできませんでした。

freee-mcpは、Claude Codeに追加して使えるfreeeのMCPサーバーです。私はフリーランスで、請求書の発行はわりと頻繁に行います。事務作業を頼める人を雇うほどの余裕はなく、確定申告も自分で行なっています。そのような状況でfreee-mcpを知り、これは使わない手はないと、普段使っているClaude Codeで早速やってみました。

![freee-mcpによる請求書作成の流れ](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/03-30-freee-mcp-invoice-flow.svg)

## できたこととできないこと

- **請求書の作成**: できました。取引先・明細・日付の質問に答えると、freeeに請求書が作成されます。
- **PDFのダウンロード**: できませんでした。取引先への自動送信なども行えないですね。

## 導入の手順

### MCPサーバーの追加

freee-mcpのリポジトリはこちらです。

https://github.com/freee/freee-mcp

これによると、MCPサーバーの名前とURLを指定すれば追加できるようです。Claude Codeでは、MCPサーバーを登録する`claude mcp add`コマンドで追加できます。コマンドの説明は下記にあります。

https://code.claude.com/docs/ja/mcp

私はひとまずグローバル（特定のプロジェクトに限らない設定）で使いたいので、以下のコマンドにしました。

```bash
claude mcp add --transport http freee --scope user https://mcp.freee.co.jp/mcp
```

### スキルの追加

freee用のスキル（Claude Codeに作業のやり方を教える追加ファイル）も、以下のコマンドでインストールしました。こちらもグローバルに入れています。

```bash
npx skills add -g freee/freee-mcp
```

### 認証

インストール後、Claude Codeの`/mcp`コマンドからfreeeを選択して認証します。ブラウザ認証なので、私はGoogleアカウントでさっと進めることができました。

### 接続の確認

念の為Claude Codeを再起動して、使えるかを聞いてみます。

```
freee mcpの使用方法は把握できてる？
```

```
⏺ freee MCPのツールは確認できています。利用可能なツールは以下の通りです：

  認証・設定系
  - freee_authenticate - 認証
  - freee_auth_status - 認証状態確認
  - freee_clear_auth - 認証クリア
  - freee_current_user - 現在のユーザー情報
  - freee_server_info - サーバー情報
  - freee_list_companies - 事業所一覧
  - freee_get_current_company / freee_set_current_company - 現在の事業所取得・設定

  API操作系
  - freee_api_get - GET
  - freee_api_post - POST
  - freee_api_put - PUT
  - freee_api_patch - PATCH
  - freee_api_delete - DELETE
  - freee_api_list_paths - 利用可能なAPIパス一覧

  会計・人事労務・請求書・工数管理・販売APIに対応しています。

  より詳細なAPIリファレンスが必要な場合は freee-api-skill
  スキルも利用できます。何か具体的にやりたい操作はありますか？
```

いけそうですね。これで請求書を作成する準備ができました。

## 請求書の作成

Claude Codeに請求書の作成を頼みます。

```
請求書を作成したい。必要な情報を対話形式で聞いて
```

するとAPIを使用した調査が始まりました。事業所情報、取引先リストなどを取得していたようで、ここは思ったより時間がかかった印象です。

その後、以下の項目について聞かれました。

1. **請求先** - freeeに登録済みの取引先がリストで表示され、選択する形式
2. **明細** - 品目や金額などの請求内容
3. **請求日と支払い期限**

すべて回答すると、APIで請求書が作成されました。freeeのWeb画面でも、問題なく作成されていることを確認しました。

## PDFのダウンロード

続いてPDFのダウンロードをお願いしてみましたが、これは断られました。PDFダウンロード用のエンドポイント（APIの窓口）が用意されていないとのことです。

ブラウザを自動操作するPlaywrightを使えば、Web画面からダウンロードできるかもしれません。今回はやめておいたので、試していません。

## 使ってみた感想

もっとサクッと請求書が作れると思っていましたが、思ったより面倒だったなという印象です。とくに気になったのは、最初のデータ読み込みの時間と、PDFをダウンロードできない点です。

今後自動化をがっつりやろうと思うと、Claude Codeだけではなく、専用のスクリプトを作る必要があるかもしれません。
