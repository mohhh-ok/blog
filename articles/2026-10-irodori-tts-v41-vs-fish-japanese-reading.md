---
title: "Irodori-TTS v4.1の日本語読みと声クローンをFish Audioと比べた"
emoji: "🎤"
type: "tech"
topics: ["ai", "tts", "voiceclone", "irodori", "fishaudio"]
published: true
---

Fish Audio `s2.1-pro` と、日本語専用のオープンモデル [Irodori-TTS v4.1-Small](https://huggingface.co/Aratako/Irodori-TTS-v4.1-Small) (MIT ライセンス) を、同じ参照音声・同じ文で比べました。常用漢字の読みを問う 100 文で、正しく読めたのは Irodori が 98 文、Fish が 92 文です。声の似方の数値は、10 秒の参照音声ではほぼ並びました。

私は、日本語で読み間違いが少なく、自分の声をクローンできる TTS (音声合成) を探しています。これまでに試した [IndexTTS-2.5](https://mohhh-ok.github.io/blog/posts/2026/08-27-aiindextts-25%E3%81%AE%E6%97%A5%E6%9C%AC%E8%AA%9E%E8%AA%AD%E3%81%BF%E6%8C%87%E5%AE%9A%E3%81%A8voice-clone%E4%B8%80%E8%B2%AB%E6%80%A7%E3%82%92runpod%E3%81%A7%E6%A4%9C%E8%A8%BC%E3%81%8B%E3%81%AA%E5%BC%B7%E5%88%B6seed%E5%9B%BA%E5%AE%9A/) は声の似方で普段使っている Fish Audio に届かず、[Gemini 3.8 Flash TTS](https://mohhh-ok.github.io/blog/posts/2026/09-24-aigemini-38-flash-tts%E3%81%AE%E5%A3%B0%E3%82%AF%E3%83%AD%E3%83%BC%E3%83%B3%E3%82%92fish-audio%E3%81%A8%E8%81%B4%E3%81%8D%E6%AF%94%E3%81%B9%E3%81%9F/) は別の声になりました。今回の Irodori は、Fish より日本語の読みは良いだろうと見当をつけていたので、読みの正確さを本題にしています。

## 結論

- **漢字の読み**: Irodori のほうが正確でした。Irodori だけ正しかった文が 6、Fish だけ正しかった文は 0 です
- **数字・時刻・金額・英字略語**: 10 文のうち Irodori 9 文、Fish 7 文。Irodori は「14時30分」の 14 時を崩しました
- **聴いた感じ**: 自分で聴いた感じでは、音質はほぼ同じで、読み間違いは Irodori のほうが少なく聞こえました
- **声の似方**: 参照音声との類似度は、同じ文 5 回で Irodori 0.908、Fish 0.913 でした。IndexTTS-2.5 は、同じ参照音声・同じ文・同じ指標で、別の日に別の環境 (数値精度 bf16) で測った値が 0.848 です
- **誤読の直しやすさ**: Irodori には読みを指定する手段がありません。直す道具が要るなら、Fish か IndexTTS-2.5 のほうが手が打てます
- **同じ音声の再現**: Irodori は seed (乱数の種) を指定すると、同じ入力からバイト単位で同じ音声が出ます。Fish の API には seed がありません

## 選び方

- 読み間違いを減らしたいなら Irodori。読み指定なしでも、今回の 100 文では Fish より誤りが少なく出ました
- 誤読が出たときに直す必要があるなら Fish。Irodori では文を書き換えるしかありません
- 同じ入力から同じ音声を出したいなら Irodori。seed の引数で固定できます
- GPU を用意したくないなら Fish。Irodori はセルフホストが前提です

## 読みの結果

| 文 | Irodori | Fish |
|---|---|---|
| 常用漢字 100 文 | 98/100 | 92/100 |
| 数字・英字 10 文 | 9/10 | 7/10 |

常用漢字の 6 対 0 の偏りは、同じ文で 2 モデルを比べる検定 (McNemar の正確検定) で p=0.031 でした。たまたまの差とは言いにくい大きさです。数字・英字は 10 文しかないので、傾向として見てください。

不正解の内訳です。カタカナは、不正解と判定された読みの書き起こしです。

| 文 (対象の語) | Irodori | Fish |
|---|---|---|
| 保留 | 正解 | ホリュ |
| 芝生 | 正解 | シタフ |
| 数寄屋 | 正解 | カズヨヤ |
| 趣 | 正解 | オモモキ |
| 水質汚染 | 正解 | オウセン |
| 石碑 | 正解 | 碑が抜ける |
| 蛇の目傘 | ヘビノメガサ | ヘビノメガサ |
| 天地の道 | テンチ | テンチ |
| 14時30分 | チュウヨウジ | 正解 |
| API | 正解 | エーティーアイ |
| 1,000万円 | 正解 | センバンエン |
| 10分 | 正解 | ジュウブン |

Fish の誤りは「シタフ」「カズヨヤ」のように、漢字を別の読みで当てるものが目立ちます。

判定が揺れる文は次の 2 通りありますが、どちらの場合も順位は変わりません。

- 「天地」のテンチは辞書上は許される読みで、正解に含めると両者 1 文ずつ増えます
- Fish の「汚染」と「1,000万円」は、2 回目の書き起こしでは正しい読みになりました。書き起こし側の誤りかもしれず、この 2 文を除いても順位は同じです

IndexTTS-2.5 の記事で使った誤読しやすい 5 文では、Irodori は「東雲」をシノノメ、「人気のない道」をヒトケと読み、Fish はヒガシクモ、ニンキと読みました。

## 聴き比べ

読みの差が出た文を中心に 5 組載せます。上が Irodori、下が Fish です。

声の似方を測った文:

なお、Zenn では音声のインライン再生ができないため、音声はリンク先 (別タブ) での再生になります。インラインで聴き比べたい場合は[ブログ版](https://mohhh-ok.github.io/blog/posts/2026/10-07-aiirodori-tts-v41%E3%81%AE%E6%97%A5%E6%9C%AC%E8%AA%9E%E8%AA%AD%E3%81%BF%E3%81%A8%E5%A3%B0%E3%82%AF%E3%83%AD%E3%83%BC%E3%83%B3%E3%82%92fish-audio%E3%81%A8%E6%AF%94%E3%81%B9%E3%81%9F/)をどうぞ。

[音声を再生 (irodori_b_r10_run1.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/10-07-irodori-tts-japanese/output/irodori_b_r10_run1.wav)

[音声を再生 (fish_b_r10_run1.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/10-07-irodori-tts-japanese/output/fish_b_r10_run1.wav)

「明日の朝、東雲駅で待ち合わせましょう。」(Fish がヒガシクモ):

[音声を再生 (irodori_c1.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/10-07-irodori-tts-japanese/output/irodori_c1.wav)

[音声を再生 (fish_c1.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/10-07-irodori-tts-japanese/output/fish_c1.wav)

「伝統的な数寄屋建築の美しさに感動した。」(Fish がカズヨヤ):

[音声を再生 (irodori_r014.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/10-07-irodori-tts-japanese/output/irodori_r014.wav)

[音声を再生 (fish_r014.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/10-07-irodori-tts-japanese/output/fish_r014.wav)

「会議は14時30分に始まります。」(Irodori がチュウヨウジ):

[音声を再生 (irodori_n01.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/10-07-irodori-tts-japanese/output/irodori_n01.wav)

[音声を再生 (fish_n01.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/10-07-irodori-tts-japanese/output/fish_n01.wav)

「新しいAPIを公開しました。」(Fish がエーティーアイ):

[音声を再生 (irodori_n04.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/10-07-irodori-tts-japanese/output/irodori_n04.wav)

[音声を再生 (fish_n04.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/10-07-irodori-tts-japanese/output/fish_n04.wav)

## 声の似方

| 参照音声 | Irodori | Fish |
|---|---|---|
| 10 秒 (参照との類似度、5 回) | 0.9079 ± 0.0045 | 0.9131 ± 0.0028 |
| 26 秒 (参照との類似度、5 回) | 0.8956 ± 0.0140 | 0.9263 ± 0.0103 |
| 10 秒 (5 本同士の類似度、10 組) | 0.9575 ± 0.0074 | 0.9363 ± 0.0116 |

10 秒の参照では、参照への近さは Fish がわずかに上で、5 回の生成同士のばらつきは Irodori のほうが小さく出ました。

Irodori のモデルカード (モデルの説明ページ) は、参照を 30 秒以上にするよう勧めています。それに近い 26 秒にしても、Irodori の似方は上がりませんでした。考えられる理由は 2 つあり、どちらが効いたのかは切り分けていません。

- 26 秒の録音は、mp3 で保存した音声を別の形式に変換し直したもので、劣化がある
- 続けて話した 1 本の録音である。Irodori の README には、長い参照は同じ話者の短いクリップをつないだ形で学習・評価していると書かれている

30 秒以上の参照を用意するなら、短いクリップをつなぐ形で試すのがよさそうです。

## 音声の再現と生成速度

Irodori は、seed=42 で 2 回生成した音声のハッシュ (MD5) が一致しました。10 秒・26 秒どちらの参照でも同じです。IndexTTS-2.5 では乱数を外から固定する必要がありましたが、Irodori は引数で済みます。尺まで固定したい動画の用途で効きます。

RTX 4090 での生成時間は、音声 1 秒あたり 0.11〜0.40 秒 (この比を RTF と呼びます。平均 0.24) でした。8〜11 秒の長い文で 0.11 前後、2〜5 秒の短い文で 0.15〜0.40 です。モデルの読み込みは 13.6 秒かかりました。計測一式は、RunPod で借りた GPU 環境 1 台・約 6 分・約 $0.075 で終わりました。

## 3 モデルの比較

声の似方の 2 行は、同じ参照 (10 秒)・同じ文・同じ指標の値です。IndexTTS-2.5 だけは、別の日に、RunPod の別の環境で、数値精度 bf16 で測っています。

| 項目 | Irodori-TTS v4.1-Small | Fish Audio s2.1-pro | IndexTTS-2.5 (前回の計測) |
|---|---|---|---|
| 常用漢字 100 文 | 98/100 | 92/100 | 未計測 |
| 東雲 | シノノメ | ヒガシクモ | 「しのの」に近い読み (今回とは別の書き起こしによる) |
| 参照との類似度 | 0.9079 ± 0.0045 | 0.9131 ± 0.0028 | 0.8477 ± 0.0134 |
| 5 本同士の類似度 | 0.9575 ± 0.0074 | 0.9363 ± 0.0116 | 0.9570 ± 0.0072 |
| seed 固定 | 引数で MD5 一致 | 不可 | 乱数の外部固定で MD5 一致 |
| 読み指定 | なし | phoneme タグ (アクセント指定可) | かな指定 |
| RTF (RTX 4090) | 0.11〜0.40 | API 応答 0.32〜0.59 (通信込み) | 0.53〜0.65 |
| 実行形態 | セルフホスト | クラウド API | セルフホスト |

## 試した条件

- **Irodori-TTS v4.1-Small**: RunPod の RTX 4090 で動かしました。設定はモデルカードの既定 (数値精度 fp32、40 ステップ) です。渡したのは参照音声 1 本だけで、参照の書き起こしは Irodori では使いません
- **Fish Audio `s2.1-pro`**: 事前の学習なしで声をまねる zero-shot clone を API で使い、参照音声と書き起こしを毎回送りました
- **参照音声**: [Fish Audio の声の安定性を測った記事](https://mohhh-ok.github.io/blog/posts/2026/08-26-aifish-audio%E3%81%AEzero-shot-voice-clone%E3%81%AF%E6%AF%8E%E5%9B%9E%E5%90%8C%E3%81%98%E5%A3%B0%E3%81%8C%E5%87%BA%E3%82%8B%E3%81%AE%E3%81%8B%E8%A9%B1%E8%80%85embedding%E3%81%A7%E6%B8%AC%E5%AE%9A/)から使っている自分の声 10 秒です。声の似方だけは、Gemini 3.8 Flash TTS の記事の 26 秒の録音でも試しました
- **常用漢字の 100 文**: 常用漢字の読みのベンチマーク [Joyo Kanji Yomi Benchmark: Parakeet Edition](https://huggingface.co/datasets/Parakeet-Inc/joyo-kanji-yomi-benchmark-parakeet) (13,536 文) から無作為に選びました。各文に判定対象の漢字と正解の読みが付いています。元のベンチマークは SB Intuitions の [Sarashina2.2-TTS の論文](https://arxiv.org/abs/2606.25369)のものです
- **ほかの読みの文**: 数字・英字の自作 10 文と、IndexTTS-2.5 の記事で使った誤読しやすい 5 文です
- **声の似方**: 「本日は晴天なり。マイクのテスト中です。この音声は、ゼロショット音声合成のサンプルです。」を 5 回生成し、話者の特徴量 (resemblyzer で計算) で参照音声との類似度を測りました。Fish Audio と IndexTTS-2.5 の過去の記事と同じ文・同じ指標です

読みの判定は次の順で行いました。

1. 生成した音声を gpt-4o-transcribe に渡し、聞こえたとおりの音をカタカナだけで書き起こさせる。普通の書き起こしは誤読を正しい漢字に直してしまうため
2. ベンチマーク公式の採点ツールで、対象の漢字の部分が正解の読みと一致したかを判定する
3. 不正解になった文はもう一度書き起こし、書き起こし側の誤りの疑いを確かめる

計測コード・全文の書き起こし・判定結果は [blog-examples](https://github.com/mohhh-ok/blog-examples/tree/main/2026/10-07-irodori-tts-japanese) にあります。

## 結果を見るときの注意

- 読みの判定は gpt-4o-transcribe のカタカナ書き起こしに頼っています。同じ音声でも書き起こしが変わる例が出ました
- 各文 1 回の生成です。同じ文を何度も生成したときに読みが変わるかは測っていません
- 100 文なので、1 文の差が 1 ポイントです
- 読みの判定に使った書き起こしモデルは公式手順のものと異なるので、モデルカードの数値とは比べられません
- 10 秒の参照音声は推奨より短く、Irodori に不利な条件です
- 類似度は 1 つの指標で、聴いた感じの似方とは別物です。イントネーションは数値で測っていません

## 参考

- [計測コード・結果 (blog-examples)](https://github.com/mohhh-ok/blog-examples/tree/main/2026/10-07-irodori-tts-japanese)
- [Irodori-TTS v4.1-Small (Hugging Face)](https://huggingface.co/Aratako/Irodori-TTS-v4.1-Small)
- [Irodori-TTS (GitHub)](https://github.com/Aratako/Irodori-TTS)
- [Joyo Kanji Yomi Benchmark: Parakeet Edition (Hugging Face)](https://huggingface.co/datasets/Parakeet-Inc/joyo-kanji-yomi-benchmark-parakeet)
- [Sarashina2.2-TTS: Tackling Kanji Polyphony in Japanese Speech Generation via Data Scaling and Targeted Data Synthesis (arXiv 2606.25369)](https://arxiv.org/abs/2606.25369)
- [IndexTTS-2.5 の記事](https://mohhh-ok.github.io/blog/posts/2026/08-27-aiindextts-25%E3%81%AE%E6%97%A5%E6%9C%AC%E8%AA%9E%E8%AA%AD%E3%81%BF%E6%8C%87%E5%AE%9A%E3%81%A8voice-clone%E4%B8%80%E8%B2%AB%E6%80%A7%E3%82%92runpod%E3%81%A7%E6%A4%9C%E8%A8%BC%E3%81%8B%E3%81%AA%E5%BC%B7%E5%88%B6seed%E5%9B%BA%E5%AE%9A/)
- [Gemini 3.8 Flash TTS と Fish Audio の記事](https://mohhh-ok.github.io/blog/posts/2026/09-24-aigemini-38-flash-tts%E3%81%AE%E5%A3%B0%E3%82%AF%E3%83%AD%E3%83%BC%E3%83%B3%E3%82%92fish-audio%E3%81%A8%E8%81%B4%E3%81%8D%E6%AF%94%E3%81%B9%E3%81%9F/)
