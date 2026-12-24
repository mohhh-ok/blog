---
title: "MCPのAPIトークンを安全にmacOS Keychainで保管する（Claude Code）"
emoji: "🔐"
type: "tech"
topics: ["claudecode", "mcp", "macos", "security"]
published: true
---

MCPサーバーには、パスワードをテキストファイルに平文で保存するものがあります。これはさすがに厳しいと思い、対策をしてみました。パスワード（トークン）は、macOS Keychainに保存します。

![平文保存をやめてKeychainからMCPサーバーへトークンを渡す流れ](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/05-13-mcp-token-keychain.svg)

## 平文保存の例

たとえばChatworkの場合、以下のようになっています。

https://github.com/chatwork/chatwork-mcp-server

```json
{
  "mcpServers": {
    "chatwork": {
      "command": "npx",
      "args": ["@chatwork/mcp-server"],
      "env": {
        "CHATWORK_API_TOKEN": "YOUR_CHATWORK_API_TOKEN"
      }
    }
  }
}
```

Slack、GitHub、Notionなども同じ手法だそうです（AI談）。

## Keychainを使う手順

### 1. トークンの保存

トークンをmacOS Keychainに保存します。

```sh
security add-generic-password -a "$USER" -s chatwork-api-token -w 'YOUR_TOKEN'
```

- `-a`：アカウント名
- `-s`：サービス名（あとで取り出すときのキー）
- `-w`：パスワード（トークン本体）

重複登録をしようとすると、already existsで弾かれます。その場合は別のサービス名を使用してください。

### 2. 保存の確認

以下のコマンドで、保存したトークンを取り出します。

```sh
security find-generic-password -a "$USER" -s chatwork-api-token -w
```

成功すれば、先ほど入れたトークンが出力されます。

### 3. Claude Codeへの追加

以下のコマンドで、MCPサーバーを追加します。

```sh
claude mcp add chatwork \
  --scope user \
  -- sh -c 'CHATWORK_API_TOKEN=$(/usr/bin/security find-generic-password -a "$USER" -s chatwork-api-token -w) exec npx -y @chatwork/mcp-server'
```

実行後、`~/.claude/settings.json`で追加されていることが確認できます。

## 動作確認

以下のようなプロンプトで試すことができます。

```
Chatworkで自分の情報を取得して
```

プロンプトで頼んだ内容が取得できればOKです。
