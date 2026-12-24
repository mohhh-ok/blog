---
title: 【Zed】TypeScriptの型チェックが重い問題
pubDate: 2026-02-19
categories: ["開発"]
---

こんにちは、フリーランスエンジニアのmohです。

ZedでTypeScriptの型チェックが重いと、もっぱらの評判です。型チェックに使う言語サーバーとしてtsgo（拡張機能で追加する言語サーバー）を使用すると、少し軽くなりました。重さの原因がZed自体にあるのかは、わかりません。

## tsgoの設定手順

Zedは、LSP（エディタと言語サーバーをつなぐ決まり）を使ってTypeScriptの型チェックをします。現在の標準の言語サーバーはvtslsです。tsgoを使用するには、以下の手順を行います。

1. tsgo拡張機能をインストール
2. settings.jsonを下記のようにして、tsgo拡張機能を有効化

```json
{
  "lsp": {
    "tsgo": {}
  }
}
```

```json
"languages": {
  "TypeScript": {
    "language_servers": ["tsgo", "vtsls"]
  },
  "TSX": {
    "language_servers": ["tsgo", "vtsls"]
  },
}
```

## vtslsを併記する理由

tsgoが対応していない機能を、vtslsで補うためです。公式では以下のように説明されています。

> You can also use tsgo in tandem with other language servers (e.g. typescript-language-server or vtsls). Zed will use tsgo for features it supports and fallback to the next language server in the list for unsupported features.

## 候補が重複する場合の設定

言語サーバーを複数指定すると、それぞれの結果が候補として出ます。煩わしい場合は、以下のようにします。

```json
"languages": {
  "TypeScript": {
    "language_servers": ["tsgo"]
  },
  "TSX": {
    "language_servers": ["tsgo"]
  },
```

## 重い問題の議論

型チェックの重さは、下記で議論されています。

https://github.com/zed-industries/zed/issues/18698

## Zedの概要

Zedは、VSCodeの次に来るであろうIDEです。AIコーディングで有名なCursorはVSCodeベースで重いですが、Zedはメモリ消費量が少なく済みます。AI機能も搭載されています。

https://zed.dev/
