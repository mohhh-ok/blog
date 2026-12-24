---
title: "Gemini 3.8 Flash TTSの声クローンをFish Audioと聴き比べた"
emoji: "🎙️"
type: "tech"
topics: ["tts", "gemini", "fishaudio", "voiceclone", "ai"]
published: true
---

Google が 2026-09-22 に、音声合成の Gemini 3.8 Flash TTS と Flash-Lite TTS を正式公開 (GA) しました。録音から声を複製する機能 (voice replication) が入ったので、普段日本語の声クローンに使っている Fish Audio と、自分の声で聴き比べました。声が似ていたのは Fish Audio で、日本語で「特定の人の声」を出したいなら、今のところ Gemini に乗り換える理由はありませんでした。

## 結論

- 声の似方は Fish Audio の勝ち。Fish は自分の声に聞こえ、Gemini は別の声になりました
- 読みはほぼ互角。数字・時刻・金額・英字略語・普通の漢字はどちらも正しく読み (Fish は録音の書き起こしを渡した場合)、難読語の「東雲」はどちらも誤読しました
- 料金は 2026 年中なら同じくらいですが、Gemini は 2027-01-01 に倍になります
- Fish にも、ときどき日本語のイントネーションから外れる不満は残ります

## 使い分け

- **特定の人の声を出したい**: Fish Audio。手本の録音に書き起こしを付けて送ります
- **ハキハキした声が欲しい**: 本人に似ることより優先するなら、Gemini を使うのもありかと
- **特定の人の声が要らない**: Gemini には 150 以上の既製の声と、文章から声を作る voice design があります。今回の比較とは別に試す価値があります

難読語は、どちらを使っても読み指定が要ります。

Gemini で声を複製できるのは Flash だけです。Flash-Lite は対応しておらず、API が 400 を返すので比べていません。

## 声の聴き比べ

手本にした私の声です。iPhone12 のボイスメモで 25.7 秒録りました。

なお、Zenn では音声のインライン再生ができないため、音声はリンク先 (別タブ) での再生になります。インラインで聴き比べたい場合は[ブログ版](https://mohhh-ok.github.io/blog/posts/2026/09-24-aigemini-38-flash-tts%E3%81%AE%E5%A3%B0%E3%82%AF%E3%83%AD%E3%83%BC%E3%83%B3%E3%82%92fish-audio%E3%81%A8%E8%81%B4%E3%81%8D%E6%AF%94%E3%81%B9%E3%81%9F/)をどうぞ。

[音声を再生 (ref-source.mp3)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/09-24-gemini-tts-vs-fish-clone/audio/ref-source.mp3)

台本を少し詰まりながら読んでいますが、実際の利用者の録音もそういうものなので、そのまま使いました。台本はAI製で、話している趣味は私のものではありません。

この録音をもとに複製した声で、2 本の文を読み上げさせました。漢字の読み分けを見る文と、数字と英字を見る文です。

### Fish Audio、書き起こしあり

自分の声に聞こえました。

漢字の文

[音声を再生 (fish-text-s1.mp3)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/09-24-gemini-tts-vs-fish-clone/audio/fish-text-s1.mp3)

数字と英字の文

[音声を再生 (fish-text-s2.mp3)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/09-24-gemini-tts-vs-fish-clone/audio/fish-text-s2.mp3)

### Fish Audio、書き起こしなし

こちらも声は似ています。

漢字の文

[音声を再生 (fish-notext-s1.mp3)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/09-24-gemini-tts-vs-fish-clone/audio/fish-notext-s1.mp3)

数字と英字の文

[音声を再生 (fish-notext-s2.mp3)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/09-24-gemini-tts-vs-fish-clone/audio/fish-notext-s2.mp3)

### Gemini 3.8 Flash TTS

別の声になりました。ひいき目に聴けば「同じ人が姿勢と気分を変えて読んだ」ですが、別人にも聞こえます。

漢字の文

[音声を再生 (gemini-flash-s1.mp3)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/09-24-gemini-tts-vs-fish-clone/audio/gemini-flash-s1.mp3)

数字と英字の文

[音声を再生 (gemini-flash-s2.mp3)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/09-24-gemini-tts-vs-fish-clone/audio/gemini-flash-s2.mp3)

## 読みと生成時間

数字が崩れたのは、Fish に書き起こしを渡さなかったときだけです。ほかの誤りは「東雲」だけでした。

| 条件 | 声の似方 | 漢字の文の誤り | 数字と英字の文の誤り | 生成時間 |
|---|---|---|---|---|
| Fish 書き起こしあり | 似ている | 東雲→ヒガシクモ | なし | 6.7〜6.9 秒 |
| Fish 書き起こしなし | 似ている | 東雲→ヒガシクモ | 14時→キュウヨジ、96.5 が崩れる | 5.4〜6.2 秒 |
| Gemini 3.8 Flash | 別の声 | 東雲→シロノメ | なし | 10.6〜10.7 秒 |

各条件 1 本ずつの結果です。Gemini は、このほかに声の作成で 6〜10 秒かかります。

東雲は 3 条件とも誤読で、正しい読みにいちばん近いのは Gemini の「シロノメ」です。

Fish の数字の崩れは、書き起こしを送るだけで避けられます。1 本だけの結果ですが、送らない理由はありません。

## 料金

年内は Gemini Flash がわずかに安く、来年からは Fish のほうが安くなります。料金で乗り換える話にはなりません。

| | 単価 | 1 分あたり |
|---|---|---|
| Fish Audio | 100 万 UTF-8 バイトあたり $15 | $0.015 前後 |
| Gemini 3.8 Flash TTS (2026 年中) | 音声出力 100 万トークンあたり $9 | $0.0135 |
| Gemini 3.8 Flash TTS (2027-01-01 から) | 音声出力 100 万トークンあたり $18 | $0.027 |

日本語のナレーションは 1 分でおよそ 400 字、日本語 1 字はおよそ 2.4 バイト、Gemini の音声は 1 秒 25 トークンとして計算しました。

## Gemini に要る同意の録音

Gemini で声を複製するには、手本の録音とは別に、本人が同意文を読んだ録音が必須です。日本語の同意文はドキュメントに用意されています。

> 私はこの音声の所有者であり、Googleがこの音声を使用して音声合成モデルを作成することを承認します。

2 本の声が同じ人かを照合するので、同じマイク・同じ部屋で録ります。他人の声を勝手に複製できない作りです。

## 試した条件

比べたのは次の 3 条件です。

1. Fish Audio `s2.1-pro`、手本の録音の書き起こしあり
2. Fish Audio `s2.1-pro`、書き起こしなし (空文字で送ると受け付けました)
3. `gemini-3.8-flash-tts` (書き起こしを渡す欄がありません)

読み上げた文で見たのは次の語です。

- 漢字の文: 市立/私立、日本橋/橋/端、大人、明日、東雲
- 数字と英字の文: 14時30分、4980円、96.5パーセント、API、AI、schedule

声の似方とイントネーションは、自分の耳で判定しました。

読みは、音声を文字にする gpt-4o-transcribe に「聞こえたとおりカタカナで」書き起こさせて判定しました。通常の書き起こしは、誤読を正しい漢字に直してしまうので使えません ([以前の記事](https://mohhh-ok.github.io/blog/posts/2026/08-24-aittsの誤読を全文かな化で潰したらイントネーションが崩れたので代替ttsを探す/))。怪しい箇所は 2〜3 回やり直し、毎回同じ結果になったものだけを誤りとしました。

コードは [blog-examples](https://github.com/mohhh-ok/blog-examples/tree/main/2026/09-24-gemini-tts-vs-fish-clone) にあります。

## 気になっている点

Fish の声の似方には満足していますが、ときどき日本語のイントネーションから外れた読み方をします。読みの誤りと違ってカタカナの書き起こしでは検出できないので、耳で確かめるしかありません。

## 参考

- [Gemini API changelog](https://ai.google.dev/gemini-api/docs/changelog)
- [Gemini API: Voice replication](https://ai.google.dev/gemini-api/docs/voice-replication)
- [Gemini API: Pricing](https://ai.google.dev/gemini-api/docs/pricing)
- [Fish Audio: Text to Speech API](https://docs.fish.audio/api-reference/endpoint/openapi-v1/text-to-speech)
