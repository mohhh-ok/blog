---
title: "Apache 2.0 な多言語 voice clone OSS を Mac で試す（Qwen3-TTS / CosyVoice 2・3）"
emoji: "🗣️"
type: "tech"
topics: ["ai", "tts", "voiceclone", "cosyvoice", "qwen"]
published: true
---

短い録音から声をまねる voice clone のモデルのうち、商用利用できる Apache 2.0 の 3 つを、7 言語で比べました。3 つとも Mac で動きました。本命は Qwen3-TTS 0.6B-Base で、崩れたのは中国語だけでした。

## 結論

精度は、生成音声を文字に起こして数えた CER（文字誤り率。低いほど良い）で比べています。

- **そのまま使いやすい: Qwen3-TTS 0.6B-Base**。7 言語中 6 言語で CER 0.045 以下、前処理は不要です。中国語だけ CER 0.200 で、再検証が要ります
- **手を打てば使える: Fun-CosyVoice 3**。測った 7 言語すべてで声質が安定しています。日本語は漢字のまま入れると CER 0.250 に崩れますが、カタカナに変換し、さらに「は」を「わ」に置き換える前処理をすれば、0.045 まで改善できます
- **用途が限られる: CosyVoice 2**。日本語の CER は 0.023 で最小です。ただし、ドイツ語と中国語で声が女性化し、韓国語とフランス語で音声が異常に長くなりました

![7言語×4設定のCERヒートマップ](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/06-22-cer-heatmap.svg)

検証コード・生成音声・スコア JSON はすべて GitHub に公開しています。

https://github.com/mohhh-ok/blog-examples/tree/main/2026/06-22-tts-commercial-provider-comparison

## 用途別の選び方

| 要件 | おすすめ | 補足 |
|---|---|---|
| 日本語だけ | **Qwen3-TTS 0.6B-Base** | CER 0.045 で実用十分。導入が軽く、後から他言語や 1.7B-Base にも広げられる |
| 日本語 + 多言語、前処理なし | **Qwen3-TTS 0.6B-Base** | 中国語のみ要再検証 |
| 中国語が主体 | CosyVoice 3 | 中国語の CER 0.000。日本語も使うならカタカナ変換が必要 |
| 日本語専用で、CER の最後の 2% が惜しい | CosyVoice 2 | CER 0.023。依存解決の大変さとの天秤になる |
| 多言語の英語ナレーション、品質最優先 | ElevenLabs | 滑らかだが「元の声」感は薄い |
| 多言語、低コスト API、地政学リスク許容 | Fish Audio | 最安。ただしデータが中国本土を通過する想定で、B2B 用途は要確認 |

## 3 モデルの違い

GitHub リポジトリも、Hugging Face（HF）の weights（学習済みの重み）も、Apache 2.0 であることを確認しました。NOTICE / LICENSE の同梱を守れば、SaaS でも配信できます。

| モデル | リリース | 公式の対応言語 | 特徴 | Mac での実行 |
|---|---|---|---|---|
| **CosyVoice 2** | 2024-12 | 中 / 英 / 日 / 韓 / 広東語（言語をまたぐデモ） | 25Hz 改良版、日本語の品質が突出 | CPU |
| **Fun-CosyVoice 3** | 2025-12 | 中 / 英 / 日 / 韓 / 独 / 西 / 仏 / 伊 / 露（9 言語）+ 中国方言 18 以上 | 双方向ストリーミング 約 150ms | CPU |
| **Qwen3-TTS 0.6B-Base** | 2026-01 | 中 / 英 / 日 / 韓 / 独 / 仏 / 露 / 葡 / 西 / 伊（10 言語） | 3 秒の参照音声で voice clone、軽量 | MPS（Mac の GPU を使う仕組み） |

CosyVoice には、公式の MPS 対応がありません。Qwen3-TTS には、より大きい 1.7B-Base もあります（今回は未検証）。

## 測定結果

### 読み上げの正確さ（CER）

| モデル | 日 | 英 | 中 | 韓 | 仏 | 西 | 独 |
|---|---:|---:|---:|---:|---:|---:|---:|
| **CosyVoice 2** | **0.023** ★ | 0.000 | 0.000 | 0.024 | 0.324 ✕ | 0.165 | 0.875 ✕ |
| **CosyVoice 3** | 0.250 ✕ | 0.000 | 0.000 | 0.024 | 0.000 | 0.047 | 0.125 |
| **CosyVoice 3 + カタカナ変換** | **0.045** ★ | 未測 | 未測 | 未測 | 未測 | 未測 | 未測 |
| **Qwen3-TTS** | **0.045** ★ | 0.000 | 0.200 ⚠ | 0.024 | 0.000 | 0.000 | 0.000 |
| 参考: ElevenLabs（前回測定） | 0.020 | 0.000 | 0.120 | 0.020 | 0.000 | 0.000 | 0.000 |

★ = 商用採用可レベル、✕ = 採用不可、⚠ = 要再検証

### 声の高さ（F0）

F0（基本周波数）は声の高さです。参照音声の 104.9Hz との差が ±20Hz 以内なら、声質が保たれていると見ます。CER が良くても別人の声になることがあるので、両方を見る必要があります。

| モデル | 日 | 英 | 中 | 韓 | 仏 | 西 | 独 | 備考 |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| CosyVoice 2 | −8 | +4 | **+187** ⚠ | −30 | （重複） | （長尺） | **+185** ⚠ | 中国語・ドイツ語で女性化。（重複）は内容の重複、（長尺）は音声が長めという異常を示し、F0 差の数値は無い |
| CosyVoice 3 | +1 | +7 | −8 | +3 | +1 | +4 | +2 | すべて安定 |
| Qwen3-TTS | −5 | +1 | −2 | −5 | +6 | +34 | −7 | スペイン語だけやや高い |

### 検証条件

[前回の検証の仕組み](https://github.com/mohhh-ok/blog-examples/tree/main/2026/06-19-multilingual-voice-cloning-benchmark)を流用しました。

| 項目 | 値 |
|---|---|
| 参照音声 | 前回と同じ自分の声（24kHz モノラル、約 10 秒） |
| 参照テキスト | 「本日はお忙しい中お越しいただき…」業務報告風 |
| 生成テキスト | 7 言語ぶん、固有名詞なし |
| 文字起こし | faster-whisper large-v3 int8（CPU） |
| 主な指標 | CER |
| 補助の指標 | bigram Jaccard（2 文字単位の一致度。高いほど良い）、F0 |
| 実行環境 | macOS Apple Silicon M2 24GB |
| CosyVoice 2/3 | CPU 推論 |
| Qwen3-TTS | MPS 推論（`device_map="mps"` / `dtype=torch.float32` / `attn_implementation="sdpa"`） |

全モデルに渡した参照音声は、この 1 本だけです。

なお、Zenn では音声のインライン再生ができないため、音声はリンク先 (別タブ) での再生になります。インラインで聴き比べたい場合は[ブログ版](https://mohhh-ok.github.io/blog/posts/2026/06-22-aiapache-20%E3%81%AA%E5%A4%9A%E8%A8%80%E8%AA%9Evoice-clone-oss%E3%82%92mac%E3%81%A7%E8%A9%A6%E3%81%99cosyvoice-23qwen3-tts/)をどうぞ。

[音声を再生 (ref.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-19-multilingual-voice-cloning-benchmark/reference/ref.wav)

## 日本語の聴き比べ

漢字のまま入れて使えるのは、CosyVoice 2 と Qwen3-TTS です。

期待テキスト: 皆さん、こんにちは。本日は新しい機能についてご紹介します。どうぞよろしくお願いいたします。

### CosyVoice 2（bigram 0.93 / CER 0.023）

[音声を再生 (cosyvoice2/ja.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-22-tts-commercial-provider-comparison/output/cosyvoice2/ja.wav)

Whisper 書き起こし: 「皆さんこんにちは 本日は新しい機能についてご紹介します どうぞよろしくお願いいたします」

句読点が落ちただけで、音節は完全に揃っています。ElevenLabs（CER 0.020）と並ぶレベルです。

### CosyVoice 3（bigram 0.50 / CER 0.250）

[音声を再生 (cosyvoice3/ja.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-22-tts-commercial-provider-comparison/output/cosyvoice3/ja.wav)

Whisper 書き起こし: 「皆さんこんちいっかいマロは新しい機能についてご誠意しますどうぞよろしくお願いいたします」

「こんにちは」が「こんちい」、「本日は」が「いっかいマロは」、「紹介」が「誠意」に崩れています。漢字のままでは使えないので、後述のカタカナ変換が要ります。

### Qwen3-TTS（bigram 0.86 / CER 0.045）

[音声を再生 (qwen3_tts/ja.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-22-tts-commercial-provider-comparison/output/qwen3_tts/ja.wav)

Whisper 書き起こし: 「皆さんこんにちは 本日は新しい機能についてご紹介しますどうぞよろしくお願いいたします」

こちらも句読点が落ちただけです。CosyVoice 2 との CER の差は 200 文字で 4 文字ほどで、Whisper の認識揺れと同程度です。聴感上は区別できません。

精度に実質の差がないので、選ぶ決め手は他の点になります。Qwen3-TTS は次の点で有利です。

- `pip install qwen-tts` だけで入る。CosyVoice は git clone、サブモジュール、古い版の setuptools と numpy の固定が要る
- transformers 風の素直な API で使える。CosyVoice は最適化オプションを手動で切り、動作に要る Matcha-TTS の場所を `sys.path` に設定する必要がある
- Mac の GPU で動く
- 後から他言語に広げやすい。CosyVoice 2 はドイツ語・中国語・フランス語で破綻している

日本語だけの用途でも、Qwen3-TTS を選ばない理由はほぼ無い、というのが正直な評価です。

## CosyVoice 3 の日本語対策

日本語が崩れる原因は、入力テキストの前処理が漢字を中国語と誤判定するバグです。日本語で使うなら、カタカナへの変換を必ず入れてください。

判定しているのは `cosyvoice/utils/frontend_utils.py` の `contains_chinese()` です。

```python
chinese_char_pattern = re.compile(r'[一-鿿]+')

def contains_chinese(text):
    return bool(chinese_char_pattern.search(text))
```

`一-鿿` は CJK Unified Ideographs という文字の範囲で、日本語の常用漢字もすべて入っています。

`cosyvoice/cli/frontend.py` では、こう使われています。

```python
if contains_chinese(text):
    text = self.zh_tn_model.normalize(text)  # 中国語テキスト正規化
    text = text.replace(".", "。")
    text = text.replace(" - ", "，")          # 中国語句読点
    texts = list(split_paragraph(..., "zh", ...))  # zh で段落分割
else:
    text = self.en_tn_model.normalize(text)
    ...
```

そのため、漢字を含む日本語は丸ごと中国語用の処理に回されます。

モデル本体にも漢字を中国語的に読む偏りがあり、`contains_chinese` を差し替えるだけでは直りません。漢字をカタカナに変え、助詞の「は」を「わ」にする、次の手順が必要です。

```python
def cosyvoice3_ja(text_kanji):
    # 1. kanji → katakana (pyopenjtalk / pykakasi)
    target_kana = to_katakana(text_kanji)
    # 2. は → わ 音節置換 (主題助詞・挨拶末尾)
    target_kana = wa_substitute(target_kana)
    # 3. prompt_text に <|endofprompt|> を前置 (ref_text は kanji のまま OK)
    prompt_text = f"<|endofprompt|>{REF_TEXT}"
    return cosy.inference_zero_shot(target_kana, prompt_text, ref_path)
```

これで CER 0.045 / F0 差 −4Hz まで改善します。

使うときは、次の 2 点にも注意してください。

- `inference_cross_lingual` にカタカナを渡すと CER は 0.000 になるが、F0 が 265Hz になり、声が完全に女性化する
- 生成のたびに結果が揺れる。同じ参照音声・指示文・テキストで 3 回試しても、CER は 0.125〜0.458 と変動した

11 通りの条件で切り分けた表は [cosyvoice-notes.md](https://github.com/mohhh-ok/blog-examples/blob/main/2026/06-22-tts-commercial-provider-comparison/cosyvoice-notes.md) にあります。このバグは、日本語の判定を足す修正を開発元に送る価値があると思います。

## 他言語の結果

### ドイツ語・フランス語・スペイン語

3 言語とも、Qwen3-TTS が CER 0.000 で最良でした。CosyVoice 2 は、ドイツ語とフランス語では採用できません。

ドイツ語で聴き比べます。

**CosyVoice 2**（CER 0.875、ほぼ別物）:

[音声を再生 (cosyvoice2/de.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-22-tts-commercial-provider-comparison/output/cosyvoice2/de.wav)

**CosyVoice 3**（CER 0.125、概ね言えているが訛りあり）:

[音声を再生 (cosyvoice3/de.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-22-tts-commercial-provider-comparison/output/cosyvoice3/de.wav)

**Qwen3-TTS**（CER 0.000、完璧）:

[音声を再生 (qwen3_tts/de.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-22-tts-commercial-provider-comparison/output/qwen3_tts/de.wav)

### 中国語

中国語が主体なら、CER 0.000 で声質も保たれた CosyVoice 3 が安全です。

Qwen3-TTS は、3 モデルで唯一、中国語の読みが崩れました。

期待テキスト: 大家好，今天我将为大家介绍一项新功能，感谢您的参与。

[音声を再生 (qwen3_tts/zh.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-22-tts-commercial-provider-comparison/output/qwen3_tts/zh.wav)

Whisper 書き起こし: 「大家好,今天我再为大家介绍一款新货的感谢您的参与」

`一项新功能`（新機能）が `一款新货`（新商品）に化けています。Whisper の誤りというより、生成音声が本当に「新货」と発音している可能性が高そうです。日本訛りの中国語が再現され、別の単語に聞こえたとすれば説明がつきます。

切り分けには、1.7B-Base での再実行、中国語ネイティブの参照音声での生成、生成ごとの揺れの確認が必要ですが、いずれも未検証です。

CosyVoice 2 は CER 0.000 ですが、声が成人女性の高さになり、完全に別人です。

[音声を再生 (cosyvoice2/zh.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-22-tts-commercial-provider-comparison/output/cosyvoice2/zh.wav)

### CosyVoice 2 の異常

CosyVoice 2 を日本語と英語以外で使うなら、CER だけでなく声の高さと音声の長さも確かめてください。

| 言語 | 全長 | 発話 | 無音 | F0 差 | 異常 |
|---|---:|---:|---:|---:|---|
| 日本語 | 8.2s | 5.7s | 2.5s | −8 | 正常 |
| 英語 | 10.7s | 7.8s | 3.0s | +4 | 正常 |
| 中国語 | 7.6s | 4.9s | 2.7s | **+187** | 女性化 |
| 韓国語 | **20.0s** | 18.4s | 1.6s | −30 | 長尺（内容重複の疑い） |
| フランス語 | **16.7s** | 8.5s | **8.1s** | （重複） | 長い無音 + 重複 |
| スペイン語 | 12.2s | 7.9s | 4.3s | （長尺） | やや長め |
| ドイツ語 | **19.2s** | 15.2s | 4.0s | **+185** | 長尺 + 女性化 |

同じ参照音声でも、他の 2 モデルに女性化は出ていないので、CosyVoice 2 固有の問題です。25Hz の改良前モデルである一面が、多言語への拡張で足を引っ張ったと推測しています。

## 元の声らしさ

元の声らしさを残したいなら、ElevenLabs より Qwen3-TTS や CosyVoice 3 の方が向いている可能性が高いです。CER では Qwen3-TTS と ElevenLabs は同等に見えますが、英語を聴くと別物でした。

**ElevenLabs（前回の音声）**: 英語ネイティブ風に滑らかで、元の声の癖が薄まる

[音声を再生 (elevenlabs/en.mp3)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-19-multilingual-voice-cloning-benchmark/output/elevenlabs/en.mp3)

**Qwen3-TTS**: 元の音色を保ったまま英語を話す。若干カタコト寄り

[音声を再生 (qwen3_tts/en.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-22-tts-commercial-provider-comparison/output/qwen3_tts/en.wav)

**CosyVoice 3**: こちらも元の声質を保つ寄り

[音声を再生 (cosyvoice3/en.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-22-tts-commercial-provider-comparison/output/cosyvoice3/en.wav)

Qwen3-TTS と CosyVoice 3 は、「日本語訛りの英語を喋る自分」がそのまま再現される感覚です。この 2 つと ElevenLabs のどちらが良いかは、用途で決まります。

- 訛りの無い綺麗な英語ナレーションが欲しい → ElevenLabs
- 「ユーザー自身の声」が売りの SaaS → Qwen3-TTS / CosyVoice 3

これは聴いた印象です。声の類似度は ECAPA-TDNN の cosine similarity などで測るのが本道ですが、今回は F0 の差で間接的に見ただけです。

## 運用コスト

常時起動なら、月 30 万リクエストあたりから自社運用が Fish Audio の API より安くなります。月 1 万リクエストなら API の方が安く済みます。非同期でまとめて処理できるなら、どの規模でも自社運用が安い計算です。

以下は、Cloud Run の L4 GPU（東京リージョン、Tier 1）を前提にした試算です。3 モデルとも 0.5B〜0.6B クラスなので、コストはほぼ同等です。

### 常時起動の場合

最小インスタンス数（min-instances）を 1 に固定し、月 $756 をリクエスト数で割りました。

| 月間リクエスト | 1 件あたり |
|---:|---:|
| 10,000 | 11.4 円 |
| 30,000 | 3.8 円 |
| 100,000 | **1.14 円** |
| 300,000 | **0.38 円** |
| 500,000 | **0.23 円** |

### API との比較

200 文字（音声 7 秒）を 1 件とした比較です。自社運用は、処理している時間だけの費用です。

| 提供元 | 1 件あたり | 6 件同時の自社運用との比 |
|---|---:|---:|
| ElevenLabs Scale | 3.6〜6 円 | **140〜240 倍** |
| Cartesia PAYG（従量課金） | 1.5 円 | 60 倍 |
| Fish Audio S2 Pro | 0.45 円 | 18 倍 |
| Cloud Run L4、1 件ずつ | 0.15 円 | 6 倍 |
| **Cloud Run L4、6 件同時** | **0.025 円** | （基準） |

「TTS のコストが高いから機能を制限しよう」という制約は、この構成なら原則消えます。

### 試算の内訳

L4 は、最小でも vCPU 4 とメモリ 16 GiB がセットで必要です。

| 項目 | 単価 | 最小構成 |
|---|---:|---|
| GPU（L4、ゾーン冗長なし） | $0.000187 / 秒 | 1 |
| vCPU（インスタンス課金） | $0.000018 / 秒 | 4 |
| メモリ | $0.000002 / GiB 秒 | 16 |
| **合計** | **$0.000291 / 秒** | ≈ **$1.05 / 時、$756 / 月**（常時 1 台） |

RTF（音声の長さに対する処理時間の比）は、公式の H100 での値 0.288 から、L4 では 0.5〜0.7 と推定しました。同時処理は 6 件までとして試算しています。

| 条件 | 1 件の処理時間 | 1 件（ドル） | 1 件（1 ドル 150 円） |
|---|---:|---:|---:|
| 1 件ずつ、RTF 0.7（悲観） | 4.9 秒 | $0.00143 | **0.21 円** |
| 1 件ずつ、RTF 0.5（中央） | 3.5 秒 | $0.00102 | **0.15 円** |
| 6 件同時、RTF 0.5 | 0.58 秒 | $0.00017 | **0.025 円** |

詳細は [qwen3-tts-notes.md](https://github.com/mohhh-ok/blog-examples/blob/main/2026/06-22-tts-commercial-provider-comparison/qwen3-tts-notes.md) を参照ください。

## 導入時の注意点

動作環境の完全なセットアップ手順は [envs/](https://github.com/mohhh-ok/blog-examples/tree/main/2026/06-22-tts-commercial-provider-comparison/envs) に残しています。以下は詰まった点です。

### Qwen3-TTS

- 公式 README は CUDA + FlashAttention 2 が前提だが、Mac の MPS でも動く
- `dtype=torch.float32` が必須。`bfloat16` / `float16` では voice clone の計算結果が NaN になる（[issue #333](https://github.com/QwenLM/Qwen3-TTS/issues/333)）
- `attn_implementation="sdpa"` を明示する。FlashAttention 2 は CUDA 専用
- `Qwen/Qwen3-TTS-Tokenizer-12Hz` のダウンロードは推論には不要。0.6B-Base / 1.7B-Base に同梱されている（最初に落としたら無駄でした）
- `sox: command not found` の警告は無視してよい

### CosyVoice 2/3 共通

- Python の仮想環境の名前は `cosyvoice-venv` などにする。`cosyvoice` だと、大文字小文字を区別しない APFS で、後から `git clone` する `CosyVoice` と衝突する
- 仮想環境に `setuptools<76` を入れ、`--no-build-isolation` を付ける。setuptools 82 以降は `pkg_resources` が削除され、`openai-whisper==20231117` の setup.py を読み込めない
- `numpy==1.26.4` を先に固定する。numpy 2.x では pyworld 0.3.4 が壊れる
- vLLM / TensorRT 系の最適化は Mac で動かないので切る（`load_vllm=False`, `load_trt=False`, `fp16=False`）

### CosyVoice 3

- `<|endofprompt|>` トークンが必須（`CosyVoice3LM` クラスで検査される）。`example.py:76` の形式で、指示文（system prompt）を前に置く
- Qiita や note で見る「`<|endofprompt|>` を `tts_text` の末尾に付ける」「漢字のまま入力」は、CosyVoice 2 の API を想定した書き方。3 で同じ書き方をすると CER 1.364 で完全に崩壊する（Qiita や note の著者は 2 を使っていた可能性がある）

## 中国製モデルのリスク

3 モデルとも Alibaba 発ですが、weights をダウンロードして自前の GPU で推論する限り、生成データが中国側に流れることはありません。

それでも残るリスクは 3 つです。

1. weights の配布元（HuggingFace / ModelScope）の規制
2. 「中国製 AI を採用しない」という顧客の調達基準
3. 米国の輸出規制で、Qwen / CosyVoice 系が将来 Entity List（取引制限リスト）に入る可能性

対策は、weights を社内の保管場所に複製しておくことと、契約や構成図に「ローカル推論で中国サーバに通信しない」と明記することです。

Alibaba Cloud の **DashScope API** 経由で使う場合は別です。音声とテキストが中国本土のサーバを通過し、PIPL（中国の個人情報保護法）の対象になります。金融 / 官公庁 / 防衛 / 通信を顧客に含む B2B SaaS では調達基準で弾かれる可能性が高く、自社運用一択かと思います。

## 他の選択肢との比較

[前回の記事](https://mohhh-ok.github.io/blog/posts/2026/06-20-ai10%E7%A7%92%E9%9F%B3%E5%A3%B0%E3%81%A77%E8%A8%80%E8%AA%9E%E3%82%BC%E3%83%AD%E3%82%B7%E3%83%A7%E3%83%83%E3%83%88%E7%94%9F%E6%88%90%E6%AF%94%E8%BC%83f5xttsopenvoiceelevenlabs/)では F5-TTS / XTTS-v2 / OpenVoice v2 / ElevenLabs を 7 言語で比べ、総合 1 位は ElevenLabs、OSS の首位は XTTS-v2 でした。ただ、商用 OK・多言語・日本語が動く・自社運用できる、をすべて満たすものは事実上ありませんでした。

- **XTTS-v2（CPML）**: Coqui の解散で商用ライセンスの発行主体が消滅し、本番採用できない
- **F5-TTS（CC-BY-NC）**: 商用 NG。社内ツールも「業務利益に貢献するなら商用」とみなす解釈が一般的
- **Fish Speech の公開 weights（CC-BY-NC-SA）**: 同上
- **OpenVoice v2（MIT）**: 商用 OK だが、日本語の品質が一段落ち、ドイツ語は構造的に不可
- **ElevenLabs**: 商用 OK の API だが、単価が高く、登録できる声の数に上限がある

今回の 3 モデルは、この穴を埋める候補として調べたものです。

## 参考

以下はAIが参照したと思われるサイトです。検証しておりませんので、そのつもりでご参照いただければ幸いです。

- CosyVoice (2/3 共通): [GitHub](https://github.com/FunAudioLLM/CosyVoice)
- Fun-CosyVoice 3 weights: [HF](https://huggingface.co/FunAudioLLM/Fun-CosyVoice3-0.5B-2512)
- Qwen3-TTS: [GitHub](https://github.com/QwenLM/Qwen3-TTS) / [HF Models](https://huggingface.co/Qwen) / [公式 blog](https://qwen.ai/blog?id=qwen3tts-0115)
- Qwen3-TTS 技術レポート: [arXiv:2601.15621](https://arxiv.org/abs/2601.15621)
- Cloud Run pricing: [Google Cloud](https://cloud.google.com/run/pricing)
- 06-20 の前回記事: [10秒音声で7言語ゼロショット生成比較](https://mohhh-ok.github.io/blog/posts/2026/06-20-ai10%E7%A7%92%E9%9F%B3%E5%A3%B0%E3%81%A77%E8%A8%80%E8%AA%9E%E3%82%BC%E3%83%AD%E3%82%B7%E3%83%A7%E3%83%83%E3%83%88%E7%94%9F%E6%88%90%E6%AF%94%E8%BC%83f5xttsopenvoiceelevenlabs/)
