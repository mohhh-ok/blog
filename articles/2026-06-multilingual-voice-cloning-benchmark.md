---
title: "10秒音声で7言語ゼロショット生成比較（F5・XTTS・OpenVoice・ElevenLabs）"
emoji: "🎙️"
type: "tech"
topics: ["ai", "tts", "voiceclone", "elevenlabs", "python"]
published: true
---

自分の声の 10 秒音声を使い、4 つの TTS（音声合成）モデルで 7 言語の音声を生成して比べました。総合 1 位は ElevenLabs、OSS の 1 位は XTTS-v2 でした。ただし、得意な言語はモデルごとに違います。

## 結論

- **ElevenLabs（eleven_multilingual_v2）**: 総合 1 位。英・仏・西・独は書き起こしが完全一致し、日本語と韓国語も実質完璧です。中国語だけ、単語が 1 か所化けました
- **XTTS-v2**: OSS の総合 1 位。韓国語だけ、中盤に元の文にないフレーズが混ざりました
- **OpenVoice v2**: 韓国語は OSS の中で一番です。ベースの音声合成に使う MeloTTS の制約で、ドイツ語は出力できません
- **F5-TTS**: 英語・中国語専用と割り切るモデルです。仏・西・独は意味は通るものの余計な語が混ざり、日本語と韓国語は完全に破綻しました

![7言語×4モデルのbigram Jaccardヒートマップ](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/06-20-heatmap.svg)

検証コード・生成音声・スコア JSON はすべて GitHub に公開しています。

https://github.com/mohhh-ok/blog-examples/tree/main/2026/06-19-multilingual-voice-cloning-benchmark

## 用途別の選び方

| 要件 | おすすめ | 補足 |
|---|---|---|
| 全 7 言語の品質が最優先、API 課金 OK | ElevenLabs | Starter プラン以上（$5/月〜）+ 従量課金。IVC（短い音声から声を複製する機能）で、10 秒の参照音声からすぐ使える |
| OSS で多言語 | XTTS-v2 | 韓国語だけ中盤に余計なフレーズ。Coqui Public Model License |
| 韓国語重視・OSS・商用利用 | OpenVoice v2 | OSS で唯一、韓国語が ElevenLabs 並み。ドイツ語は不可、セットアップの難易度は高め。MIT |
| 英語・中国語のみ、非商用、完全自己ホスト | F5-TTS | 英語・中国語は完璧、それ以外は割り切る。CC-BY-NC |

## 言語別のスコア

生成した音声を Whisper で文字起こしし、元の文と比べた値です。

### bigram Jaccard（1.00 = 完全一致）

隣り合う 2 文字の組が、元の文とどれだけ重なるかを見る指標です。句読点の揺れに寛容なので、こちらを主な指標にしました。

| モデル | 日本語 | 英語 | 中国語 | 韓国語 | フランス語 | スペイン語 | ドイツ語 |
|---|---:|---:|---:|---:|---:|---:|---:|
| F5-TTS | 0.02 | 1.00 | 1.00 | 0.00 | 0.66 | 0.68 | 0.73 |
| XTTS-v2 | 0.80 | 1.00 | 1.00 | 0.63 | 1.00 | 1.00 | 1.00 |
| OpenVoice v2 | 0.77 | 1.00 | 0.73 | 0.86 | 1.00 | 1.00 | — |
| ElevenLabs | 0.93 | 1.00 | 0.70 | 0.93 | 1.00 | 1.00 | 1.00 |

### CER（文字誤り率、低いほど良い）

| モデル | 日本語 | 英語 | 中国語 | 韓国語 | フランス語 | スペイン語 | ドイツ語 |
|---|---:|---:|---:|---:|---:|---:|---:|
| F5-TTS | 0.86 | 0.00 | 0.00 | 0.88 | 0.24 | 0.29 | 0.30 |
| XTTS-v2 | 0.09 | 0.00 | 0.00 | 0.41 | 0.00 | 0.00 | 0.00 |
| OpenVoice v2 | 0.11 | 0.00 | 0.08 | 0.05 | 0.00 | 0.00 | — |
| ElevenLabs | 0.02 | 0.00 | 0.12 | 0.02 | 0.00 | 0.00 | 0.00 |

どちらも、文が正しく読まれたかを見る値です。声の印象は、次からの聴き比べで確かめてください。

## 検証条件

| 項目 | 値 |
|---|---|
| 参照音声 | 自分の声、24kHz mono 約10秒 |
| 参照音声の内容 | 「本日はお忙しい中お越しいただき…」という業務報告風の文 |
| 生成する文 | 7 言語ぶん、固有名詞なし |
| 文字起こし | faster-whisper large-v3 int8（CPU） |
| 主な指標 | bigram Jaccard |
| 補助の指標 | CER、WER（単語誤り率） |
| 実行環境 | macOS Apple Silicon、CPU |

次の参照音声 1 本を、全モデルに渡しました。

なお、Zenn では音声のインライン再生ができないため、音声はリンク先 (別タブ) での再生になります。インラインで聴き比べたい場合は[ブログ版](https://mohhh-ok.github.io/blog/posts/2026/06-20-ai10%E7%A7%92%E9%9F%B3%E5%A3%B0%E3%81%A77%E8%A8%80%E8%AA%9E%E3%82%BC%E3%83%AD%E3%82%B7%E3%83%A7%E3%83%83%E3%83%88%E7%94%9F%E6%88%90%E6%AF%94%E8%BC%83f5xttsopenvoiceelevenlabs/)をどうぞ。

[音声を再生 (ref.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-19-multilingual-voice-cloning-benchmark/reference/ref.wav)

参照音声だけは人が用意し、音声生成・文字起こし・比較は AI がほぼ自動で回します。初期は参照音声も macOS の「say」コマンドで作っていましたが、人間の声のほうが実際の結果に近づくだろうと考えて切り替えました。

TTS を横断的に比べられる所はなかなかなく、特に日本語では皆無のようだったので、自分で比較してみた次第です。

## 日本語の聴き比べ

ElevenLabs が実質完璧でした。XTTS-v2 も内容は一致しましたが、声の印象が少し変わります。

元の文: 皆さん、こんにちは。本日は新しい機能についてご紹介します。どうぞよろしくお願いいたします。

### ElevenLabs（bigram 0.93 / CER 0.02）

[音声を再生 (elevenlabs/ja.mp3)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-19-multilingual-voice-cloning-benchmark/output/elevenlabs/ja.mp3)

書き起こし: 「皆さんこんにちは。本日は新しい機能についてご紹介します。どうぞよろしくお願いいたします。」

「皆さん、こんにちは」の読点が抜けただけで、CER 0.02 は計測誤差レベルです。明るく聞きやすい印象です。

### XTTS-v2（bigram 0.80 / CER 0.09）

[音声を再生 (xtts/ja.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-19-multilingual-voice-cloning-benchmark/output/xtts/ja.wav)

書き起こし: 「みなさんこんにちは 本日は新しい機能についてご紹介しますどうぞよろしくお願いいたします」

句読点が落ち、「皆さん」が「みなさん」とひらがなになっただけで、音節は完全に揃っています。WER は 1.00 ですが、Whisper 側の単語の区切り方の影響で、内容は実質完璧です。

ただし声が微妙に変わって、暗くなっている印象があります。

### OpenVoice v2（bigram 0.77 / CER 0.11）

[音声を再生 (openvoice/ja.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-19-multilingual-voice-cloning-benchmark/output/openvoice/ja.wav)

書き起こし: 「皆さん、今日は本日は新しい機能についてご紹介します。どうぞよろしくお願いいたします。」

「こんにちは」が「今日は」になり、続く「本日は」と重なっています。後半は完璧です。MeloTTS で合成してから声を変える 2 段構成なので、MeloTTS の発音ミスがそのまま乗る感じです。

また、外国人が日本語を喋っているような印象があります。

### F5-TTS（bigram 0.02 / CER 0.86）

[音声を再生 (f5_tts/ja.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-19-multilingual-voice-cloning-benchmark/output/f5_tts/ja.wav)

書き起こし: 「お待ちしております。」

完全破綻です。全く別の文を 10 秒分発話しています。使ったモデル F5-TTS_v1_Base は、学習データ（Emilia 10万時間）が英中ベースで日本語が薄く、文として成立しません。

## 韓国語の聴き比べ

一番良いのは ElevenLabs、OSS なら OpenVoice v2 です。韓国語は隠れた山場で、各モデルの傾向が一番ハッキリ出ました。

元の文: 여러분 안녕하세요. 오늘은 새로운 기능을 소개해 드리겠습니다. 잘 부탁드립니다.

### ElevenLabs（bigram 0.93 / CER 0.02）

[音声を再生 (elevenlabs/ko.mp3)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-19-multilingual-voice-cloning-benchmark/output/elevenlabs/ko.mp3)

書き起こし: 「여러분 안녕하세요. 오늘은 새로운 기능을 소개해드리겠습니다. 잘 부탁드립니다.」

違いは「소개해 드리겠습니다」のスペースが欠けた点だけです。

### OpenVoice v2（bigram 0.86 / CER 0.05）

[音声を再生 (openvoice/ko.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-19-multilingual-voice-cloning-benchmark/output/openvoice/ko.wav)

書き起こし: 「여러분 안녕하세요. 오늘은 새로운 디넴을 소개해 드리겠습니다. 잘 부탁드립니다.」

「기능을」が「디넴을」に化けた 1 単語のほかは完璧です。

### XTTS-v2（bigram 0.63 / CER 0.41）

[音声を再生 (xtts/ko.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-19-multilingual-voice-cloning-benchmark/output/xtts/ko.wav)

書き起こし: 「여러분 안녕하세요 지지연의 플레임 대통령 오늘은 새로운 체험인행을 소개해 드리겠습니다. 잘 부탁드립니다.」

冒頭と末尾は完璧ですが、中盤に「지지연의 플레임 대통령（ジジヨンのフレーム大統領）」という元の文にないフレーズが混ざっています。文が崩れるのではなく、しっかり意味のある単語に化けるのが XTTS-v2 の怖いところです。

また、お腹が空いて力が出ないようなか細い声になっています。（参照音声にも問題ありかもしれませんが。なお私はしっかり食べています）

### F5-TTS（bigram 0.00 / CER 0.88）

[音声を再生 (f5_tts/ko.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-19-multilingual-voice-cloning-benchmark/output/f5_tts/ko.wav)

書き起こし: 「띠오, 띠오키오스, 셰오아춘아에드, 고유도바셰이웨이치오, 팅중웨이, 제찬…」

完全破綻で、意味のない音節列です。学習データに韓国語が薄いと、こうなります。

## 中国語の聴き比べ

中国語だけに使うなら、ElevenLabs より OSS 勢が上と覚えておいてよさそうです。F5-TTS と XTTS-v2 は完全一致で、ElevenLabs は今回唯一のミスがここで出ました。

元の文: 大家好，今天我将为大家介绍一项新功能，感谢您的参与。

### ElevenLabs（bigram 0.70 / CER 0.12）

[音声を再生 (elevenlabs/zh.mp3)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-19-multilingual-voice-cloning-benchmark/output/elevenlabs/zh.mp3)

書き起こし: 「大家好,今天我将为大家介绍已相信功能,感谢您的参与」

「介绍一项新功能」が「介绍已相信功能」に化けています。

### F5-TTS と XTTS-v2（完全一致）

[音声を再生 (f5_tts/zh.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-19-multilingual-voice-cloning-benchmark/output/f5_tts/zh.wav)

[音声を再生 (xtts/zh.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-19-multilingual-voice-cloning-benchmark/output/xtts/zh.wav)

## 英・仏・西・独の結果

この 4 言語では、F5-TTS の仏・西・独がやや崩れるほかは差がつきません。XTTS-v2 と ElevenLabs は 4 言語とも、OpenVoice v2 は出力できないドイツ語を除く 3 言語で CER 0.00 でした。

代表として、英語（XTTS-v2）とドイツ語（ElevenLabs）を置きます。

[音声を再生 (xtts/en.wav)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-19-multilingual-voice-cloning-benchmark/output/xtts/en.wav)

[音声を再生 (elevenlabs/de.mp3)](https://cdn.jsdelivr.net/gh/mohhh-ok/blog-examples@main/2026/06-19-multilingual-voice-cloning-benchmark/output/elevenlabs/de.mp3)

ほかの言語とモデルの音源は [GitHub の output/ ディレクトリ](https://github.com/mohhh-ok/blog-examples/tree/main/2026/06-19-multilingual-voice-cloning-benchmark/output) にあります。

## セットアップの注意点

XTTS-v2 と OpenVoice v2 は、そのままでは動かない所がありました。同じ所で止まったときの備忘です。検証コードの全体は [GitHub に公開](https://github.com/mohhh-ok/blog-examples/tree/main/2026/06-19-multilingual-voice-cloning-benchmark)しています。

### XTTS-v2

- TTS 0.22.0 が transformers 5.x と非互換（`BeamSearchScorer` が削除済み） → `pip install 'transformers<4.41'`
- PyTorch 2.6+ で `torch.load` の `weights_only=True` がデフォルトになった → `torch.serialization.add_safe_globals([XttsConfig, ...])` を冒頭に書く
- 日本語の前処理に `cutlet` と `unidic-lite` が必要
- 新しい torchaudio では `torchcodec` バックエンドが必須

### OpenVoice v2

今回一番ハマりました。

- `setup.py` のバージョン指定が古すぎて素直に入らない → `--no-deps` で本体だけ入れ、依存は個別にインストール
- `whisper-timestamped` の発話区間の検出（VAD）が、`torch.hub.load` で信頼確認を要求する → `~/.cache/torch/hub/trusted_list` に `snakers4_silero-vad` を事前登録
- `melo/text/chinese_bert.py` が `device='cpu'` を無視して MPS（Apple の GPU）に切り替える → `torch.backends.mps.is_available = lambda: False` で無効にする
- `converter.convert(..., message="")` が、電子透かしの処理で shape mismatch になる → `message` に空でない文字列を渡す
- macOS の APFS は大文字と小文字を区別しないため、`mecab-python3`（大文字 `MeCab`）と `python-mecab-ko`（小文字 `mecab`）が衝突する → 韓国語を動かすために後者だけ残し、`MeCab` は中身のない代用品にして MeloTTS の import を通した。この構成では日本語を再生成できない

詳細は [`scripts/generate_openvoice.py`](https://github.com/mohhh-ok/blog-examples/blob/main/2026/06-19-multilingual-voice-cloning-benchmark/scripts/generate_openvoice.py) の冒頭コメントにあります。

## Style-Bert-VITS2 を外した理由

Style-Bert-VITS2 JP-Extra も並べる予定でしたが、10 秒の音声 1 本ですぐ生成する今回の条件に合わず、対象外としました。

- **方式**: 追加学習なしで声をまねるゼロショットではなく、fine-tune（追加学習）が前提
- **参照音声**: 推奨は 1〜3 分で、今回の 10 秒では不足
- **学習環境**: 100 epoch の fine-tune は GPU 前提で、CPU では数時間オーダー

外部の評価値が欲しい場合は、第三者査読の比較論文 [arxiv:2505.17320](https://arxiv.org/abs/2505.17320)（Aoki et al. 2025, IEEE 採録）が参考になります。キャラクター演技音声 10〜15 分で fine-tune した Style-Bert-VITS2 JP-Extra は、全体の WER が 0.04、MOS（聞いた人による評価の平均）が 4.37 で、人間の原音と統計的有意差がありませんでした。ただし音声認識・データセット・指標が全部違うので、本記事の数字とは並べないでください。

## 声の悪用への備え

今回、自分の声のクローンを 4 モデルで作って公開しました。声がクローン素材として晒される点を心配する向きもあるかもしれませんが、私は腹を括る時代に来ていると思っています。

YouTube・Podcast・Zoom 録画・カンファ登壇など、10 秒の声があればクローンは作れます。発話する仕事をしている限りクローン可能性は実質 100% で、「公開しない」防御はもう成立していません。

「クローンされること」は防げませんが、「悪用されて被害が出ること」は防げます。実効性のある防御は、次の 3 層だと考えています。

- **個人**: 家族間のコードワードを決める。銀行の声紋認証を切る。「DM で金の話は絶対しない」を普段の方針として公開しておく
- **習慣**: 連絡を受けた側が掛け直す。連絡が来た経路ではなく、自分が知っている別の経路を使う
- **技術**: 「本物に署名する」仕組み（C2PA や Content Credentials）を使う。公人が正規の発言に署名し、署名がなければ真偽不明として扱う

「私の声でこういう発言がされていますがそれは私ではありません」と即座に否認できる準備こそが、防御の本体だと思います。

## 参考

以下は AI が参照したと思われるサイトです。検証しておりませんので、そのつもりでご参照いただければ幸いです。

- F5-TTS 論文: [arXiv:2410.06885](https://arxiv.org/abs/2410.06885)
- XTTS: [arXiv:2406.04904](https://arxiv.org/abs/2406.04904)
- OpenVoice: [arXiv:2312.01479](https://arxiv.org/abs/2312.01479)
- Style-Bert-VITS2: [GitHub](https://github.com/litagin02/Style-Bert-VITS2) / [評価論文](https://arxiv.org/abs/2505.17320)
- faster-whisper: [GitHub](https://github.com/SYSTRAN/faster-whisper)
