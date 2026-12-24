---
title: "写真1枚と音声から喋る動画を作る fal.ai のモデル4つを同じ入力で比べた"
emoji: "🗣️"
type: "tech"
topics: ["ai", "falai", "omnihuman", "heygen", "kling"]
published: true
---

写真 1 枚と音声から人物が喋る動画を作る fal.ai のモデル 4 つに、同じ写真と音声を渡して比べました。どれも口は音声に合わせて動きました。差が出たのは、価格・待ち時間・解像度・動きの大きさと、背景や肌の崩れ方です。

## 結論

価格なら FlashTalk、動きの安定なら HeyGen、動きの大きさなら OmniHuman、解像度なら Kling です。価格は 2026-10-11 に確認したものです。

- **FlashTalk**: 1 分 $1.20 で、ほかの 3 つ ($6.00〜9.60) の 1/5 以下です。出力は 448x768 と小さく、顔の細部はやわらかく見えます
- **HeyGen Avatar IV**: 背景と体の位置がほぼ動かず、待ち時間も 4 つで最短です。動くのは頭と表情だけで、手は動きません
- **OmniHuman v1.5**: 頭・手・表情が最もよく動きます。最も高く (1 分 $9.60)、太もも上まで写った写真では途中でカメラが寄り、背景の色も変わりました
- **Kling AI Avatar v2 Pro**: 1072x1904・30fps と最も高解像度です。肌がなめらかになってそばかすやほくろが薄くなり、上半身の写真では背景に約 0.5 秒、黒い塊が出ました

## 価格・時間・解像度

| モデル | 単価 | 1 分あたり | 出力 | 生成時間 (日本語 17.2 秒) |
| --- | --- | --- | --- | --- |
| OmniHuman v1.5 | $0.16/秒 | $9.60 | 704x1248・25fps | 411〜418 秒 |
| FlashTalk | $0.02/秒 | $1.20 | 448x768・25fps | 301〜342 秒 |
| HeyGen Avatar IV | $0.10/秒 | $6.00 | 720x1280・25fps | 178〜207 秒 |
| Kling AI Avatar v2 Pro | $0.115/秒 | $6.90 | 1072x1904・30fps | 447〜473 秒 |

- **費用**: 単価は fal の公開価格です。日本語と英語で作った 11 本の合計は、入力の生成を含めて約 $17.6 でした。fal が生成結果と一緒に返す課金秒数に単価を掛けた額で、実際の請求額は確かめていません
- **生成時間**: fal の待ち行列を含む実測なので、時間帯で変わります。FlashTalk は生成の処理そのものは 29〜38 秒で、残りは待ち行列でした。OmniHuman の英語版 (13.4 秒) は 509 秒かかりました。1 分の動画を作ったときの時間は測っていません
- **音声の長さの上限**: 入出力の仕様 (スキーマ) に書かれているのは OmniHuman だけです (1080p で 30 秒、720p で 60 秒)。1 分を超える動画を OmniHuman で作るなら、音声を分けて生成することになります。ほかの 3 つの上限は確かめていません
- **FlashTalk の向き**: スキーマには「768x448」とありますが、縦の写真を渡すと 448x768 の縦で返りました
- **Kling の長さ**: 出力は 17.333 秒で、音声 (17.17 秒) より 0.16 秒長くなりました

## 見た目の違い

生成した動画は、[ブログ版](https://mohhh-ok.github.io/blog/posts/2026/10-11-ai%E5%86%99%E7%9C%9F1%E6%9E%9A%E3%81%A8%E9%9F%B3%E5%A3%B0%E3%81%8B%E3%82%89%E5%96%8B%E3%82%8B%E5%8B%95%E7%94%BB%E3%82%92%E4%BD%9C%E3%82%8Bfalai%E3%81%AE%E3%83%A2%E3%83%87%E3%83%AB4%E3%81%A4%E3%82%92%E5%90%8C%E3%81%98%E5%85%A5%E5%8A%9B%E3%81%A7%E6%AF%94%E3%81%B9%E3%81%9F/)で横に並べて再生できます。写真は、上半身のものと、太もも上まで写ったものの 2 枚です。

同じ時刻のフレームを、左から OmniHuman・FlashTalk・HeyGen・Kling の順に並べます。

![上半身の写真から作った 4 本の 8 秒時点のフレーム。左から OmniHuman、FlashTalk、HeyGen、Kling。OmniHuman と Kling は写真に無かった手を胸の前に出している。FlashTalk と HeyGen は手が出ていない。背景はどれもグレーの壁のまま](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/10-11-photo-avatar-compare-upper.webp)

![太もも上の写真から作った 4 本の 14 秒時点のフレーム。左から OmniHuman、FlashTalk、HeyGen、Kling。OmniHuman だけ人物が大きく写り、背景が白からグレーに変わっている。ほかの 3 本は入力の写真と同じ構図と背景](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/10-11-photo-avatar-compare-full.webp)

### OmniHuman v1.5

身ぶりは最も豊かですが、構図と背景は入力どおりに保たれないことがあります。

- 頭の動き・まばたき・表情が 4 つで最も大きいです。上半身の写真では、写っていない手を画面の外から出して、指を立てたり胸の前で手を組んだりしました。指の数や形の崩れは見当たりませんでした
- 顔は元の人物と分かりますが、フレームによって輪郭や目元の印象が少し変わります
- 太もも上の写真では、6〜8 秒のあいだに背景が白っぽい色からグレーに変わりました (左上の明るさが 229 から 175 へ)。同時にカメラがゆっくり寄り、最後まで寄った構図のままです

![OmniHuman で太もも上の写真から作った動画を 0 秒から 2 秒ごとに 9 枚並べた図。最初の 4 枚は背景が白っぽく人物が小さい。5 枚目 (8 秒) から背景がグレーになり、人物が大きく写っている](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/10-11-photo-avatar-omnihuman-zoom.webp)

### FlashTalk

顔の細部はやわらかく見えます。歯の色と手のぶれが気になるフレームがありましたが、どちらも再生では気になりません。

- 顔は元の人物のままで、口は笑顔寄りの形が多めです
- 解像度が低いぶん、顔の細部はやわらかく見えます
- 英語版の 6.8〜7.2 秒、口が半分開いた場面で、歯が灰緑がかって見えるフレームがありました。影でそう見えるだけなのか、生成の崩れなのかは、解像度が低いので判別できません。再生では気になりません
- 太もも上の写真では手を前に出す身ぶりをします。手を出し入れする数フレームで手がぶれて半透明になりますが (日本語版 8〜10 秒付近)、速く動かした手のぶれに近く、再生では気になりません
- 背景の明るさは変わりませんが、細かな揺れは HeyGen より大きめでした

![FlashTalk で太もも上の写真から作った動画の腰まわりを 12 枚並べた図。下の段で両手を前に出す場面があり、そのうち数枚は手がぶれて半透明になっている。速く動かした手のぶれに近く、再生では気にならない](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/10-11-photo-avatar-flashtalk-hands.webp)

### HeyGen Avatar IV

背景と体の位置が最も安定していて、崩れは見当たりませんでした。

- 話し方の設定 `talking_style` が既定の stable のとき、体と手はほぼ動かず、頭のわずかな動きと表情・まばたきだけが動きます
- 顔は元の人物のままで、歯もきれいでした
- 背景の設定 `background` を指定しないと、元の写真の背景がそのまま残りました。スキーマ上の既定値は白の単色ですが、白には置き換わりませんでした
- 動画の上に別の映像を重ねる・人物を切り抜くといった後処理をするなら、位置が動かないぶん扱いやすいと思います (推測で、切り抜きは試していません)

### Kling AI Avatar v2 Pro

解像度は最も高い一方で、肌の質感が変わり、背景が一度崩れました。

- 上半身の写真では、手を作り出して胸の前で身ぶりをしました。手の形は自然で、速く動く場面で少しぶれる程度です
- 肌がなめらかになり、元の写真のそばかすやほくろが薄くなります。人物は元の写真と分かります
- 上半身の写真では、5.6〜6.1 秒に背景の左上に黒い塊が出て消えました
- 太もも上の写真では、体の位置も背景も安定していました

![Kling で上半身の写真から作った動画の 5.5〜6.1 秒を 0.1 秒ごとに 7 枚並べた図。2 枚目から 6 枚目にかけて、人物の左上の背景に黒い塊が現れて消えている](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/10-11-photo-avatar-kling-glitch.webp)

## 背景の揺れ

2 枚とも背景が安定していたのは HeyGen です。左上の背景 (幅 15%・高さ 12%) を切り抜き、隣り合うフレームの差の平均と、最初のフレームからの差の最大を出しました。値は 0〜255 の明るさの差で、小さいほど動いていません。

| モデル | 写真 | 隣のフレームとの差 (平均) | 最初のフレームとの差 (最大) |
| --- | --- | --- | --- |
| OmniHuman v1.5 | 上半身 | 0.26 | 12.3 |
| OmniHuman v1.5 | 太もも上 | 0.34 | 58.2 |
| FlashTalk | 上半身 | 0.31 | 2.6 |
| FlashTalk | 太もも上 | 0.38 | 2.2 |
| HeyGen Avatar IV | 上半身 | 0.11 | 3.9 |
| HeyGen Avatar IV | 太もも上 | 0.12 | 2.6 |
| Kling AI Avatar v2 Pro | 上半身 | 0.48 | 89.8 |
| Kling AI Avatar v2 Pro | 太もも上 | 0.10 | 3.9 |

OmniHuman の太もも上 (58.2) は背景の色が変わったこと、Kling の上半身 (89.8) は黒い塊が出たことによる値です。FlashTalk は、色は変わらないものの細かく揺れています。

## 口の動きと音声

4 つとも、口は入力の音声に合わせて動いていました。

日本語の口の形 (「こんにちは」の「こ」で母音「お」の形になるなど) は、4 つとも静止フレームで音に合う形が見られました。自然さの差は静止フレームでは判断できないので、「見た目の違い」の動画で見比べてください。

### 話し始めのずれ

無音から「こんにちは」に入るところで、口が動き出すタイミングと音声が鳴り出すタイミングの差を見ました。単位はフレーム (1 フレームは 40ms) で、正の値は映像の遅れです。

| モデル | 上半身 | 太もも上 |
| --- | --- | --- |
| OmniHuman v1.5 | +5 | +1 |
| FlashTalk | 0 | 0 |
| HeyGen Avatar IV | +2 | 0 |
| Kling AI Avatar v2 Pro | -1 | -1 |

OmniHuman の上半身だけ、口が 200ms 遅れて動き出しました。ほかは ±2 フレーム以内です。

### 音量と口の動きの相関

音声の音量が変わるときに口も動いているかを、次の手順で数字にしました。

1. 口元を固定位置で切り抜き、隣り合うフレームの差を口の動きの量とする
2. 音声の音量の変化を 25fps で並べ、口の動きの量との相関を出す
3. 比較のため、同じ動画に別の音声を組み合わせた相関も出す

| モデル | 上半身 | 太もも上 |
| --- | --- | --- |
| OmniHuman v1.5 | 0.26 | (使えない) |
| FlashTalk | 0.28 | 0.29 |
| HeyGen Avatar IV | 0.16 | 0.11 |
| Kling AI Avatar v2 Pro | 0.18 | 0.22 |

別の音声と組み合わせた値は -0.07〜0.01 で、4 つともそれより高く出ています。

この値でモデルの順位は付けていません。値の差は、口の開け方の大きさや、頭の動きで切り抜きがずれる影響が大きいと見ています (推測)。OmniHuman の太もも上は、カメラが寄って 6 秒以降に切り抜きが口から外れたため使えませんでした。

## 選び方

- **価格を抑えたい、小さな画面で見せる**: FlashTalk。解像度 (448x768) で足りるかを先に確かめてください
- **背景や人物の位置を動かしたくない、待ち時間を短くしたい**: HeyGen。手振りは出ません
- **身ぶりや表情を大きくしたい**: OmniHuman。広めの構図の写真ではカメラが寄ることがあり、出力の構図は入力どおりにならない場合があります
- **高解像度で出したい**: Kling。肌の質感が変わる点と、まれに背景が崩れる点を確認してください

## 比べた条件

### モデルと設定

- **OmniHuman v1.5** (`fal-ai/bytedance/omnihuman/v1.5`): 解像度 `resolution` は 720p です。スキーマの説明に「720p のほうが速く品質も高い」とあるためです。`turbo_mode` と `prompt` は指定していません
- **FlashTalk** (`fal-ai/flashtalk`、SoulX-FlashTalk 14B): 入力は写真・音声と、生成の乱数を決める `seed` (42) だけです
- **HeyGen Avatar IV** (`fal-ai/heygen/avatar4/image-to-video`): 縦横比 `aspect_ratio` は 9:16、`resolution` は 720p、`talking_style` は既定の stable です。`background` は指定していません
- **Kling AI Avatar v2 Pro** (`fal-ai/kling-video/ai-avatar/v2/pro`): `prompt` は既定の "." です

作ったのは計 11 本です。日本語は写真 2 枚 × 4 モデルの 8 本、英語は上半身 × 3 モデルの 3 本です。英語から Kling を外したのは、予算 $20 に収めるためです。

11 本を同時に fal の待ち行列に入れ、投入から結果の取得までの時間を測りました。スキーマも 2026-10-11 に確認したものです。

### 入力の写真

実在の人物は使わず、`fal-ai/flux-2-pro` で 2 枚生成しました。どちらも 1088x1920 (9:16)、PNG です。

![入力に使った 2 枚の写真。左は胸から上の女性で、紺のジャケットに白いブラウス、薄いグレーの壁の前。右は太ももから上の女性で、水色のブラウスとベージュのパンツ、白っぽい壁の前。両腕は体の横に下ろしている](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/10-11-photo-avatar-inputs.webp)

- 上半身 (seed 1011): "Photorealistic smartphone-style portrait photo of a Japanese woman in her late 20s, framed from the chest up, facing the camera directly, calm friendly expression with lips gently closed, shoulder-length dark hair, wearing a navy blazer over a white blouse, plain light gray studio wall background, soft even front lighting, sharp focus, natural skin texture, hands out of frame"
- 太もも上 (seed 1012): "Photorealistic photo of a Japanese woman in her 30s standing upright, framed from the knees up, facing the camera directly, relaxed posture with both arms hanging naturally at her sides, calm friendly expression with lips gently closed, hair tied back, wearing a light blue blouse and beige wide trousers, plain off-white studio background, soft even lighting, sharp focus, natural skin texture"。膝上を指定しましたが、出力は太もも上までになりました。手は写っています

### 入力の音声

`fal-ai/minimax/speech-02-hd` で作りました。声の種類 `voice_id` は `Calm_Woman`、速さ `speed` は 1、形式は mp3 です。写真が 2 枚とも女性なので、両方に同じ声を使いました。

- 日本語 (17.2 秒、`language_boost` は Japanese): 「こんにちは。今日は、写真一枚から話す動画を作れる、新しい機能をご紹介します。撮影スタジオに行かなくても、お手持ちの写真と原稿だけで、ナレーション付きの動画がすぐに完成します。ぜひ一度、お試しください。」
- 英語 (13.4 秒、`language_boost` は English): "Hi there. Today I'd like to show you a new feature that turns a single photo into a talking video. No studio and no camera crew. Just upload your picture, add a script, and your narrated video is ready in minutes. Give it a try."

## 結果の限界

- 写真 2 枚・音声 2 本・各組み合わせ 1 回の生成です。`seed` を変えたり生成し直したりしたときに、結果がどれだけ変わるかは測っていません
- 見た目の所見は、各動画から等間隔に切り出した 6 枚のフレームと顔の拡大を目で見たものです。崩れが疑わしい場面は前後を 0.1〜0.4 秒間隔で切り出して確かめました
- 口と音声の相関は、顔を検出せず固定位置で切り抜いた値なので、頭が大きく動く出力では下がります。目視の補助として扱ってください
- OmniHuman v1 (v1.5 の旧版)、Mirage Avatar X、InfiniTalk、VEED Fabric 1.0、LongCat Single Avatar、Creatify Aurora も fal にありますが、試していません

## 参考

- [OmniHuman v1.5 (fal.ai)](https://fal.ai/models/fal-ai/bytedance/omnihuman/v1.5)
- [FlashTalk (fal.ai)](https://fal.ai/models/fal-ai/flashtalk)
- [HeyGen Avatar IV image-to-video (fal.ai)](https://fal.ai/models/fal-ai/heygen/avatar4/image-to-video)
- [Kling AI Avatar v2 Pro (fal.ai)](https://fal.ai/models/fal-ai/kling-video/ai-avatar/v2/pro)
