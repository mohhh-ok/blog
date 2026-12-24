---
title: "GitLeaksからBetterLeaksに乗り換えた話"
emoji: "💧"
type: "tech"
topics: ["security", "git", "github", "betterleaks"]
published: true
---

機密情報の混入を調べるツールを、GitLeaksからBetterLeaksに乗り換えました。移行作業はClaude Codeにまかせて大丈夫でした。2つは互換性が高く、GitLeaksで使っていたファイルも、ほぼ同じものを使えたようです。

## 2つのツールの違い

GitLeaksもBetterLeaksも、コミットされた変更をスキャンし、機密情報が含まれていないかをチェックするツールです。BetterLeaksは、GitLeaksの作者による後継ツールです。

BetterLeaks: https://github.com/betterleaks/betterleaks

特に注目すべきなのは、検出率（Recall、実際にある機密情報のうち見つけられる割合）です。AIに調査してもらったところ、GitLeaksの約70.4%に対し、BetterLeaksは約98.6%と高くなっています。

以下は、AIに調査してもらった両者の比較です。乗り換えの判断材料としては、このまとめのみで問題ないかと思います。

![GitLeaksとBetterLeaksの比較](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/03-21-gitleaks-vs-betterleaks.svg)

| 項目 | GitLeaks | BetterLeaks |
|------|----------|-------------|
| 作者 | Zach Rice | Zach Rice（同一作者） |
| 初回リリース | 2018年頃 | 2026年2月 |
| 言語 | Go（C言語のコードに依存） | Goのみ（C言語のコードに依存しない） |
| 検出方式 | Shannon entropy（文字列の乱雑さ） + 正規表現 | BPEトークナイゼーション（文字列を細かい単位に分ける処理。分け方はcl100k_base） |
| 検出率 (Recall) | 約70.4% | 約98.6% |
| バリデーション | 基本的なパターンマッチング | CEL（条件を書くための式言語）ベースの設定可能なバリデーション + HTTP通信による検証 |
| エンコード対応 | 限定的 | Base64等のエンコード済みシークレットをネイティブ対応 |
| パフォーマンス | 標準 | 並列化されたgitスキャン |
| 互換性 | - | GitLeaksからそのまま置き換え可能（ドロップインリプレースメント） |
| スポンサー | - | Aikido Security |

## 移行と新規導入

- **GitLeaksから移行する場合**：私はClaude Codeにまかせて大丈夫でした。GitLeaksで使っていたファイルも、ほぼ同じものを使用できたようです。
- **新規に導入する場合**：こちらもClaude Codeにまかせて問題ないかと思います。

## Privateリポジトリでも必要な理由

GitHubは、読まれる前提で使うものだと考えています。攻撃に巻き込まれた場合、Privateでも攻撃者に読まれてしまい、置いてある機密情報が漏洩するリスクがあるからです。

.envなどのファイルを.gitignoreに指定するのは基本の対策です。それでも、最大のリスクであるヒューマンエラーは起こり得ます。AIによるコーディングが当たり前になりつつある昨今、気づかないうちに機密情報がGitHubに載ってしまう懸念もあります。Privateで使っている人も、こうした事故を未然に防ぐために、スキャンするツールを入れておく意味があります。

## 攻撃をめぐる状況

近年、GitHubやnpmなどのインフラがセキュリティリスクにさらされています。AIの進化によって攻撃パターンが広がり、CVE（公開された脆弱性の情報）もAIで解析され、攻撃速度はこれまで以上に上がっています。

防御してもしきれない状況になりつつあるので、万が一攻撃を受けたときのために、機密情報をGitHubに置かないなど、最低限の防御策も必要です。損害を出さないよう、注意して動向をチェックする必要があります。
