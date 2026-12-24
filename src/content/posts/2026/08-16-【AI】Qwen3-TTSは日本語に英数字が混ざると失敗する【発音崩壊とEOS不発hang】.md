---
title: "【AI】Qwen3-TTSは日本語に英数字が混ざると失敗する【発音崩壊とEOS不発hang】"
pubDate: 2026-08-16
categories: ["TTS"]
---

こんにちは、フリーランスエンジニアのmohです。この記事はほとんどAIが書いたものを、私が加筆修正しています。検証不十分な部分もあるかと思いますが、ご容赦ください。ご指摘等ございましたら、Github issueか、Xでお願いいたします。

Qwen3-TTS を self-host していて、日本語スクリプトに英数字が混ざると起きる問題を2種類踏みました。1つは英字の発音の崩壊、もう1つは、特定のテキストを投げたときだけログを一切吐かずに固まり続ける hang です。2つは別々の問題ですが、対処はどちらも「TTS 直前のテキスト置換」に収束しました。

## 結論

- **発音の崩壊（品質の問題）**: 英字の単語や略語の発音が崩れる。TTS に渡す直前に、LLM で英字をカタカナ読みに置換すると収まった
- **hang（安定性の問題）**: 生成の終わりを示す EOS トークンが出ず、呼び出し側の timeout まで返ってこない。上流の既知 issue 2本（318 / 118）の複合だった
- **hang の本命の対処**: 置換の対象を数字・カンマまで広げ、文字種の混在を入力から消す
- **hang の安全弁**: `generate_voice_clone()` に `max_new_tokens`（生成するトークン数の上限）と `eos_token_id`（終わりとみなすトークンの番号）を渡す。555秒で timeout していた処理が、45.4秒で完走した

self-host するなら、`max_new_tokens` の上限は最初から入れておくべきです。

## 症状

モデルは Qwen3-TTS-12Hz-1.7B で、GPU は L4 です。

### 発音の崩壊

日本語スクリプトに streaming、API、OOM のような英字の単語・略語が混ざると、そこの発音が崩壊します。

### ログの出ない hang

TTS の処理だけが555秒の timeout まで返ってこず、HTTP 500（`request timeout`）で落ちます。

ログには `TTS: starting generation` と、transformers が出す `Setting pad_token_id to eos_token_id:2150` までは記録されていました。その後は idle shutdown までの35分間、ログが1行も出ていません。

GPU インスタンスは maxScale=1 / concurrency=1 で回しているので、retry も `no available instance` で即 abort します。同じ構成だと、再試行は実質届きません。

## 対処1: 英数字の読みへの置換

TTS に渡す直前に、LLM で英数字をカタカナ読みに置換します。スクリプトはユーザー入力なので、「英語禁止」と縛るわけにはいきませんでした。

| 対象 | 置換の例 |
|---|---|
| 英字 | streaming → ストリーミング、API → エーピーアイ |
| 数字（助数詞・単位と一体で読む） | 4980円 → ヨンセンキュウヒャクハチジュウエン、1.5倍 → イッテンゴバイ、12:30 → ジュウニジサンジュップン |
| 桁区切りカンマ（読みに含めて消す） | 4,980円 → ヨンセンキュウヒャクハチジュウエン |
| 電話番号や型番など、桁読みが不自然なもの | 1字ずつの読みにする |

英字だけの置換では足りません。発音の崩壊はそれで収まりましたが、hang は置換を通した後のテキストで起きました。さらに、対処2の安全弁を入れた後の運用でも、「4,980円」のような桁区切りカンマ入りの数字が引き金になり、生成が崩壊するケースが実ジョブで出ました。

### LLM が失敗したときの備え

LLM の置換は、失敗したら元のテキストのまま通す作りにしています。そのままでは、LLM が落ちた瞬間に、崩壊の引き金になる文字が素通りします。

そこで、引き金になると実証済みの桁区切りカンマだけは、LLM の手前で正規表現により除去します。対象は「数字 + カンマ + ちょうど3桁」だけです。次の2つは、消すと意味が変わるので正規表現では触りません。

- 「1,2」のような列挙
- 小数点（4.5 → 45 になる）。LLM の読みへの置換に任せる

## 対処2: 生成の上限と EOS 候補の指定

置換をすり抜けた入力に備えて、`generate_voice_clone()` の呼び出しに引数を2つ足します。

```python
wavs, sr = model.generate_voice_clone(
    text=text,
    language=language,
    ref_audio=str(ref_audio_path),
    max_new_tokens=1200,          # issue 318 対策: 強制的な上限で打ち切る
    eos_token_id=[2150, 2157],    # issue 118 対策: EOS候補を複数に広げる
)
```

1200 は、Qwen3-TTS-12Hz が1秒の音声を 12 codec token で表現することから逆算した値で、100秒が生成の上限になります。issue 318 の推奨（30秒 × frame rate = 360 token）よりだいぶ緩めですが、実運用のスクリプト長との兼ね合いで決めました。

qwen-tts 側のデフォルトは 2048 token（170秒相当）です。L4 の生成速度だと、EOS が出ないまま呼び出し側の timeout を超えるので、明示的に下げる必要がありました。

### 効果

同じ入力（text_len=102）で再実行したログです。

```
TTS: fetching ref audio
TTS: starting generation lang=ja text_len=102
TTS: generation finished samples=192000 sr=24000   ← 前回はここが出なかった
TTS: writing wav to /tmp/...
TTS: uploading to gs://...
TTS: upload finished
TTS: infer() returning
```

| 項目 | 対処前 | 対処後 |
|---|---|---|
| TTS の処理 | 555秒で timeout | 45.4秒で完了 |
| `TTS: generation finished` ログ | 出ない | 出る |
| レスポンス | HTTP 500（`request timeout`） | HTTP 200 で完走 |
| 生成音声 | なし | 192000 samples @ 24kHz = 8.0秒（102文字分の妥当な発話速度） |
| 後段（lipsync/matting/encode） | 到達せず | 全て完走（合計739秒） |

後述の fal.ai の H100 では25秒だったので、差は1.8倍です。L4 の名目性能比（H100 の1/3〜1/5）からするとむしろ小さく、EOS がかなり早い段階で選ばれていることを示唆します。

### 限界

この引数は、EOS が出ない問題そのものを直していません。上限に達したら強制的に打ち切るだけなので、hang が「末尾の切れた音声が静かに返ってくる」という見えにくい障害に変わったとも言えます。だから、対処1で入力から混在を消すほうが本命です。

issue 318 は2026-08の確認時点で OPEN のままです。将来根本修正が入れば明示指定は外せるかもしれませんが、当面は安全側に倒して残す予定です。

### fork が不要な理由

qwen-tts 0.1.1 では、ライブラリが知らない引数も、下流の transformers の `generate()` までそのまま通ります。呼び出しの流れを簡略化するとこうです。

```python
# qwen-tts 0.1.1 の構造を簡略化したもの
def generate_voice_clone(self, text, ref_audio, **kwargs):
    gen_kwargs = self._merge_generate_kwargs(**kwargs)
    return self.model.generate(**gen_kwargs)

def _merge_generate_kwargs(self, **kwargs):
    merged = dict(kwargs)           # 未知のkwargsを先に全部取り込む
    merged["do_sample"] = ...       # 正規パラメータ側で個別に上書き
    merged["max_new_tokens"] = ...  # (eos_token_id は正規パラメータの一覧に無い)
    return merged
```

`_merge_generate_kwargs` は、渡された引数をまず全部辞書に取り込み、そのあと `do_sample` や `top_k` といった正規パラメータだけを上書きします。`eos_token_id` は正規パラメータの一覧に無いので、渡した値が生き残ります。

下流の `generate()` での `eos_token_id` の型注釈は `Optional[int]` ですが、実装は `is not None` を見るだけなので、list も渡せます。

おかげで Docker patch も fork も monkey-patch も無しで済みました。上流の update に追随するコストがゼロなのが一番のメリットです。

## hang の原因

上流の issue に、まさにこれというものが2本ありました。

### issue 318: 文字種の混在

[Qwen3-TTS issue 318](https://github.com/QwenLM/Qwen3-TTS/issues/318) は、Thai + Latin/CJK/Cyrillic/Korean などが混在するテキスト（mixed-script）で、`generate_voice_clone()` が30分以上 hang するという報告です。環境は qwen-tts 0.1.1 / transformers 4.57.3 / L20 GPU です。

CPU 使用率90%のままログは無音です。最低限の2トークン（`min_new_tokens=2`）を生成した後も EOS が選ばれず、無限ループします。**同じ (text, ref_audio, seed) なら毎回再現する決定論的な挙動**です。上流の推奨対処は「呼び出し側で `max_new_tokens` に上限を設定して、EOSが出なくてもクリーンに打ち切れ」でした。

私の hang したテキストも、これに該当していました。英字は置換済みでしたが、「カタカナ + 半角スペース + 半角数字」が混在していたからです。

### issue 118: L4 での EOS 未生成

[Qwen3-TTS issue 118](https://github.com/QwenLM/Qwen3-TTS/issues/118) は、**NVIDIA L4 (22GB)** / transformers 4.57.3 / torch 2.10.0+cu126 / CUDA 12.6 という、私の環境とほぼ同じ構成での報告です。0.5%（1/200）の頻度で EOS が生成されず、`max_new_tokens` まで走り続けます。

コミュニティの回避策は、EOS 候補を単独の `2150` から `[2150, 2157, 151670, 151673, 151645, 151643]` に広げるというものです。ただし、生成で選ばれるトークンの番号は 3072 未満なので、実用上は `2157` まででよいとされていました。

私の環境のログに残っていた `Setting pad_token_id to eos_token_id:2150` は、EOS 候補が1つだけの状態で動いていた証拠です。

## 原因の切り分け

### 固まる場所

TTS 呼び出しの前後にログを仕込み、同じ入力で再実行しました。症状は再現し、ログの到達状況はこうなりました。

```
TTS: fetching ref audio                          通過
TTS: starting generation lang=ja text_len=102     通過
Setting pad_token_id to eos_token_id:2150         通過 (transformers側)
（以降 555 秒間、ログ完全無音）
TTS: generation finished                          出ない
TTS: writing wav / uploading / returning          出ない
```

`generate_voice_clone()` に入ったきり出てこないので、hang の位置はライブラリの内部と確定しました。

### テキストか環境か

hang した同じテキストを、同じ Qwen3-TTS-12Hz-1.7B ベースの `fal-ai/qwen-3-tts`（H100）に投げました。

| 経路 | 実測時間 | 結果 |
|---|---|---|
| Custom-Voice（事前学習ボイス） | 27秒 | HTTP 200、8-12秒の音声 |
| Clone-Voice（参照音声から声の特徴を取り出して TTS に渡す） | 25秒 | HTTP 200、12秒の音声 |

`max_new_tokens=3000`（デフォルト200の15倍）を指定しても25〜27秒で完了しました。同じモデル・同じテキストでも fal.ai では完走するので、テキストの内容だけでは hang は説明できず、L4 環境側の条件も関わっていると切り分けました。

## まとめ

自己回帰の生成モデルは「いつか EOS が出る」ことを前提に組まれていますが、その前提は入力次第で普通に崩れます。EOS が出ないケースは、異常系ではなく仕様として扱うべきでした。今回は hang してから上限を入れる羽目になりましたが、本来は初日に入れる類のガードです。

モデルの苦手な入力は、モデル側でどうにかするより入力側で消すのが確実です。ただし、LLM の置換は失敗時に元のテキストを通す以上、すり抜けが残ります。生成の上限のような決定的な安全弁との二段構えで、初めて成立します。

## 参考

- [Qwen3-TTS issue 318: generate_voice_clone() hangs indefinitely on mixed-script Thai inputs (Qwen3-TTS-12Hz-1.7B-Base)](https://github.com/QwenLM/Qwen3-TTS/issues/318)
- [Qwen3-TTS issue 118: EOS token not being found on pretrained base models](https://github.com/QwenLM/Qwen3-TTS/issues/118)
