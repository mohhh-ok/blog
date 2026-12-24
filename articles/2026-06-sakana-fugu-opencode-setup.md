---
title: "Sakana Fugu を opencode で使う最短手順"
emoji: "🐡"
type: "tech"
topics: ["ai", "opencode", "sakanaai", "cli", "llm"]
published: true
---

日本の誇るSakana AIの「Sakana Fugu」を、OpenCodeで使う手順をまとめました。必要な作業は、`opencode.jsonc` への接続先の追記と、環境変数 `SAKANA_API_KEY` の設定だけです。公式にはCodexの手順がありますが、OpenCodeの手順はありません。

## 設定手順

### 1. OpenCodeのインストール

公式の手順に従ってインストールします(省略)。

### 2. APIキーの発行

Sakana AIのサイトでAPIキーを発行します。入力を学習に使わせない設定(オプトアウト)は、ケースバイケースで選んでください。

### 3. 環境変数の設定

`~/.zshrc` にAPIキーを書きます。

```sh
# Sakana Fugu (opencode 経由で使用)
export SAKANA_API_KEY="ここに発行されたキー"
```

反映:

```bash
source ~/.zshrc
```

キーは平文で残るので、`~/.zshrc` をリポジトリにバックアップするときや、画面共有のときは注意してください。気になるなら、`1Password CLI`(`op read`)で読む形にしておくのが安全です。

### 4. 設定ファイルの編集

OpenCodeは `~/.config/opencode/` 配下の `opencode.json` または `opencode.jsonc` を読みます。インストール時に空の雛形があるはずなので、そこに接続先を書く `provider` ブロックを追記します。

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "provider": {
    "fugu": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "Sakana Fugu",
      "options": {
        "baseURL": "https://api.sakana.ai/v1",
        "apiKey": "{env:SAKANA_API_KEY}"
      },
      "models": {
        "fugu": { "name": "Fugu" },
        "fugu-ultra": { "name": "Fugu Ultra" }
      }
    }
  },
  "model": "fugu/fugu-ultra"
}
```

- `baseURL` は **`/v1` まで含める**。慣例として `chat/completions` の手前までを書きます。`https://api.sakana.ai` だけだと404になります
- `apiKey` は `{env:...}` 構文で環境変数を参照できます。キーを直接書かないこと
- `npm` に `@ai-sdk/openai-compatible` を指定すると、Vercel AI SDKの、OpenAI互換APIにつなぐ部品が使われます
- `model` をトップレベルに置くと、起動時のデフォルトモデルになります

### 5. 疎通確認(任意)

OpenCodeを立ち上げる前に、curlでAPIキーとURLの正しさだけ確認しておくと、うまく動かないときの切り分けが早いです。

```bash
curl https://api.sakana.ai/v1/chat/completions \
  -H "Authorization: Bearer $SAKANA_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"fugu","messages":[{"role":"user","content":"ping"}]}'
```

200が返り、`choices[0].message.content` に返答が入っていれば疎通OKです。

### 6. 起動

```bash
opencode
```

起動後、必要なら `/models` でモデルを切り替えます。

## モデルの使い分け

モデルは `fugu`(デフォルト)と `fugu-ultra` の2種類です。重い推論を投げたいときは `fugu-ultra` を選びます。それぞれの特徴は次のとおりです。`reasoning.effort` の説明は、公式ドキュメントの記述に基づきます。

- `fugu`: 全プロバイダにルーティングします。推論の強さを決める `reasoning.effort` パラメータに、`high` と `xhigh` を指定できます
- `fugu-ultra`: 推論の要約(reasoning summaries)が付きます

重い推論には、`fugu` に `reasoning.effort: xhigh` を渡す方法もあります。ただし、OpenCodeの `@ai-sdk/openai-compatible` がこのパラメータをそのままFuguに渡すかは、別途確認が必要です。

## 待ち時間と課金

Fuguは内部で複数のモデルを動かします。1リクエストあたりの待ち時間と課金は、単一モデルより重い前提で使ってください。

## ツールの選択肢

CLI派には、**OpenCodeにOpenAI互換の接続先を足す**のが一番素直です。FuguのAPIはOpenAI互換だけなので、Claude Codeからは、形式を変換するプロキシ経由でしか使えません。

| ツール | 形態 | Fuguとの相性 |
|---|---|---|
| Cline | VS Code拡張 | OpenAI互換を標準でサポートしているが、CLIではない |
| Codex CLI | CLI(OpenAI純正) | Sakana公式に手順がある。OpenAI互換に標準で対応 |
| **OpenCode** | **CLI(OSS)** | **OpenAI互換の接続先をJSON 1個で追加可能。Claude Codeに操作感が近い** |
| aider | CLI | `--openai-api-base` で対応可。コードの変更を差分で提案する |

私はClaude Codeに慣れているので、操作感が一番近いOpenCodeを選びました。Codex CLIもSakana公式の本命ですが、Claude Codeに慣れた人にはOpenCodeのほうが違和感が少ないようです。

![Sakana Fugu を opencode から使う構成](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/06-22-sakana-fugu-opencode-flow.svg)

## Fuguの公表性能

Sakana AIは、FuguがFable 5やMythos Previewと肩を並べる性能を出したと発表しています。

> Sakana Fugu の性能：定量評価
> 二つのFuguモデルは、一般に利用できるフロンティアモデルを上回り、エンジニアリング・科学・推論のさまざまな難関ベンチマークでも、Fable 5やMythos Previewと肩を並べます。しかも、輸出規制のリスクを負うことなく、フロンティアレベルの実力を発揮します。

https://sakana.ai/fugu/
