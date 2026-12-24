---
title: "cold start実測: RunPod Serverless vs Cloud Run GPU (serverless GPU L4)"
emoji: "❄️"
type: "tech"
topics: ["ai", "gpu", "runpod", "googlecloud", "serverless"]
published: true
---

「RunPod のほうが cold start（停止した状態からの起動）が早い」という噂を確かめるため、RunPod Serverless と Cloud Run GPU で同じ処理を実測しました。中央値は RunPod のほうが速い結果でした。ただし画像生成の SDXL では RunPod が 4 回中 1 回だけ 61s かかり、最悪ケースは Cloud Run のほうが速くなりました。

## 結論

各条件 3〜4 回の観測範囲での話です。

- **ふだんの速さを取るなら RunPod**: 中央値は SDXL で 12.92s 対 38.63s、音声認識の Whisper で 3.44s 対 16.79s でした
- **最悪ケースを抑えたいなら Cloud Run**: SDXL の最悪値は RunPod が 61.47s、Cloud Run が 40.65s でした
- **RunPod の遅い 1 回は予測できない**: SDXL は 4 回中 3 回が 12s 台で、1 回だけ約 5 倍かかりました

回数が少なく、統計的信頼区間は取れません。傾向として読み、production の前に自分の環境で追試してください。

![cold start 実測結果 n=4 (点は個々のラウンド)](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/07-04-cold-start-comparison.svg)

## 実測結果

時間は、停止した状態のサービスにリクエストを送ってから、応答を受け取るまでです。「間隔」は、前のリクエストから空けた時間です。

|回 | 間隔 | RunPod SDXL | RunPod Whisper | Cloud Run SDXL | Cloud Run Whisper|
|---|---|---|---|---|---|
|Round 2 | ~2 min | 12.97s | 2.49s | 39.12s | 19.45s|
|Round 3 | 20 min | **61.47s** | 4.72s | 34.78s | 16.79s|
|Round 4 | 32 min | 12.86s | 3.58s | 38.13s | 15.97s|
|Round 5 | 20 min | 12.22s | 3.31s | 40.65s | 500 (\*)|

\* 音声の取得元の HuggingFace CDN が 429（リクエスト過多）を返したための失敗です。cold start の性能とは無関係なので、集計から除きました。

Round 1 は構成や測り方が違うため、表に入れず後の節で触れます。

|条件 | 回数 | 中央値 | 範囲 | 最大 / 最小|
|---|---|---|---|---|
|RunPod SDXL | 4 | 12.92s | 12.22 - 61.47s | 5x|
|Cloud Run SDXL | 4 | 38.63s | 34.78 - 40.65s | 1.17x|
|RunPod Whisper | 4 | 3.44s | 2.49 - 4.72s | 1.9x|
|Cloud Run Whisper | 3 | 16.79s | 15.97 - 19.45s | 1.22x|

## 選び方

|状況 | 推奨|
|---|---|
|最悪ケースを予測して SLO（応答時間などの目標値）を決めたい | Cloud Run 寄り|
|10GB 以上のモデルに間欠的にアクセスし、まれな遅延が気になる | Cloud Run 寄り|
|常時アクセスがある想定で、ユーザ体感の p50（中央値）を速くしたい | RunPod 寄り|
|3GB 以下のモデルを使う | RunPod 寄り（今回の観測では大きな遅れが出なかった）|
|1 つの endpoint で複数のモデルを切り替える | RunPod|

大きなモデルでアクセス間隔がまちまちなら、Cloud Run の予測しやすさが効きます。RunPod は、Network Volume（worker につなぐ保存領域）に複数のモデルを並べて切り替えられるのが魅力で、実験的な用途で有利です。

## RunPod のばらつき

SDXL の 61s は、停止していた時間の長さだけでは説明できません。同じ 20 min の間隔でも Round 3 は 61.47s、Round 5 は 12.22s で、より長い 32 min の Round 4 は 12.86s でした。私も最初は 1 回だけ測って 61s が出たので、「20 min で cache が失効する」と早合点しかけました。

RunPod には、snapshot を使う FlashBoot という起動の仕組みがあります。RunPod の docs / community の回答では、その cache がいつ消えるかは非公開です。システム全体の混み具合や、snapshot が最近使われたかどうかなどで動的に変わります。

ユーザ側から予測はできないので、「たまに遅い」現象として受け止めるしかありません。4 回中 1 回という頻度も、真の値は不明です。

Whisper では大きな遅れは出ませんでした。ただし 4 回だけなので、今回引かなかっただけの可能性があります。

## Cloud Run のばらつき

Cloud Run は、SDXL の 4 回も Whisper の 3 回も ±5s に収まりました。今回の範囲では、待ち時間の見積もりを立てやすい結果です。

ただし「本質的に安定」と一般化するには証拠不足で、より長い期間と多くの回数での測定が要ります。

## RunPod を速くする配置

RunPod の cold start を早くしたければ、image を軽く保ち、モデルの weight（重みファイル）は Network Volume に置くのが正解です。同じ SDXL で、配置を変えて比べました。

|weight の配置 | 起動時の転送 | cold start|
|---|---|---|
|image に同梱（Round 1） | us-central1 の Artifact Registry から RunPod US-NE-1 へ 15GB の image を pull | 207.65s|
|Network Volume に保存（Round 2） | 4GB の image を pull し、HuggingFace から volume へ 6.5GB をダウンロード | 91.57s|

Artifact Registry からの pull より、HuggingFace から volume へのダウンロードのほうが速い結果でした。HuggingFace のファイルが CDN に分散配置されているためです。ただし、高速転送の hf_transfer を有効にした場合の話です。

## 測るときの注意点

- **Cloud Run は redeploy から 15 min 以上空ける**: Round 1 では SDXL で **1.88s** が出て、「Cloud Run クソ速いじゃん」とツイートしそうになりました。実際は redeploy の 5 分後に送ったため、startup probe（起動確認）用の container がまだ生きていただけでした。今回最も注意した落とし穴です
- **RunPod では cu128 以上の image を使う**: SDXL を cu124 で試すと、Blackwell MIG（1 枚の GPU を分割した区画）で hang します。L4 を指定しても Blackwell が割り当てられる可能性があります
- **同じ音声 URL を使い回さない**: 今回は全リクエストで共有し、累計 24 回取得したところで 429 になりました。production では音声を volume や GCS に置きます

## 測定条件

GPU は両者で異なり、純粋な L4 同士の比較ではありません。RunPod で `gpuTypeIds:["NVIDIA L4"]` を指定しましたが、同じ 24GB の AMPERE_24 pool の中から Blackwell MIG が割り当てられました。メモリは同じ 24GB class で、処理の完遂にも応答時間にも問題はありませんでした。

|項目 | Cloud Run | RunPod Serverless|
|---|---|---|
|GPU | NVIDIA L4 (24GB) | RTX PRO 6000 Blackwell MIG 1g.24gb|
|Region / DC | us-central1 | US-IL-1|
|weight の配置 | image に同梱（image は約 15GB） | Network Volume STANDARD 20GB（HuggingFace から取得）|
|min/max instances | 0 / 1 | 0 / 1|
|リクエストがないとき | 約 15 min で 0 台になる | 5s で worker が停止し、FlashBoot の snapshot を使う|

- **SDXL**: SDXL Base 1.0（Diffusers、fp16、25 steps、1024×1024、prompt は "A photo of an astronaut riding a horse"）
- **Whisper**: Whisper large-v3（faster-whisper、fp16）で 30s の英語音声を文字起こし
- **image**: 両者とも `pytorch/pytorch:2.11.0-cuda12.8-cudnn9-runtime` ベース
- **測定元**: 東京の Mac から送信し、送信から応答受信までの実時間を jsonl に記録。両 region とも往復の通信時間（RTT）は約 150ms

## 検証コード

すべての Dockerfile、handler、リクエスト送信用の script、生の jsonl は [blog-examples](https://github.com/mohhh-ok/blog-examples/tree/main/2026/07-04-serverless-gpu-cold-start-benchmark) に公開しています。同じ検証を再現したい人はどうぞ。
