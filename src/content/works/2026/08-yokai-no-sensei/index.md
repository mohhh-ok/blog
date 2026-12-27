---
title: "Kotoyokai"
featured: 1
personal: true
startDate: 2026-08
techs: ["Bun", "TypeScript", "React", "SQLite", "Drizzle", "Capacitor", "Stripe", "RevenueCat", "ElevenLabs", "Railway"]
summary: 英語話者が日本語を学ぶサービス。ひらがなから順に進むコースと、妖怪の相棒とのチャット、かな・漢字のページとゲーム、声の付いた漫画を、Web と iOS アプリで 1 人で開発・運用。
heroImage: ./hero.webp
---

英語を話す人が日本語を学ぶための Web サービスと iOS アプリ。ひらがなから順に学ぶコースがあり、分からないところは妖怪の相棒に質問できる。企画から開発・運用・SNS まで 1 人でやっている。

[サイト](https://kotoyokai.com) / [App Store](https://apps.apple.com/us/app/kotoyokai-learn-japanese-kana/id6813738172) / [YouTube](https://www.youtube.com/@yokai_no_sensei) / [TikTok](https://www.tiktok.com/@kotoyokaidayo) / [Instagram](https://www.instagram.com/kotoyokai2/)

## できること

- コース: ひらがな → カタカナ → 単語 → 文 → 漢字と順に進む。レッスンは最大 10 問ずつに区切ってあり、途中でやめても続きから始められる。登録しなくても使える
- 相棒とのチャット: 選んだ妖怪がどのページでも画面の隅にいて、解いている問題のことや日本語のことをチャットで聞ける。返事には読み仮名が付き、声でも聞ける。知らない単語は押すと説明が出る
- 分野別のページ: コースの順番に関係なく、学びたい分野だけを選んで使える。50 音表となぞり書き、単語、数字、文、漢字、旅行や日常の場面別フレーズがある
- 発音チェック: 単語のページの例文を声に出すと、発音が合っているかを判定する
- 漫画: 相棒たちが日本に来るまでを描く長編（6 話）と、日常の場面で単語を覚える短い漫画（108 話）。吹き出しに日本語と英訳が並び、押すと台詞の声が鳴る
- 復習、ゲーム 6 本、毎日のミッション、学習記事
- iOS アプリは 2026 年 10 月に公開。Android 版はまだ無い

## 作り

- 画面とサーバーは Bun と React、データは SQLite。iOS アプリは Web の画面を Capacitor（Web の画面をアプリにする仕組み）で包んでいる
- 相棒の返事は Anthropic の Claude で作る。読み上げの声は ElevenLabs
- 発音チェックの判定は自分のサーバーで行う。録音は保存せず、外部のサービスにも送らない
- 相棒とのチャットにはポイントを使う。ポイントは毎日もらえて、足りなければ買い足せる。支払いは Web が Stripe、iOS が App Store（RevenueCat 経由）
- 性的な話や自傷の話、AI をだまそうとするメッセージが来たら、相棒の返事は出さず、あらかじめ用意した文を出す
- YouTube・TikTok・Instagram に、相棒の妖怪たちの掛け合いで日本語の言い回しを教える短い動画を投稿している。動画は AI で作り、投稿した動画の再生数を見て次の題材を決めている

開発の規模: 1 人で 4 か月半、コミット 11,929 回、プログラム約 35.2 万行（2026 年 12 月 28 日時点）。
