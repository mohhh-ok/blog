---
title: "RVMとMatAnyone2のVideo Matting halo は「撮影由来」か「コード由来」か切り分けた"
emoji: "🟢"
type: "tech"
topics: ["ai", "python", "pytorch", "opencv", "matting"]
published: true
---

グリーンバックで撮った動画から人物を切り抜くと、RVM でも MatAnyone 2 でも輪郭に緑の縁（halo）が残りました。最初はモデルの学習バイアスだと思っていました。Mac M2 で両方を動かしてコードを読むと、別々の 2 つの原因が絡んでいました。

## 結論

| 原因 | 出るモデル | 対策 |
|---|---|---|
| 撮影時に緑の光が輪郭へ回り込む（green spill） | 両方。緑バックの素材だけ | 切り抜いた後に緑を抜く処理（despill）を入れる |
| 推論スクリプトが透明部分を緑で塗っている | MatAnyone 2 だけ。背景の色に関係なく出る | スクリプトの塗り色を黒に変える |

緑バックの素材では、もう一方のモデルに替えても緑の縁は消えません。

緑の強さは **ΔG = G − (R+B)/2** で測りました。輪郭 3px 帯の平均色から計算し、+12 前後が目視の境目です。この記事だけの簡易指標です。緑バックと自然背景の 2 条件で測ると、原因が分かれます。

![halo ΔG を入力条件で分離した表](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/07-02-halo-cause-matrix.svg)

![緑背景 talking head の入力フレーム](https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-02-matting-halo-comparison/output/source.webp)

## 緑の縁の消し方

### 緑を抜く処理（despill）を足す

緑バックの素材なら、どちらのモデルでも必要です。切り抜きの後段に入れます。

```python
# G を (R+B)/2 で頭打ち
g = np.minimum(g, (r.astype(np.int32) + b.astype(np.int32)) // 2)
```

適用するのは、不透明度（alpha）のしきい値で人物側と判定した所だけです。被写体が緑を着ていなければ、副作用なしで緑の縁が消えます。輪郭のどこまでを人物側とするかは、緑の縁の除去と緑の衣装の保護のトレードオフになります。

### MatAnyone 2 の塗り色を変える

MatAnyone 2 では、推論スクリプトの `bgr = [120, 255, 155]` を `[0, 0, 0]` に変えます。塗り色による緑はこれで消えます。撮影時の緑の光は残るので、緑バックの素材では despill も必要です。

## 用途別の選び方

- **透明背景で書き出し、任意の背景に載せる**: RVM が優位です。緑バックでは互角ですが、自然背景では MatAnyone 2 にだけ塗り色の緑が残ります。MatAnyone 2 を使うなら塗り色の変更は必須で、直せば同等になります
- **ごちゃついた背景や細い髪の輪郭の質を追う**: MatAnyone 2 の領分ですが、別途検証が必要です

| モデル | 発表 | 特徴 |
|---|---|---|
| [Robust Video Matting (RVM) mobilenetv3](https://github.com/PeterL1n/RobustVideoMatting) | WACV 2022 | 人物を自動検出する。事前のマスクは不要 |
| [MatAnyone 2](https://github.com/pq-yang/MatAnyone2) | CVPR 2026 Highlight | 最初のフレームのマスクを渡す前提 |

MatAnyone 2 の売りは、細い髪・半透明の布・動きぶれ・ごちゃついた背景です。緑の縁への対策を主な目的としたモデルではありませんが、輪郭が綺麗なら緑の縁も減るだろうと予想し、RVM と比べました。

速度は、1280x720・956 フレームを Mac M2（MPS）で推論した時間です。

- RVM (mobilenetv3): 約 48 秒（約 20 fps）
- MatAnyone 2: 数分（RVM の 5〜7 倍程度。正確な計測は別記事で）

## 緑バックでの比較

緑バックでは、両モデルに同程度の緑が残りました。フレーム 480/956 を白背景に合成した結果です。

![白背景に合成した比較](https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-02-matting-halo-comparison/output/side_white.webp)

輪郭の拡大です。

![白背景合成のクロップ](https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-02-matting-halo-comparison/output/side_white_crop.webp)

赤背景に合成すると、緑が最もはっきり出ます。

![赤背景に合成した比較](https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-02-matting-halo-comparison/output/side_red.webp)

推論コードの出力は、不透明度（alpha）と人物の色（foreground）に分かれています。alpha だけを見ると、半透明の帯は MatAnyone 2 のほうが狭く、勾配も強めです。

![alpha channel の比較](https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-02-matting-halo-comparison/output/side_alpha.webp)

フレーム 50 / 200 / 400 / 600 / 800 の測定結果です。

| 指標 | MatAnyone 2 | RVM (mobilenetv3) |
|---|---|---|
| 透明の割合 (α<10) | 73.5-74.3% | 73.5-74.3% |
| 不透明の割合 (α>245) | 25.3-26.0% | 25.1-25.9% |
| 半透明の割合 | 0.4-0.5% | 0.6-0.7% |
| foreground の透明部分が緑の割合 | 100% | 96.8-99.2% |
| foreground の輪郭が緑の割合 | 72-75% | 45-47% |
| 白合成後、輪郭帯のうち緑がかった部分の割合 | 32-39% | 32-34% |
| 白合成後、輪郭帯の平均 RGB | (228, 243, 229) | (218, 226, 211) |
| 白合成後、輪郭帯の ΔG | +12〜+14.7 | +11.8〜+12.8 |

この数字だけでは原因が分かりません。撮影時の緑の光が原因なら、自然背景では消えるはずです。モデルやスクリプトが原因なら、自然背景でも残るはずです。

## 自然背景での比較

自然背景では RVM の緑が消え、MatAnyone 2 の緑は残りました。素材は、pexels の医療オフィス風の動画（人物が話すもの、15 秒、720p、30fps、緑の要素なし）です。手順は緑バックのときと同じです。

![自然背景の入力フレーム](https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-02-matting-halo-comparison/output/natural_source.webp)

白背景に合成した結果です。

![自然背景・白背景合成](https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-02-matting-halo-comparison/output/natural_side_white.webp)

フレーム 50/150/250/350 の測定結果です。

| 指標 | MatAnyone 2 | RVM |
|---|---|---|
| 透明の割合 | 79.4% | 79.3-79.4% |
| 不透明の割合 | 19.7-19.8% | 19.4-19.6% |
| 半透明の割合 | 0.8% | 1.1-1.2% |
| foreground の四隅（透明部分）の色 | (154, 254, 119)、標準偏差 0 | (~127, ~101, ~109)、標準偏差 24-32 |
| 輪郭帯の平均 RGB | (220, 236, 225) | (213, 208, 214) |
| **輪郭帯の ΔG** | **+13** | **−5.5** |

- **RVM**: ΔG は −5.5 で、わずかに赤紫寄りです。緑バックで出た +12 は、撮影時の緑の光が原因と確定しました
- **MatAnyone 2**: ΔG は +13 で、緑バックのときと変わりません。スクリプトの塗り色が、半透明の帯を通して輪郭に染み出しています

白背景ではわずかな差ですが、赤背景では補色の関係で大きく見えます。MatAnyone 2 は髪の輪郭に緑の縁がはっきり見え、RVM は赤に自然に溶けています。

![自然背景・赤背景合成](https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-02-matting-halo-comparison/output/natural_side_red.webp)

| モデル | 赤合成後、輪郭帯の平均 RGB | G − B |
|---|---|---|
| MatAnyone 2 | (181, 54, **43**) | **+11**（緑が残る） |
| RVM | (180, 52, **58**) | **−6**（わずかに青、緑なし） |

任意の背景に載せる素材では、MatAnyone 2 のこの緑が致命傷になります。塗り色を直さずに書き出すと確実に破綻します。

## 透明部分が緑になる理由

緑バックの foreground を alpha なしで表示すると、両モデルとも透明部分が緑です。

![foreground の RGB のみを抽出](https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-02-matting-halo-comparison/output/side_fgr.webp)

ここで「モデルが緑を学習している」と結論しかけましたが、間違いでした。緑はコードの仕様から来ているので、foreground の色だけを見てモデルのせいだと判断しないほうがよいです。

### RVM

`model/model.py:62` では、入力の色にモデルが出した補正の差分を足しています。

```python
fgr = fgr_residual + src
fgr = fgr.clamp(0., 1.)
```

緑バックで透明部分が緑なのは、入力の緑がもとになっているからです。

ただし、入力の色がそのまま出るわけでもありません。学習では透明部分の色の正しさを問わないため、補正は自由な値を取れます。自然背景では、入力が (226, 194, 185) の明るい壁でも、foreground は (125, 99, 107) まで暗くなっていました。結果に関係しない部分なので、実害はありません。

### MatAnyone 2

`inference_matanyone2.py:72, 111` では、alpha=0 の部分を `(120, 255, 155)` で塗っています。

```python
bgr = (np.array([120, 255, 155], dtype=np.float32)/255)  # green screen to paste fgr
...
com_np = image_np / 255. * pha + bgr * (1 - pha)
```

モデルの予測でも学習バイアスでもなく、単なる後処理です。自然背景の foreground でも、透明部分は緑のままです。

![自然背景・foreground](https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-02-matting-halo-comparison/output/natural_side_fgr.webp)

数字だけで結論を出さず、実装を読み、複数の入力条件で検証する。遠回りに見えて、これが確実でした。

## 試した環境と手順

- ハード: Mac mini M2 24GB（推論は CUDA ではなく MPS）
- 環境: Python 3.11 + torch 2.12（MPS）
- 緑バックの入力: [mixkit の緑背景で人物が話す動画](https://mixkit.co/free-stock-video/man-talking-head-on-on-a-chroma-background-28287/) 1280x720 60fps 16 秒 956 フレーム

MatAnyone 2 の `pyproject` は、パッケージの取得先（index）が CUDA 前提なので、その指定を上書きします。GUI 用の `cchardet` はビルドで詰まるので、MatAnyone 2 を `--no-deps` 付きでインストールし、依存を自動で入れないようにします。

```bash
uv venv --python 3.11 .venv
source .venv/bin/activate
uv pip install 'torch>=2.4' 'torchvision'
uv pip install cython numpy Pillow opencv-python scipy tqdm einops \
  hydra-core av 'imageio==2.25.0' 'imageio[ffmpeg]' \
  'huggingface_hub==0.36.2' safetensors kornia easydict requests gitpython \
  'thinplate@git+https://github.com/cheind/py-thin-plate-spline'
uv pip install --no-deps -e .
```

新しい torchvision では `torchvision.io.read_video` が消えています。MatAnyone 2 の `read_frame_from_videos` の 1 箇所だけ、動画を読むライブラリ PyAV で書き直します。

MatAnyone 2 に渡す最初のマスクは、簡易クロマキーで作りました。HSV で緑を抜き、残った最大のかたまりを人物とします。

コード一式は [blog-examples/2026/07-02-matting-halo-comparison](https://github.com/mohhh-ok/blog-examples/tree/main/2026/07-02-matting-halo-comparison) に置いてます。uv のスクリプト 1 本で両モデルを回し、定量結果まで出ます。
