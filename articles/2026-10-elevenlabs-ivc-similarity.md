---
title: "ElevenLabsのInstant Voice Cloneは本人の声にどれだけ似るのか"
emoji: "🎙️"
type: "tech"
topics: ["ai", "tts", "voiceclone", "elevenlabs"]
published: true
---

自分の声 約 10 秒から ElevenLabs の Instant Voice Cloning (IVC、短い録音からすぐに作る声のクローン) を作り、本人の声との近さを測りました。生成した声は、毎回よく揃いました。本人の声とは、別人の声よりはるかに近いものの、生成した音声同士ほどは似ませんでした。

## 結論

数値は話者 embedding (声の特徴を数値の並びにしたもの) のコサイン類似度で、1 に近いほど似た声です。

**揃っていた点**

- 毎回の声: 同じ文を 5 回生成した音声同士の類似度は 0.9825 ± 0.0035。文章を変えた 5 本の間でも 0.9639 ± 0.0071
- 聴いた印象: 声の同一性はわりと保たれていた。違うのは気持ち (抑揚) の付け方だけ
- 言語: 日本語の録音から 7 言語で生成し、言語判定は 7/7 で指定どおり

**本人と差が出た点**

- 本人への近さ: 元の録音との類似度は、同じ文で 0.8495 ± 0.0112、文章を変えて 0.8384 ± 0.0204。別人の声の 0.5317 よりはるかに本人側だが、生成した音声同士よりはっきり低い
- 声の高さ: 元の録音より半音で約 3.5 個分高い
- 7 言語での生成: 元の録音との類似度は、日本語を含む 7 言語の平均で 0.8132 ± 0.0310 に下がる

元の録音は 10 秒で、IVC の公式推奨 (1〜2 分) より短い物です。推奨どおりの長さなら、本人への近さは上がる可能性があります。また、類似度の指標は 1 つだけで、聴いた印象は私 1 人のものです。

## 類似度の一覧

![eleven_v4 の類似度の平均と標準偏差の棒グラフ。生成物同士 (青) は 0.88〜0.98、参照音声との類似度 (橙) は 0.81〜0.85 で、別人の声の 0.53 (破線) より大きく上にある](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/10-14-elevenlabs-ivc-summary.webp)

| 比べた音声 | 組の数 | 平均 ± 標準偏差 | 最小 | 最大 |
|----|----|----|----|----|
| 同じ文を 5 回: 生成した音声同士 | 10 | 0.9825 ± 0.0035 | 0.9781 | 0.9880 |
| 同じ文を 5 回: 元の録音と | 5 | 0.8495 ± 0.0112 | 0.8341 | 0.8613 |
| 違う文 5 本: 生成した音声同士 | 10 | 0.9639 ± 0.0071 | 0.9495 | 0.9731 |
| 違う文 5 本: 元の録音と | 5 | 0.8384 ± 0.0204 | 0.8173 | 0.8650 |
| 同じ文の 5 本と違う文の 5 本 | 25 | 0.9573 ± 0.0102 | 0.9339 | 0.9726 |
| 7 言語: 言語同士 | 21 | 0.8778 ± 0.0232 | 0.8303 | 0.9164 |
| 7 言語: 元の録音と | 7 | 0.8132 ± 0.0310 | 0.7703 | 0.8587 |
| 7 言語: 日本語と他の言語 | 6 | 0.8901 ± 0.0254 | 0.8439 | 0.9164 |
| 別人の声と元の録音 | 1 | 0.5317 | – | – |

## 本人への近さ

元の録音との類似度は、どの条件でも平均 0.81〜0.85 でした。同じ文を読ませた別人の声 (ElevenLabs のライブラリ音声、日本語男性) と元の録音との類似度は 0.5317 で、IVC の声はこれより本人に大きく寄っています。ただし別人の基準は 1 人分しかないので、「0.53 前後なら別人」という線として一般化はできません。

一方、同じ文の 5 本では、元の録音との類似度は 0.83〜0.86 で、生成した音声同士より 0.13 ほど低い値です。毎回同じ声が出て、その声は本人から少し離れたところにあります。元の録音はどの生成音声とも文章が違うので、この差には、しゃべっている音の違いも混ざります。

同じ文の 1 回目の音声です。元の録音そのものは公開していません。

なお、Zenn では音声のインライン再生ができないため、音声はリンク先 (別タブ) での再生になります。インラインで聴き比べたい場合は[ブログ版](https://mohhh-ok.github.io/blog/posts/2026/10-14-aielevenlabs%E3%81%AEinstant-voice-clone%E3%81%AF%E6%9C%AC%E4%BA%BA%E3%81%AE%E5%A3%B0%E3%81%AB%E3%81%A9%E3%82%8C%E3%81%A0%E3%81%91%E4%BC%BC%E3%82%8B%E3%81%AE%E3%81%8B%E8%A9%B1%E8%80%85embedding%E3%81%A7%E6%B8%AC%E5%AE%9A/)をどうぞ。

[音声を再生 (eleven_v4/same/trial1.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/10-14-elevenlabs-ivc-similarity/output/eleven_v4/same/trial1.wav)

## 毎回の声の揃い方

同じ文を 5 回生成すると、ほぼ同じ声が出ました。最も低い組でも 0.9781 です。乱数を固定する `seed` は指定していないので、生成のたびに乱数は変わっているはずですが、声のぶれはこの指標ではほとんど見えません。長さも 12.72〜13.04 秒 (標準偏差 0.13 秒) と揃っていました。

![eleven_v4 の ref + 同一文 5 本 + 異文 5 本の 11x11 コサイン類似度ヒートマップ。trial 同士は 0.98 前後で揃い、ref の行は 0.82〜0.87 に下がる](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/10-14-elevenlabs-ivc-heatmap-v4.webp)

聴き比べて違ったのは、気持ち (抑揚) の付け方だけでした。声の高さの平均も 124.86〜131.92 Hz の幅で動いており、この印象と合います。

文章を変えても 0.96 台で揃いました。同じ文より少し低いものの、しゃべっている音の違いが混ざるので、声が変わったとは読めません。元の録音との類似度も同じ文のときとほぼ同じ水準で、文章によって本人から遠ざかる様子はありません。

違う文 5 本のうち、1 本目の音声です。

[音声を再生 (varied/text1.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/10-14-elevenlabs-ivc-similarity/output/eleven_v4/varied/text1.wav)

## 声の高さ

生成した声は、すべて元の録音より 20〜37 Hz 高く出ました。

| | 声の高さ (基本周波数 F0) の平均 |
|----|----|
| 元の録音 | 104.38 Hz |
| 同じ文 5 本 | 124.86〜131.92 Hz |
| 違う文 5 本 | 126.17〜134.40 Hz |
| 7 言語 | 126.59〜140.89 Hz |

同じ文 5 本の平均は 128.28 Hz で、元の録音より半音で約 3.5 個分高い値です。推定の誤りでないかを別の方法 (librosa の yin、音量の大きい半分のフレームの中央値) でも確かめました。元の録音 104.64 Hz に対し 1 回目の音声は 130.81 Hz と、同じ向きの差が出ています。

この高さの違いは、本人との類似度が生成音声同士より低い理由の候補です。ただ、embedding が声の高さにどれだけ反応するかは今回の測定では分けられないので、因果までは言えません。

## 他の言語での声

日本語の録音から 7 言語で生成すると、本人との類似度は日本語の文を読ませたときよりさらに下がりました。指定どおりの言語で話せていて、書き起こしも生成に使った文とほぼ一致しています。

![eleven_v4 の ref + 7 言語の 8x8 コサイン類似度ヒートマップ。言語同士は 0.83〜0.92 だが、ref の行は 0.77〜0.86 と全体に低い](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/10-14-elevenlabs-ivc-heatmap-v4-multilingual.webp)

元の録音との類似度は、低い順に英語 (0.7703)、フランス語 (0.7802) で、最も高いのはドイツ語 (0.8587) でした。日本語も 0.8030 で、上の日本語の測定 (0.84〜0.85) より低く出ています。7 言語の文は 4.88〜6.56 秒と短く、短い音声で embedding が安定しにくいことも影響しているかもしれません。

言語同士の類似度は 0.88 前後で、日本語で文章を変えたとき (0.9639) より下がります。この低下には声の変化のほかに、言語ごとの音の体系の差と、測定に使ったモデルの言語の偏りが混ざります。

英語の音声です。

[音声を再生 (multilingual/en.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/10-14-elevenlabs-ivc-similarity/output/eleven_v4/multilingual/en.wav)

## 他人の声での使いどころ

他人の声を扱うなら、実質的に IVC が選択肢になります。ElevenLabs の声のクローンは 2 種類です。

- Professional Voice Cloning (PVC): 30 分以上の録音から作る高品質版。[公式の FAQ](https://elevenlabs.io/docs/product-guides/voices/voice-cloning) に「同意があっても他人の声はクローンできない」とあり、作れるのは本人の声だけ
- IVC: 短い録音から即時に作る方式。[作成時に「その声をクローンする権利と同意がある」ことの確認を求められます](https://elevenlabs.io/docs/eleven-creative/voices/voice-cloning/instant-voice-cloning)

IVC では「毎回同じ声が出るか」の心配は小さく、「本人にどこまで寄せられるか」が論点になります。次の 2 つで本人への近さが変わるかは、まだ測っていません。

1. 元の録音を公式推奨の 1〜2 分にする
2. 元の声に寄せる度合いの設定 `similarity_boost` を、既定の 0.75 から上げる

## 測り方

ElevenLabs については、[多言語の比較記事](https://zenn.dev/mohhh_ok/articles/2026-06-multilingual-voice-cloning-benchmark)で読み上げ内容の正確さ (文字誤り率 CER) を見ただけで、声の類似度は測っていませんでした。元の録音と生成に使った文は、[以前の記事](https://zenn.dev/mohhh_ok/articles/2026-08-fish-voice-clone-consistency)と同じものです。

- 元の録音: 自分の声 約 10 秒 (24kHz mono)
- IVC: API (`POST /v1/voices/add`) で録音 1 本から 1 つ作成。背景ノイズの除去は無し (`remove_background_noise=false`)。IVC の API には書き起こしの項目が無いので、渡していない。測定後に削除
- モデル: [公式の models ページ](https://elevenlabs.io/docs/overview/models)が最新のフラッグシップとして挙げる `eleven_v4`
- 生成の設定: `output_format=wav_24000`。声の設定 `voice_settings` は送らず既定値 (stability 0.5、similarity_boost 0.75、speaker boost on)。`seed` も指定しない
- 生成した音声: 同じ文 ×5、違う文 ×5、7 言語 ×1 の計 17 本。全件成功
- 類似度: 声の特徴を取り出すライブラリ resemblyzer の `VoiceEncoder` で、音声ごとに 256 次元の embedding を作り、コサイン類似度を計算
- 声の高さ: 音声解析ライブラリ librosa の `pyin`
- 言語判定: 音声認識の faster-whisper (small)
- 別人の基準: ElevenLabs のライブラリ音声 Shohei (日本語男性、クローンではない) で、同じ文を 1 本生成

測定コードと生成音声は [blog-examples](https://github.com/mohhh-ok/blog-examples/tree/main/2026/10-14-elevenlabs-ivc-similarity) に置いてあります。

## 測定の限界

数値は、次の範囲での目安として読んでください。

- 公式推奨の長さ (1〜2 分) で作った IVC と、`voice_settings` を既定値から変えた場合は測っていない
- 類似度の指標は resemblyzer の 1 つだけ。話者の特徴を主に捉えるが、何をしゃべっているかの影響を完全には除けない。元の録音との類似度は、常にこの差を含む
- resemblyzer の VoiceEncoder は英語中心のデータ (VoxCeleb 系) で学習されており、多言語の類似度には言語の偏りが混ざる
- 別人の基準はライブラリ音声 1 人分だけ。話者を増やした分布は取っていない
- 各条件 5〜7 本、1 日の測定。聴いた印象は私 1 人のもので、複数人での評価はしていない

## 参考

- [測定コード一式 (blog-examples)](https://github.com/mohhh-ok/blog-examples/tree/main/2026/10-14-elevenlabs-ivc-similarity)
- [ElevenLabs: Voice cloning](https://elevenlabs.io/docs/product-guides/voices/voice-cloning)
- [ElevenLabs: Instant Voice Cloning](https://elevenlabs.io/docs/eleven-creative/voices/voice-cloning/instant-voice-cloning)
- [ElevenLabs: Models](https://elevenlabs.io/docs/overview/models)
