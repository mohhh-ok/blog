---
title: "【AI】TTSの誤読を全文かな化で潰したらイントネーションが崩れたので代替TTSを探す"
pubDate: 2026-08-24
categories: ["TTS"]
---

こんにちは、フリーランスエンジニアのmohです。この記事はほとんどAIが書いたものを、私が加筆修正しています。検証不十分な部分もあるかと思いますが、ご容赦ください。ご指摘等ございましたら、Github issueか、Xでお願いいたします。

Qwen3-TTS の漢字の誤読をなくすため、読み上げる文を全文かなにしたところ、イントネーションが崩れました。自分で動かす版（self-host 版）を、同じ系統のモデルを事業者が運用する API（マネージド版）に替えても、崩れ方は変わりませんでした。漢字かな交じりの文のまま、誤読した語だけ読みを指定できる TTS が複数あります。

## 結論

- **全文かな化は勧めません。** 誤読は消えますが、イントネーションが不自然になります。Qwen3-TTS では、self-host 版でもマネージド版でも同じでした。
- **誤読は、語ごとの読み指定で直せます。** Fish Audio では、誤読した「東雲」を phoneme タグ（発音を指定するタグ）で正しく読ませられました。
- **読みの確認に、whisper の通常の書き起こしは使えません。** 誤読した音声も、正しい漢字に直して書き起こすことがあります。カタカナで音のまま書き起こし、最後は耳で確かめます。

## 読みを指定できる TTS

調べた中では、次のサービスに読みを指定する機構がありました。

| サービス | 方式 | アクセント指定 |
|---|---|---|
| Amazon Polly | SSML phoneme (`x-amazon-yomigana` / `x-amazon-pron-kana`) | 可 (pron-kana) |
| Google Cloud TTS | SSML phoneme (`alphabet="yomigana"`) | 可 |
| Azure Speech | SSML phoneme + custom lexicon | 日本語 (ja-JP) 用の発音記号の定義あり |
| Fish Audio | インライン phoneme タグ (OpenJTalk 式ローマ字) | 可 |
| MiniMax | pronunciation_dict (辞書型) | 不可 |
| ElevenLabs | pronunciation dictionary (辞書型) | 別の表記に置き換える方式 (alias) では不可 |

SSML は、読み上げ方を指定するマークアップです。Polly なら `<phoneme alphabet="x-amazon-yomigana" ph="ひろかず">浩一</phoneme>` のように書けます。

- **文中にタグを書く型**: 出てくる箇所ごとに指定できるので、同じ表記で読みが違う語にも対応できます。Polly / Google / Fish Audio はアクセントまで指定できます。
- **辞書型**: 語単位でまとめて置き換えます。かな置換と同じで、アクセントを指定できない弱点が残ります。

同じ表記を読み分けたい場合や、アクセントも直したい場合は、タグを書く型が候補になります。

## Fish Audio での結果

Fish Audio の S2.1 系を試しました。見本の音声を API に渡すだけで、その声で読み上げられます。「東雲」を「ヒガシクモ」と誤読したので、phoneme タグで読みを指定しました。

```text
<|phoneme_start|>shi0no1no1me1<|phoneme_end|>
```

OpenJTalk 式のローマ字に、ピッチアクセントの数字を添える記法です。数字の振り方は暫定で、規則の確定はこれからです。

結果は「シノノメ」と正読でした。タグの文字列が読み上げられることもなく、読みを指定しない版との音声の長さの差は 0.14 秒以内でした。ドキュメントには旧モデルの対応しか明記がありませんでしたが、S2.1 系の API でも効くことを実機で確認できました。

指定した語以外は漢字かな交じりのままなので、全文かな化と違い、イントネーションを保ったまま読みだけ直せます。数字・時刻・金額・割合（「14時30分」「4,980円」「96.5%」）や英字略語は、素の表記のままで正読でした。

## 漢字の読み精度

常用漢字の読み精度ベンチ [JKYB-Parakeet Edition](https://zenn.dev/parakeet_tech/articles/936532be817118)（13,536 文、TTS 41 モデル実測）では、漢字文を正しく読める率が 60% 台から 95% 超までばらつきます。抜粋です。

- Paratts v1: 95.3%
- VOICEVOX: 93.9%
- Gemini 3.1 Flash TTS: 93.7%
- MiniMax Speech 2.8 HD: 92.2%
- Fish Audio S2 Pro: 89.4%
- ElevenLabs v3: 88.1%
- Qwen3-TTS 1.7B Base: 72.2%

私が使っている Qwen3-TTS 1.7B Base は、上位に 16〜23 ポイント劣ります。誤読の多さは TTS 全般の宿命ではなく、Qwen3-TTS が読みに弱かったのです。

このベンチは 1 位の Paratts のベンダー自身によるものなので、その点は割り引く必要があります。ただ、手法とデータは公開されており、相対比較には使えます。

ベンチの記事も書いているとおり、誤読ゼロの TTS は存在しません。選ぶときは、誤読率の水準と、出た誤読を直す手段の有無を見ます。

## 全文かな化で崩れる理由

[前回の記事](/blog/posts/2026/08-16-aiqwen3-ttsは日本語に英数字が混ざると失敗する発音崩壊とeos不発hang/)では、英数字が混ざると発音が崩壊する問題に、TTS の直前に LLM で英数字をカタカナに置き換えて対処しました。発音崩壊と、生成が終わらなくなる問題（hang）にはうまく働きました。

ただ、漢字の読みは TTS 任せのままで、「14時」が「じゅうじ」になることがありました（whisper の書き起こしが「10時」相当になることを、複数回の生成で確認）。そこで、漢字も英数字もない完全なかな表記にしてから渡すようにしました。誤読は消えましたが、本番に出したあとで聴くと、イントネーションが不自然でした。

まず、自分で動かしている Qwen3-TTS 1.7B Base の性能を疑いました。そこで、見本の音声とテキストを完全に同一にして、同じ系統のマネージド版と聴き比べました。

- **漢字入力**: イントネーションは自然。ただし誤読は出る（実例: 「東雲」→「とううん」）
- **かな入力**: イントネーションが不自然。self-host とマネージドで有意差なし

全文かなは、TTS が学習した文の傾向から外れていて、アクセントを決める手掛かりまで消してしまいます。この構造の問題なので、エンジンを替えても直りません。

## 読みの検証方法

### 通常の書き起こしの死角

Fish Audio の「ヒガシクモ」という誤読を、私は最初、正読と判定していました。whisper-1 の書き起こしが「東雲」だったからです。

whisper のような音声認識は、文脈から正しい表記に綴り直すので、漢字語の誤読を隠します。一方、「14時」のような数字の誤読は書き起こしに出ます。半分だけ機能する検証は、全く機能しない検証より信じてしまうぶん、たちが悪いです。

### カタカナでの書き起こし

読みを確かめるときは、音のままカタカナで書き起こさせます。gpt-4o-transcribe に次のプロンプトを付けると、「ヒガシクモ」がそのまま出てきました。

```text
発音を聞こえたとおりカタカナのみで書き起こす。漢字とひらがなは使用禁止。
```

入力は 16kHz mono の mp3 への変換が必要でした。44.1kHz の wav は `unsupported_format` で弾かれます。

### 耳での確認

全文かな化の導入時にイントネーションの崩れを見抜けなかったのは、whisper の書き起こしの CER（文字誤り率）だけで検証していたからです。CER はイントネーションを測れません。最後は耳で確かめます。

## 誤読への対処手順

1. 全文かな化をやめ、漢字かな交じりの文を渡す。
2. 使っている TTS に読みを指定する機構がなければ、phoneme 指定を持つ TTS への乗り換えを検討する。私が使っている Qwen3-TTS には、この機構がない。
3. カタカナの書き起こしで誤読を探し、誤読した語だけ読みを指定する。
4. イントネーションを耳で確かめる。

## 参考

- [JKYB-Parakeet Edition: TTS の常用漢字読み精度ベンチ (zenn)](https://zenn.dev/parakeet_tech/articles/936532be817118)
- [Amazon Polly: phoneme タグ (x-amazon-yomigana / x-amazon-pron-kana)](https://docs.aws.amazon.com/polly/latest/dg/phoneme-tag.html)
- [Google Cloud TTS: 日本語 phoneme (yomigana)](https://docs.cloud.google.com/text-to-speech/docs/phonemes)
- [Azure Speech: SSML の発音指定と custom lexicon](https://learn.microsoft.com/en-us/azure/ai-services/speech-service/speech-synthesis-markup-pronunciation)
- [Fish Audio: fine-grained control (インライン phoneme タグ)](https://docs.fish.audio/developer-guide/core-features/fine-grained-control)
- [前回記事: Qwen3-TTSは日本語に英数字が混ざると失敗する](/blog/posts/2026/08-16-aiqwen3-ttsは日本語に英数字が混ざると失敗する発音崩壊とeos不発hang/)
