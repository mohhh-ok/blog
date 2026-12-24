---
title: "IndexTTS-2.5の日本語読み指定とvoice clone一貫性をRunPodで検証"
emoji: "🎤"
type: "tech"
topics: ["ai", "tts", "voiceclone", "indextts", "runpod"]
published: true
---

IndexTTS-2.5 の日本語の読み指定と、声の複製（voice clone）の一貫性を、RunPod の RTX 4090 で検証しました。`<漢字|かな>` と書いた語は、指定したかなに置き換えてから読み上げる仕組みでした。乱数の seed を外から固定すると、2 回の生成で完全に同じ音声ファイルになりました。

## 結論

手を打てば済む所:

- **漢字の誤読**: `<東雲|しののめ>` のように書けば、その語だけ読みを指定できます。実在しない読みも強制できます
- **生成のたびに変わる尺**: seed を渡す引数はありませんが、生成の前に `torch.manual_seed(42)` などで固定すれば揃います

気をつける所:

- **アクセント**: 読み指定に書けるのはかなだけで、アクセントは指定できません
- **元の声との近さ**: 同じ文を 5 回生成した声どうしは近い一方、元の声との類似度は 0.83〜0.87 でした。同じ参照音声を使った Fish Audio（0.92 前後）より低い値です
- **読み指定なしの漢字**: 誤読しやすい 5 文で明確な誤読は出ませんでしたが、生成は確率的なので、毎回正しく読まれる保証はありません

誤読の有無は、音声認識（faster-whisper）の文字起こしで見ています。認識側の誤りもあり得るので、聴いて確かめる代わりにはなりません。

## 検証の背景

IndexTTS-2.5 は、Bilibili が開発する音声合成（TTS）です（[GitHub](https://github.com/index-tts/index-tts) / [arXiv 2601.03888](https://arxiv.org/abs/2601.03888)）。短い参照音声から声をまねるゼロショット方式で、2.5 で日本語に正式対応し、かなの読み指定が入りました。

私は[前々回の記事](https://mohhh-ok.github.io/blog/posts/2026/08-24-aitts%E3%81%AE%E8%AA%A4%E8%AA%AD%E3%82%92%E5%85%A8%E6%96%87%E3%81%8B%E3%81%AA%E5%8C%96%E3%81%A7%E6%BD%B0%E3%81%97%E3%81%9F%E3%82%89%E3%82%A4%E3%83%B3%E3%83%88%E3%83%8D%E3%83%BC%E3%82%B7%E3%83%A7%E3%83%B3%E3%81%8C%E5%B4%A9%E3%82%8C%E3%81%9F%E3%81%AE%E3%81%A7%E4%BB%A3%E6%9B%BFtts%E3%82%92%E6%8E%A2%E3%81%99/)で、誤読を防ごうと全文をかなにし、韻律を崩しました。そこで読み指定を持つ TTS を探しています。[前回の記事](https://mohhh-ok.github.io/blog/posts/2026/08-26-aifish-audio%E3%81%AEzero-shot-voice-clone%E3%81%AF%E6%AF%8E%E5%9B%9E%E5%90%8C%E3%81%98%E5%A3%B0%E3%81%8C%E5%87%BA%E3%82%8B%E3%81%AE%E3%81%8B%E8%A9%B1%E8%80%85embedding%E3%81%A7%E6%B8%AC%E5%AE%9A/)で測った Fish Audio は、元の声とは少し違うものの、毎回ほぼ同じ声が出ました。ただし seed を固定できず、同じ文でも尺がぶれました。

## 読み指定の効き方

指定したかなが、そのまま読みになります。5 文で試しました。

| 入力テキスト | 音声認識の文字起こし |
|---|---|
| 明日の朝、<東雲\|しののめ>駅で待ち合わせましょう。 | 明日の朝、篠ノ宮駅で待ち合わせましょう |
| 彼は料理が<上手\|じょうず>だが、囲碁では<上手\|うわて>に負けた。 | 彼は料理が上手だが囲碁では上手に負けた |
| <人気\|ひとけ>のない道を歩いた。 | 人気のない道を歩いた |
| <人気\|にんき>のない道を歩いた。 | 人気のない道を歩いた |
| 明日の朝、<東雲\|とうめ>駅で待ち合わせましょう。 | 明日の朝透明期で待ち合わせましょう |

「しののめ」を指定した文は「篠ノ宮」と文字起こしされ、「しのの…」の音が出ています。

なお、Zenn では音声のインライン再生ができないため、音声はリンク先 (別タブ) での再生になります。インラインで聴き比べたい場合は[ブログ版](https://mohhh-ok.github.io/blog/posts/2026/08-27-aiindextts-25%E3%81%AE%E6%97%A5%E6%9C%AC%E8%AA%9E%E8%AA%AD%E3%81%BF%E6%8C%87%E5%AE%9A%E3%81%A8voice-clone%E4%B8%80%E8%B2%AB%E6%80%A7%E3%82%92runpod%E3%81%A7%E6%A4%9C%E8%A8%BC%E3%81%8B%E3%81%AA%E5%BC%B7%E5%88%B6seed%E5%9B%BA%E5%AE%9A/)をどうぞ。

[音声を再生 (d1.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/08-27-indextts25-japanese/output/d1.wav)

`verbose=True` で出るログを見ると、仕組みが分かります。次は「しののめ」を指定した文の、前処理後のトークン列（モデルに渡す単位に区切った文）です。

```
明日 の 朝 , しののめ 駅 で 待ち合わせ ましょう .
```

トークンに区切る前に、指定した語がかなへ置き換わっています。モデルは漢字の「東雲」を見ません。

確かめるため、存在しない読みの「とうめ」も指定しました。ログは「とうめ 駅」となり、文字起こしも「透明期」でした。つまり、任意の読みを強制できます。

[音声を再生 (d5.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/08-27-indextts25-japanese/output/d5.wav)

同じ漢字を 1 文の中で読み分ける指定もできます。「じょうず」と「うわて」は、ログでは 2 箇所がそれぞれのかなに置き換わっていました。文字起こしはどちらも「上手」に戻るため、それだけでは読み分けを確定できません。

[音声を再生 (d2.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/08-27-indextts25-japanese/output/d2.wav)

「ひとけ」と「にんき」の違いも聴き比べてみてください。

ひとけ:

[音声を再生 (d3.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/08-27-indextts25-japanese/output/d3.wav)

にんき:

[音声を再生 (d4.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/08-27-indextts25-japanese/output/d4.wav)

かなになるのは指定した語だけで、残りは漢字かな交じりのままです。韻律の手掛かりを丸ごと消す全文かな化より、影響は局所的です。誤読を直す道具としては十分ですが、アクセントまで直したい場合には足りません。

## 読み指定なしの漢字

今回の 5 文では、文字起こしの上で明確な誤読は出ませんでした。

| 入力テキスト | 音声認識の文字起こし |
|---|---|
| 了解しました。明日の朝、東雲駅で待ち合わせましょう。 | 了解しました。明日の朝、篠野駅で待ち合わせましょう。 |
| 雰囲気のいい店で、代替案について早急に検討した。 | 雰囲気のいい店で代替案について早急に検討した |
| 彼は人気のない道を歩いた。 | 彼は人気のない道を歩いた |
| 一日中、日本橋で過ごした。 | 一日中日本橋で過ごした |
| 今日は八日、明後日は十日です。 | 今日は8日明かっては10日です |

「東雲」は「篠野」と文字起こしされました。「しののめ」を指定したときの「篠ノ宮」と同じ「しのの」系の音で、誤読とは言えません。「代替案」「人気」「日本橋」「八日・十日」も、文字起こしの上では妥当です。「明後日」が「明かって」になった点だけは怪しく、聴いて確かめる必要があります。

東雲の文:

[音声を再生 (c1.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/08-27-indextts25-japanese/output/c1.wav)

代替案の文:

[音声を再生 (c2.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/08-27-indextts25-japanese/output/c2.wav)

[全文かな化の記事](https://mohhh-ok.github.io/blog/posts/2026/08-24-aitts%E3%81%AE%E8%AA%A4%E8%AA%AD%E3%82%92%E5%85%A8%E6%96%87%E3%81%8B%E3%81%AA%E5%8C%96%E3%81%A7%E6%BD%B0%E3%81%97%E3%81%9F%E3%82%89%E3%82%A4%E3%83%B3%E3%83%88%E3%83%8D%E3%83%BC%E3%82%B7%E3%83%A7%E3%83%B3%E3%81%8C%E5%B4%A9%E3%82%8C%E3%81%9F%E3%81%AE%E3%81%A7%E4%BB%A3%E6%9B%BFtts%E3%82%92%E6%8E%A2%E3%81%99/)で見たような誤読はありませんでしたが、これは各文 1 回ずつの結果です。誤読が出たときは、その語を読み指定で直せます。

## seed の固定

生成の前に PyTorch の乱数を固定すれば、同じ音声を再現できます。`infer()` を呼ぶ前に `torch.manual_seed(42)` などで固定して 2 回生成したところ、wav の MD5（ファイルの中身を照合する値）が完全に一致しました（`37ef735909968421b035518f29250ae9`）。

尺も 2 回とも 7.66 秒でした。固定しない 5 回では、7.58〜8.22 秒でぶれています。

生成関数 `infer()` の引数を `inspect` で調べると、seed はありません。

```
IndexTTS2.infer(self, spk_audio_prompt, text, output_path, lang,
    emo_audio_prompt=None, emo_alpha=1.0, emo_vector=None, use_emo_text=False,
    emo_text=None, use_random=False, interval_silence=200, verbose=False,
    max_text_tokens_per_segment=120, stream_return=False, more_segment_before=0,
    duration_factor=1.0, text_normalization=True, **generation_kwargs)
```

紛らわしい引数が 2 つあります。

- `use_random`: 感情の指定に関わるランダム選択用で、seed ではありません
- `do_sample`: 候補を確率で選ぶかどうかの指定です。False を渡しても取り除かれ、内部で `do_sample=True` が渡されます。毎回最も確率の高い候補を選ぶ方式（greedy）にはできません（infer_v2_5.py で確認）

`**generation_kwargs` の既定値は `do_sample=True, top_p=0.8, top_k=30, temperature=0.8, num_beams=3, repetition_penalty=10.0` です。

リップシンクなど尺に制約のある動画では、seed を固定できることが Fish に対する明確な利点になります。

## 声の一貫性

声は毎回ほぼ同じですが、元の声からは少しずれます。同じ参照音声と同じ文で 5 回生成し、声の近さを話者類似度（1 に近いほど似ている）で比べました。文は「本日は晴天なり。マイクのテスト中です。この音声は、ゼロショット音声合成のサンプルです。」です。

![ref と b_run1〜5 の 6x6 コサイン類似度ヒートマップ。run 同士は 0.944〜0.970、ref と run は 0.833〜0.869 で、ref の行だけ一段低い](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/08-27-indextts25-heatmap-6x6.webp)

| 比べた組 | 範囲 | 平均 | 標準偏差 |
|---|---|---|---|
| 生成した声どうし（10 組） | 0.9435〜0.9704 | 0.9570 | 0.0072 |
| 参照音声と生成した声（5 組） | 0.8331〜0.8692 | 0.8477 | 0.0134 |

「参照音声から一定距離ずれた声に、毎回安定して着地する」という形で、Fish のときと同じです。5 回の文字起こしも、「晴天」が別の漢字になった違いを除いてほぼ同一でした。

1 回目:

[音声を再生 (b_run1.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/08-27-indextts25-japanese/output/b_run1.wav)

3 回目:

[音声を再生 (b_run3.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/08-27-indextts25-japanese/output/b_run3.wav)

生成した 17 本全体では、参照音声との類似度は 0.729〜0.883 でした。8 秒前後の長文は 0.83〜0.87 で、3〜4 秒の短文には 0.73〜0.79 まで下がったものがあります。短い音声は指標自体も不安定になるため、声がずれたのか、指標がぶれたのかは分けられていません。

本人の声にどれだけ似ているかは、聴いて判断してください。

## 誤読と尺への対処

1. まず読み指定なしで生成し、聴いて確かめる
2. 誤読した語だけを `<漢字|かな>` で指定する。全文はかなにしない
3. 尺や音声を再現したいときは、`infer()` の前に毎回 `torch.manual_seed()` で同じ seed に固定する
4. アクセントまで指定したいときは、Fish Audio など別の手段を検討する

## Fish Audio との比較

元の声への近さとアクセント指定なら Fish、再現性なら IndexTTS-2.5 です。参照音声は同じですが、文と長さが違うので、数値の比較は目安です。

| 項目 | Fish Audio s2.1-pro（前回） | IndexTTS-2.5（今回） |
|---|---|---|
| 生成した声どうしの類似度（同じ文 5 回） | 0.9449 ± 0.0156 | 0.9570 ± 0.0072 |
| 参照音声との類似度（同じ文 5 回） | 0.9163 ± 0.0103 | 0.8477 ± 0.0134 |
| seed の固定 | 不可（API に無し、尺の標準偏差 0.33 秒） | 引数は無いが、`torch.manual_seed` で MD5 が一致 |
| 読み指定 | 文中の phoneme タグ（アクセント指定可） | `<漢字\|かな>` のかな置換（かな表記のみ） |
| 実行形態 | クラウド API | セルフホスト（今回は RunPod の RTX 4090、$0.74/hr） |

声の安定度は同水準か、IndexTTS-2.5 がやや上です。尺に制約のある動画用途では、IndexTTS-2.5 が有力な選択肢になりそうです。

## 速度

RTX 4090 では、音声の長さの 6 割前後の時間で生成できました。RTF は生成時間を音声の長さで割った値で、1 未満なら再生より速く生成できます。

| 条件 | 音声の長さ（秒） | RTF |
|---|---|---|
| 8 秒前後の長文（同じ文の 2〜5 回目） | 7.66〜8.22 | 0.534〜0.546 |
| 5 秒前後の中文（読み指定なしの東雲・代替案） | 5.27〜5.47 | 0.543〜0.564 |
| 3〜5 秒の短文（残りの 8 文） | 2.67〜4.83 | 0.570〜0.653 |

初回だけは 0.911 でした。短文ほど固定の処理時間の比率が上がり、RTF は悪くなります。

モデルの読み込みには、GPU 用プログラムのビルドを含めて 107.2 秒かかりました。

長さの上限 `max_mel_tokens` を超えた警告（RuntimeWarning）は 0 件で、17 本とも分割されずに生成されました。

## RunPod の起動と費用

RunPod で試すなら、Pod（借りる GPU マシン）の立て方に注意が要ります。runpodctl 2.11.0 の `create pod` で立てた Pod は、2 台続けて 30〜38 分待っても `runtime.uptime=0`・`ports=null` のままでした。

GraphQL の `podFindAndDeployOnDemand` で `supportPublicIp: true` を明示すると、約 40 秒で SSH がつながりました。runpodctl はこの指定を送っていない模様です。

| Pod | 稼働 | 概算 |
|---|---|---|
| 1 台目（起動失敗） | 約 31 分 | $0.38 |
| 2 台目（起動失敗） | 約 38 分 | $0.47 |
| 3 台目（検証） | 約 18 分 | $0.22 |
| 合計 | 約 87 分 | 約 $1.07 |

合計のうち $0.85 は起動失敗の分です。起動しない Pod にも課金され得るので、uptime が付かなければ粘らず、すぐ消して立て直すほうが安く済みます。

この記事の測定値は、表の 3 台とは別に、参照音声を前回の Fish 検証と同じものにして再実行した結果です。再実行は最初から GraphQL で立て、1 台で約 11 分・$0.14 でした（作成から SSH がつながるまで約 2 分）。

## 検証の条件

- モデル: [IndexTeam/IndexTTS-2.5](https://huggingface.co/IndexTeam/IndexTTS-2.5)（checkpoint 5.2GB）。16 ビットの数値形式 bf16 で読み込み
- 環境: RunPod Secure Cloud の RTX 4090 24GB（$0.74/hr）
- 準備: `git clone` → `uv sync --all-extras` → HF Hub からモデルを取得。SSH がつながってから約 3 分
- 参照音声: 自分の声 約 10 秒（24kHz mono）。[前回の Fish 検証](https://mohhh-ok.github.io/blog/posts/2026/08-26-aifish-audio%E3%81%AEzero-shot-voice-clone%E3%81%AF%E6%AF%8E%E5%9B%9E%E5%90%8C%E3%81%98%E5%A3%B0%E3%81%8C%E5%87%BA%E3%82%8B%E3%81%AE%E3%81%8B%E8%A9%B1%E8%80%85embedding%E3%81%A7%E6%B8%AC%E5%AE%9A/)と同一
- 生成した音声: 17 本（22.05kHz mono）。同じ文を 5 回、seed を固定して 2 回、読み指定なし 5 文、読み指定あり 5 文
- 話者類似度: resemblyzer の `VoiceEncoder` で声を 256 次元の数値（embedding）にし、コサイン類似度を計算。前回と同じ指標
- 文字起こし: faster-whisper large-v3（language=ja, beam5）

検証コードは [blog-examples](https://github.com/mohhh-ok/blog-examples/tree/main/2026/08-27-indextts25-japanese) に置いてあります。

## 測定の限界

- 声の近さは resemblyzer だけで測っています。聴いた感じの同一性や韻律の自然さは、別に評価が必要です
- 「篠野」「篠ノ宮」「透明期」などの文字起こしは読みと整合しますが、音声認識の誤りを含み得ます

採用を決める前に、使う予定の文と声で生成し、聴いて確かめてください。

## 参考

- [検証コード一式 (blog-examples)](https://github.com/mohhh-ok/blog-examples/tree/main/2026/08-27-indextts25-japanese)
- [index-tts (GitHub)](https://github.com/index-tts/index-tts)
- [IndexTTS 2.5 論文 (arXiv 2601.03888)](https://arxiv.org/abs/2601.03888)
- [IndexTeam/IndexTTS-2.5 (Hugging Face)](https://huggingface.co/IndexTeam/IndexTTS-2.5)
- [前回記事: Fish Audioのzero-shot voice cloneは毎回同じ声が出るのか](https://mohhh-ok.github.io/blog/posts/2026/08-26-aifish-audio%E3%81%AEzero-shot-voice-clone%E3%81%AF%E6%AF%8E%E5%9B%9E%E5%90%8C%E3%81%98%E5%A3%B0%E3%81%8C%E5%87%BA%E3%82%8B%E3%81%AE%E3%81%8B%E8%A9%B1%E8%80%85embedding%E3%81%A7%E6%B8%AC%E5%AE%9A/)
- [前々回記事: TTSの誤読を全文かな化で潰したらイントネーションが崩れたので代替TTSを探す](https://mohhh-ok.github.io/blog/posts/2026/08-24-aitts%E3%81%AE%E8%AA%A4%E8%AA%AD%E3%82%92%E5%85%A8%E6%96%87%E3%81%8B%E3%81%AA%E5%8C%96%E3%81%A7%E6%BD%B0%E3%81%97%E3%81%9F%E3%82%89%E3%82%A4%E3%83%B3%E3%83%88%E3%83%8D%E3%83%BC%E3%82%B7%E3%83%A7%E3%83%B3%E3%81%8C%E5%B4%A9%E3%82%8C%E3%81%9F%E3%81%AE%E3%81%A7%E4%BB%A3%E6%9B%BFtts%E3%82%92%E6%8E%A2%E3%81%99/)
