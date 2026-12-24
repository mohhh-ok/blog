---
title: 【Playwright】ESMでのimport入れ子エラー問題。exports is not defined in ES module scope
pubDate: 2026-03-21
categories: ["TypeScript"]
---

こんにちは、フリーランスエンジニアのmohです。

Playwright（ブラウザ自動化ツール。E2Eテストなどで使います）はESMに対応していますが、importが入れ子になるとエラーになることがあります。私の場合は、`NODE_OPTIONS`でtsxの設定を渡すと解決しました。

## 解決策

`NODE_OPTIONS`でtsxの設定を渡せばOKです。同じエラーが出ているなら、以下のようにします。

```
NODE_OPTIONS="--import tsx" npx playwright test
```

AIからは色々と提案があったのですが、なんとかこのシンプルな方法に辿り着けました。

## エラーの内容

出るのは次のようなエラーです。

```
exports is not defined in ES module scope
```

## 原因

これは知られた不具合で、Playwright独自のトランスパイラが深く連なったimportをうまく処理できないことが原因のようです。

これはAIに聞いた内容をもとにしています。Playwrightは、Node.js本来の方法ではなく独自の仕組みでファイルを読み込むため、途中で失敗することがある、という回答でした。

> Playwright の Test Runner は Node.js のネイティブ ESM ローダーではなく、独自の仕組み（内部で ts-node 的な変換をしている）でモジュールを読み込んでいます。そのため、深い import チェーンや .ts 拡張子の解決が途中で壊れるケースがあります。

ESM周りは本当に厄介ですね。
