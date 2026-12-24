---
title: "Claudeが2時間ごとに世界を1日進める物語サイトを作った（完結したら永久停止）"
emoji: "⏳"
type: "tech"
topics: ["claudecode", "llm", "bun", "個人開発"]
published: true
---

Claudeが2時間ごとに世界を1日進める物語サイトを作り、公開運用しています。物語が完結すると、サイトはエピローグを表示したまま永久に止まります。判断はLLM、計算はコードと分けたことで、LLMの出力品質に振り回されずに常時運用できています。

ライブサイト（観るだけの公開サイト・進行中）:

https://ai-30-countdown.up.railway.app/

ソースコード:

https://github.com/mohhh-ok/ai-30-countdown

![5体の妖が暮らす京都の霊脈世界](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/06-05-ai-30-countdown-hero.webp)

## 物語の仕組み

京都に住む5体の妖（あやかし）を、Claudeが2時間ごとに1日ずつ動かします。それぞれの妖は、利他心・独立心・信頼など中心に置くものが違い、互いに影響し合います。

世界には30日の期限があります。30日目には「大禍」という災厄が必ず襲来し、世界は1日目に戻ります（ローグライク構造）。記憶や能力値はリセットされますが、スキルと、どのキャラを解放したかは残り続けます。

条件が揃ってループを断ち切ると、物語は完結します。完結後にやり直しはなく、一回きりの上演として設計しました。

## LLMとコードの分担

LLMには「判断」だけを任せ、「計算」はコードで行います。狙いは、LLMの出力がどう暴れても世界の状態が壊れないことです。

![1tickの処理フロー。LLMは判断、エンジンは計算、不正出力はデフォルト化、上限時は巻き戻し](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/06-05-ai-30-countdown-architecture.svg)

- LLMに任せるもの: キャラの行動選択、台詞、日記、関係性のラベル
- TypeScriptのコードが保証するもの: 食糧の実り・霊力バランス・日次負荷の計算、数値を決まった範囲に収める処理、死の判定、ステージの遷移

## Claudeの呼び出し方

LLMの呼び出しには、Claude Code CLIのヘッドレスモード（`claude -p`、対話画面を開かずに実行する方法）を使っています。

```typescript
const args = [
  "-p", user,
  "--output-format", "json",
  "--model", model,
  "--strict-mcp-config",
  "--mcp-config", '{"mcpServers":{}}',
];
```

LLMの呼び出し先は差し替えられる作りで、環境変数ひとつでClaudeからOllamaに切り替えられます。

## 従量課金の防止

サブスクで動かすなら、環境変数の `ANTHROPIC_API_KEY` に注意が要ります。これが存在すると、`claude -p` ではサブスク認証ではなくAPI認証が使われ、従量課金になります。私も実際にハマりました。

そこで、CLIを子プロセスとして起動するときに、このキーを明示的に取り除いています。

```typescript
env: {
  ...process.env,
  ANTHROPIC_API_KEY: undefined, // 従量課金への誤転落を防ぐ
}
```

本番は、`claude setup-token` で発行したOAuthトークンをRailwayの環境変数 `CLAUDE_CODE_OAUTH_TOKEN` に設定し、サブスク認証で運用しています。

## 使用上限への対処

サブスクでの運用なので、使用上限に当たることがあります。そのときは上限エラーを専用の例外として見分け、その日の処理を丸ごと中断して「なかったこと」にします。

```typescript
} catch (err) {
  if (err instanceof UsageLimitError) {
    const restored = loadLatestRun();          // DBの最終スナップショット
    campaign = Campaign.restore(restored.save, restored.loopTicks);
    await Bun.sleep(LIMIT_BACKOFF_MS);          // バックオフ後、同じ日をやり直す
  }
}
```

## 観るだけの公開と自動停止

公開サイトからは、世界を進めることも止めることもできません。画面で操作を隠しているのではなく、状態を変えるAPIそのものを置いていません。

```typescript
routes: {
  "/api/state":         { GET: ... },
  "/api/loops/:loop":   { GET: ... },
  "/api/character/:id": { GET: ... },
  // POST / PUT / DELETE は一切定義しない
}
```

世界を進めるのは、サーバー内部で動き続ける処理だけです。本番では2時間間隔（`WORKER_INTERVAL_MS=7200000`）で動き、物語が完結（`world.finished = true`）すると自動停止します。

## デプロイ構成

Railwayで運用しています。

- `oven/bun` ベースのDockerfileに、バージョンを固定したClaude Code CLIをインストール
- SQLite（`world.db`）は、RailwayのVolume（永続ストレージ）にマウントして保存
- `/api/health` をヘルスチェックに設定

DBはDrizzle（TypeScript用のORM）のスキーマを正とし、マイグレーションファイルは作らず `drizzle-kit push` で同期しています。「完結まで放置」という運用なので、マイグレーション管理の複雑さを避けた割り切りです。

## 開発の規模

- 期間: 約1週間（2026/05/30〜）で設計 → 実装 → Railway本番公開・運用開始
- コミット: 119+
- TypeScript / TSX: 55ファイル・約13,000行
- 1人開発（世界設計・実装・キャラ絵生成・デプロイ・運用すべて）

## 似た物を作るときの要点

1. LLMには判断だけを任せ、計算はコードで行う
2. サブスクで動かすなら、CLIの起動時に `ANTHROPIC_API_KEY` を取り除く
3. 使用上限に当たったら、その回の処理を丸ごと中断する

物語は現在も進行中です。完結した瞬間にサイトは永久に止まるので、動いているうちにぜひ覗いてみてください。
