---
title: "Kotoyokai"
featured: 1
personal: true
startDate: 2026-08
techs: ["Bun", "TypeScript", "React", "SQLite", "Drizzle", "Capacitor", "Stripe", "RevenueCat", "ElevenLabs", "Railway"]
summary: 英語話者が日本語を学ぶサービス。ひらがなから順に進むコースと、妖怪の相棒とのチャット、かな・漢字のページとゲーム、声の付いた漫画を、Web と iOS アプリで 1 人で開発・運用。
heroImage: ./hero.webp
---

英語を話す人が日本語を学ぶための Web サービスと iOS アプリ。ひらがなから順に学ぶコースがあり、分からないところは妖怪の相棒に質問できる。企画から開発・運用・SNS での発信まで 1 人でやっている。iOS アプリは 2026 年 10 月に公開した（Android 版はまだ無い）。

[サイト](https://kotoyokai.com) / [App Store](https://apps.apple.com/us/app/kotoyokai-learn-japanese-kana/id6813738172) / [YouTube](https://www.youtube.com/@yokai_no_sensei) / [TikTok](https://www.tiktok.com/@kotoyokaidayo) / [Instagram](https://www.instagram.com/kotoyokai2/)

## できること

- コース: ひらがな → カタカナ → 単語 → 文 → 漢字と順に進む。レッスンは 1 回 10 問までと短く、会員登録をしなくても始められる
- 相棒とのチャット: コースや分野別のページでは、自分で選んだ相棒が画面の隅にいて、解いている問題や日本語について質問できる。返事には読み仮名が付き、音声でも流れる。知らない単語は押すと説明が出る
- 分野別のページ: コースの順番に関係なく、学びたい分野だけを選んで使える。50 音表となぞり書き、単語、数字、文、漢字、旅行や日常の場面別フレーズがある
- 発音チェック: 単語のページの例文を声に出して読むと、発音が合っているかを判定してくれる
- 漫画: 相棒たちが日本に来るまでを描く長編（6 話）と、日常の場面を描いた、単語を覚えるための短い漫画（108 話）。吹き出しに日本語と英訳が並び、押すと台詞が音声で流れる
- 復習、ゲーム 6 本、毎日のミッション、学習記事
## 作り

- 画面とサーバーは Bun と React、データは SQLite。iOS アプリは、Capacitor を使って Web の画面をそのままアプリにしている
- 相棒の返事は Anthropic の Claude で作る。読み上げの声は ElevenLabs
- 発音チェックの判定は、このサービスのサーバーの中で行う。録音は保存せず、外部のサービスにも送らない
- 相棒とのチャットにはポイントを使う。ポイントは毎日もらえて、足りなければ買い足せる。支払いは Web が Stripe、iOS が App Store（RevenueCat 経由）
- 性的な話や自傷の話、AI をだまそうとするメッセージが来たら、AI の書いた返事は見せず、あらかじめ用意した文を返す
- YouTube・TikTok・Instagram に、相棒の妖怪たちの掛け合いで日本語の言い回しを教える短い動画を投稿している。動画は AI で作り、投稿した動画の再生数を見て次の題材を決めている

開発の規模: 1 人で 4 か月半、コミット 11,929 回、プログラム約 35.2 万行（2026 年 12 月 28 日時点）。
