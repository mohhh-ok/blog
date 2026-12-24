---
title: "Anthropic Managed Agentsを試してみた"
emoji: "🛰️"
type: "tech"
topics: ["anthropic", "ai", "typescript", "claude", "aiエージェント"]
published: true
---

AnthropicのManaged Agentsを、macOSのCLIとTypeScriptで試しました。リサーチエージェントを作って実行し、結果が出力されるところまで進めました。手軽にAIサービスをクラウドで作成できて、便利そうです。

## Managed Agentsの概要

Claude Managed Agentsは、自律型AIシステムを構築するためのインフラを提供する、Anthropicの新しいサービスです。業務自動化の障壁となっていた複雑なプロセスを、大幅に簡素化します。

サービスはまだ本番の段階ではありませんが、高いポテンシャルを秘めていると思います。

![Managed Agentsの構成](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/04-09-managed-agents-structure.svg)

## 構築方法の選択肢

エージェントを動かすには、リモート環境の構築が必要です。GUIとCLIの方法があります。

- GUI：下記URLから、ぽちぽち操作して構築できそうです（今回は試していません）
  https://platform.claude.com/workspaces/default/agent-quickstart
- CLI：公式の手順に従って、コマンドで構築します。今回はこちらで進めます
  https://platform.claude.com/docs/en/managed-agents/quickstart

## CLIとAPIキーの準備

まずインストールします。

```sh
brew install anthropics/tap/ant
xattr -d com.apple.quarantine "$(brew --prefix)/bin/ant"
ant --version
```

下記URLでAPIキーを取得します。

https://platform.claude.com/settings/workspaces/default/keys

環境変数を書くファイル、.envを準備します。

```sh
touch .env
echo ".env" >> .gitignore
```

.envにAnthropicのAPIキーを入れます。

```sh
ANTHROPIC_API_KEY=ここにAPIキー

AGENT_ID=あとで書き込む
ENVIRONMENT_ID=あとで書き込む
```

## エージェントの作成

.envから環境変数を有効にしておきます。

```sh
set -a
source .env
set +a
```

公式のサンプルはコーディングエージェントですが、今回はリサーチエージェントを作ってみます。modelは、エラーを避けるためオブジェクト形式で指定します。

```sh
ant beta:agents create \
  --name "Research Assistant" \
  --model '{"id": "claude-sonnet-4-6", "speed": "standard"}' \
  --system "あなたは優秀なリサーチアシスタントです。ユーザーのテーマについてウェブ検索を行い、情報を整理して、わかりやすいレポートをMarkdownファイルにまとめてください。日本語で回答してください。" \
  --tool '{type: agent_toolset_20260401}'
```

出力結果のidを、.envのAGENT_IDに記録しておきます。

## 実行環境の作成

続いて、実行環境を作成します。

```sh
ant beta:environments create \
  --name "quickstart-env" \
  --config '{type: cloud, networking: {type: unrestricted}}'
```

出力結果のidを、.envのENVIRONMENT_IDに記録しておきます。

## TypeScriptでの実行

必要なパッケージをインストールします。

```sh
npm i @anthropic-ai/sdk dotenv zod
npm i -D @types/node
```

main.tsを書きます。

```ts
import Anthropic from "@anthropic-ai/sdk";
import { z } from "zod";
import "dotenv/config";

// 環境変数を読み込む
const env = z.object({
  ANTHROPIC_API_KEY: z.string(),
  AGENT_ID: z.string(),
  ENVIRONMENT_ID: z.string(),
}).parse(process.env);

// クライアントを初期化
const client = new Anthropic();

// セッションを作成する関数
async function createSession() {
  const session = await client.beta.sessions.create({
    agent: env.AGENT_ID,
    environment_id: env.ENVIRONMENT_ID,
    title: "Quickstart session",
  });

  console.log(`Session ID: ${session.id}`);
  return session;
}

// メイン関数
async function main() {
  const session = await createSession();
  const stream = await client.beta.sessions.events.stream(session.id);

  // Send the user message after the stream opens
  await client.beta.sessions.events.send(session.id, {
    events: [
      {
        type: "user.message",
        content: [
          {
            type: "text",
            text: "Claude Managed Agentsを用いたサービス案をリサーチして考えて欲しい",
          },
        ],
      },
    ],
  });

  // Process streaming events
  for await (const event of stream) {
    if (event.type === "agent.message") {
      for (const block of event.content) {
        process.stdout.write(block.text);
      }
    } else if (event.type === "agent.tool_use") {
      console.log(`\n[Using tool: ${event.name}]`);
    } else if (event.type === "session.status_idle") {
      console.log("\n\nAgent finished.");
      break;
    }
  }
}

// 実行
main();
```

実行します。

```sh
npx tsx main.ts
```

実行結果が出力されました。結果は以下のURLからも確認できます。

https://platform.claude.com/workspaces/default/sessions
