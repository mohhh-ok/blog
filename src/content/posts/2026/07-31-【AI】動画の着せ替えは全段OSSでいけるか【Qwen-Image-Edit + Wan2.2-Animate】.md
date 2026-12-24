---
title: "【AI】動画の着せ替えは全段OSSでいけるか【Qwen-Image-Edit + Wan2.2-Animate】"
pubDate: 2026-07-31
categories: ["AI"]
---

こんにちは、フリーランスエンジニアのmohです。

動画に写っている人物の服を参照画像の服に差し替える「動画着せ替え」を、オープンウェイト（重みが公開されている）のモデルだけで試しました。ブレザーも着物も、差し替えた動画を作れました。ただし、服の形によっては、元の動画の背景と顔を保てません。

## 結論

- **オープンウェイトで足りる場合**: 新しい服が、元の動画で人物が写っている範囲に収まるとき。Qwen-Image-Edit（Apache-2.0）で静止画を着せ替え、Wan2.2-Animate の replace mode（元の動画に人物だけを合成するモード）で動画にすれば、背景も顔も保てます。ブレザーでは、クローズドの Kling O3 edit と並べても目視で差が付きませんでした。
- **手を打てば済む場合**: 着物の丈が短くなり、元のパンツが覗くとき。参照画像を作り直すと直りました。
- **諦める物が出る場合**: ボールガウンのように、服が人物の範囲からはみ出すとき。move mode を使うことになり、背景は似た別物に替わり、顔も変わります。背景と顔の保持が要件なら、現状は Kling を選ぶことになります。

動画の品質は、その前に作る静止画と参照画像で決まります。確認の手間は、安く作り直せるそちらにかけるのが正解です。

## 差し替えの結果

### ブレザー

左がオープンウェイトだけの構成（Qwen-Image-Edit → Wan2.2-Animate の replace mode）、右が Kling O3 edit です。

<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-31-outfit-swap-oss-vs-closed/output/20-video-tartan-oss-vs-kling.webp" alt="左: 全段OSS、右: Kling O3 edit" width="440" />

柄の忠実度、顔の保持、パンツと背景の保全のいずれも、目視で差が付きませんでした。ライセンスの縛りがある案件でも、replace mode で足りる着せ替えなら、オープンウェイトだけで製品品質が出せます。

### 着物

丈の正しい参照画像を使うと、足首丈・袂・帯が最終フレームまで保たれました。Qwen-Image-Edit → Wan2.2-Animate の move mode で作った動画です。

<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-31-outfit-swap-oss-vs-closed/output/33-video-kimono-long-oss.webp" alt="全段OSSで着物への差し替えが成立した動画" width="200" />

Kling O3 edit は、動画 1 本にプロンプトを添えるだけで、着物への差し替えも 1 段で処理します。

<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-31-outfit-swap-oss-vs-closed/output/22-video-kimono-kling.webp" alt="Kling O3 edit はプロンプトのみで着物に差し替える" width="200" />

着物もオープンウェイトだけで作れますが、参照画像の丈を先に確かめる必要があります。

### 背景のある動画

ここまでの動画は白いスタジオ背景です。街角を背景にした素材でも試しました。

ブレザーを replace mode で差し替えると、背景は本物のまま残ります。元の動画の上に人物だけを合成するためです。左が replace mode、右が Kling で、どちらも背景・歩行者・車列を保持しています。

<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-31-outfit-swap-oss-vs-closed/output/44-video-bg-replace-vs-kling.webp" alt="左: replace mode、右: Kling。どちらも背景保持" width="440" />

着物を move mode で差し替えると、背景が替わります。左が元の動画、右が出力です。一見同じ街に見えますが、別物です。

<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-31-outfit-swap-oss-vs-closed/output/45-video-bg-source-vs-move.webp" alt="左: 元動画、右: move mode。背景が似て非なるものに置き換わる" width="440" />

原因は静止画の着せ替えにあります。Qwen-Image-Edit は画像全体を作り直すため、建物・車列・標識の配置は保たれても、拡大すると歩行者の姿勢や車の細部が変わっています。move mode は、この静止画の背景を使います。

<div style="display:flex; gap:1rem; align-items:flex-start; flex-wrap:wrap; margin:1.5rem 0;">
<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-31-outfit-swap-oss-vs-closed/output/40-seed-portrait-bg.webp" alt="街角背景の元人物" width="180" />
<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-31-outfit-swap-oss-vs-closed/output/42-qwen-tartan-bg.webp" alt="Qwen で着せ替え。背景は意味的には保持されるがピクセルは別物" width="180" />
</div>

顔も、Qwen-Image-Edit と Wan2.2-Animate で 2 回作り直されるため変わります。全身と背景が入る構図では顔が小さく、並べると「似た別人」寄りになりました。白背景で顔が大きく写る素材では、軽微で済みました。replace mode と Kling は、元の動画の顔をほぼそのまま保持します。

背景と顔を保ちたいなら、replace mode で済む服かどうかが分かれ目です。済まない服なら Kling が候補ですが、着物を参照画像で指定する差し替えは未検証です。

## 作り方

1 つのモデルで済ませず、2 段に分けます。

1. 静止画: 人物の静止画に、参照画像の服を着せる
2. 動画: 着せ替えた静止画に、元の動画の動きを移す

![動画着せ替えパイプライン全体像](./07-31-outfit-swap-pipeline.svg)

分けるのは、失敗の 9 割が静止画で起きるからです。静止画は 1 枚数セントで作り直して目視で選べます。1 本数十セントの動画に進む前に、品質を確定できます。

次のように進めます。

1. **参照画像を目視で確かめる**。丈・衿・帯の位置など、服の構造まで見ます。基準はできるだけ数値にします。
2. **静止画を選別してから動画に進む**。動画の段階では、静止画の欠陥は直りません。
3. **まず replace mode を試す**。服が切り詰められたら move mode に切り替えます。
4. **出力を参照画像と見比べる**。失敗は「壊れた画」ではなく「自然な別の服」として出ます。機械的な破綻検知は効かず、自然かどうかではなく、参照と一致するかを目視で見るしかありません。

コードと全素材は [blog-examples](https://github.com/mohhh-ok/blog-examples/tree/main/2026/07-31-outfit-swap-oss-vs-closed) に置きました。

## 動画のモードの使い分け

Wan2.2-Animate には 2 つのモードがあります。

| モード | 仕組み | 背景・フレーミング | 服の制約 |
|---|---|---|---|
| replace mode | 元の動画から人物の範囲（人物マスク）を抜き出し、その内側に新しい人物を合成する | 元の動画のまま | マスクからはみ出す服は切り詰められる |
| move (animation) mode | 着せ替えた静止画をもとに、元の動画の動きだけを移す | 静止画側になる | マスクの制約がない |

同じ元動画と同じ静止画で、両モードを比べました。

まず着物です。左が replace mode、右が move mode です。意外にも、replace mode でも裾は切り詰められず、足首丈が出ました。

<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-31-outfit-swap-oss-vs-closed/output/34-video-kimono-replace-vs-move.webp" alt="左: replace、右: move。同じ着物静止画を両モードに通した比較" width="440" />

元の人物が暗色のジャケットと幅広のパンツを着ていて、着物が人物マスクにほぼ収まったためです。制約になるのは元の服の形ではなく人物マスクなので、収まれば着物でも replace mode が使えます。袖のボリュームだけは、move mode のほうが参照に忠実でした。

次に、裾が左右に大きく張り出すボールガウンです。静止画は Qwen-Image-Edit で作りました。

<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-31-outfit-swap-oss-vs-closed/output/51-qwen-ballgown.webp" alt="Qwen で着せたボールガウンの種静止画" width="180" />

これを両モードに通すと、差がはっきり出ました。

<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-31-outfit-swap-oss-vs-closed/output/52-video-ballgown-replace-vs-move.webp" alt="左: replace はガウンが切り詰められ破綻、右: move は広がりを保持" width="440" />

左の replace mode は広がりが切り詰められ、スカートが脚の形に沿って割れています。ビスチェとワイドパンツのような、実在しそうな服にも見えます。右の move mode は、参照どおりの広がりを保っています。

replace mode は背景と顔を保てる利点が大きいので、先に試すのが良さそうです。

## 静止画のモデルの使い分け

試着専用のモデルは、学習した範囲の服なら精密ですが、範囲の外では破綻します。着物のような服には、文章の指示で画像を編集するモデルを使います。同じ人物と同じ服の参照画像で、3 モデルを比べました。

| モデル | 種別 | ブレザー | 着物 |
|---|---|---|---|
| Kolors virtual try-on | 試着専用・クローズド | 成立 | 破綻 |
| Seedream edit | 指示で編集・クローズド | - | 成立 |
| Qwen-Image-Edit | 指示で編集・**Apache-2.0** | 成立 | 参照に忠実（下記） |

Kolors は、学習した範囲の洋服なら柄・格子・金ボタンまで正確です。着物は「ひざ丈のラップドレス + ロングブーツ」になり、衿・帯・袂の構造を作れませんでした。

<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-31-outfit-swap-oss-vs-closed/output/06-s2-kolors-kimono.webp" alt="Kolors の着物は破綻する" width="200" />

Seedream は、足首丈・広袖・衿合わせ・帯まで一発で正解しました。

<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-31-outfit-swap-oss-vs-closed/output/07-s3-seedream-kimono.webp" alt="Seedream は着物を正しく着せる" width="200" />

Qwen-Image-Edit は、ブレザーで Kolors と同水準の再現度が出ました。

<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-31-outfit-swap-oss-vs-closed/output/08-s4-qwen-tartan.webp" alt="Qwen-Image-Edit のブレザーは Kolors と同水準" width="200" />

一方、着物はひざ丈で止まり、裾から元のダークパンツが覗きました。

<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-31-outfit-swap-oss-vs-closed/output/09-s5-qwen-kimono.webp" alt="Qwen-Image-Edit の着物はひざ丈になった" width="200" />

当初は Qwen-Image-Edit の失敗と解釈しましたが、見直すと参照画像の着物自体がひざ丈でした。プロンプトでは ankle-length（足首丈）と指示していました。参照とプロンプトが矛盾したとき、Qwen-Image-Edit は参照を、Seedream はプロンプトを優先したことになります。着せ替え能力の優劣ではありません。

どちらが正しいかは用途次第です。Qwen-Image-Edit を使うなら、参照画像そのものを正しくしておきます。

## 参照画像の確認

### 欠陥の伝わり方

参照画像の欠陥は、モデルによっては、静止画を経て動画まで届きます。次は、ひざ丈の参照画像から作った着物の静止画を move mode に通した結果です。左が Seedream、右が Qwen-Image-Edit の静止画から作った動画です。

<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-31-outfit-swap-oss-vs-closed/output/21-video-kimono-seedream-vs-qwen.webp" alt="左: Seedream起点は足首丈、右: Qwen起点は静止画のひざ丈がそのまま伝播" width="440" />

右側は、ひざ丈とパンツの露出が、最初から最後のフレームまで補正されていません。私は参照画像について、マネキンの写り込みとぼけだけを確認していました。服の構造まで目視で確かめるべきだった、という反省です。

### 着物の作り直し

参照画像を縦長（portrait_16_9）に変え、丈を強調したプロンプトで作り直すと、1 発で足首丈になりました。今回は「帯から裾までの長さが、肩から帯までの長さの 1.5 倍以上」を合格の基準とし、実測 2.58 倍を確認してから進めました。この参照画像で Qwen-Image-Edit を再実行すると、裾が足首まで届き、パンツの露出もなくなりました。

<div style="display:flex; gap:1rem; align-items:flex-start; flex-wrap:wrap; margin:1.5rem 0;">
<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-31-outfit-swap-oss-vs-closed/output/30-ref-kimono-long.webp" alt="作り直した足首丈の着物参照" width="180" />
<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-31-outfit-swap-oss-vs-closed/output/31-s5b-qwen-kimono-long.webp" alt="Qwen-Image-Edit は足首丈を正しく出した" width="180" />
</div>

ただし、作り直した参照画像は、平置きではなく、見えないマネキンに着せて吊り下げたような見せ方になりました。改善の原因が丈なのか見せ方なのかは、厳密には分離できていません。実務上は、参照画像を正せば足首丈の着物が出ると確認できれば十分です。

### 素材の作り方

権利をクリーンにするため、素材もすべて生成モデルで作りました。

- 服の参照画像: flux/dev で、タータンチェックのブレザーと紺の着物を生成
- 人物: flux/dev で全身の立ち姿の静止画を作り、その静止画を wan-i2v で 5 秒の動画にした

<div style="display:flex; gap:1rem; align-items:flex-start; flex-wrap:wrap; margin:1.5rem 0;">
<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-31-outfit-swap-oss-vs-closed/output/01-ref-tartan-blazer.webp" alt="タータンブレザーの参照画像" width="220" />
<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-31-outfit-swap-oss-vs-closed/output/02-ref-kimono.webp" alt="着物の参照画像" width="220" />
<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-31-outfit-swap-oss-vs-closed/output/03-seed-portrait.webp" alt="種になる人物静止画" width="124" />
<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-31-outfit-swap-oss-vs-closed/output/10-source-video.webp" alt="モーション源となる元動画" width="180" />
</div>

3 枚目が Qwen-Image-Edit に渡す人物、4 枚目（アニメーション）が Wan2.2-Animate に渡す元の動画です。

服の参照画像は、前を閉じた平置き・白背景・服単体で作り、マネキンを写しません。写っていると、胴体や首がインナーや白い線として出力に漏れます。

### 画像がぼけるとき

flux/dev では、プロンプトとパラメータが同じでも、特定のシード（乱数の種）だけ画像全体に強いソフトフォーカスがかかることが複数回ありました。

<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/07-31-outfit-swap-oss-vs-closed/output/91-artifact-flux-softfocus.webp" alt="シード起因のソフトフォーカス例" width="200" />

sharp focus 系の語を足しても直らず、シードを変えると即座に解消します。プロンプトを疑う前に、シードを変えるほうが早いです。

## 費用

5 秒の動画 1 本の着せ替えは、オープンウェイトの構成で $0.4、Kling で $0.7 程度です。費用の差よりも、品質と、入力に何を渡せるかの違いで選ぶ領域です。

fal.ai 経由の単価の目安は次のとおりです。

| モデル | 単価 |
|---|---|
| flux/dev | $0.025/MP |
| Qwen-Image-Edit | $0.03/MP |
| Kolors | $0.07/枚 |
| Wan2.2-Animate | $0.08/秒 |
| Kling O3 edit standard | $0.14/秒 |

検証全体では $7 前後でした。

- 最初の比較（静止画 5 ケース、動画 5 本、素材の生成と引き直し）: 約 $3.5
- 着物の作り直しと背景のある動画（素材の再生成、静止画、動画 4 本）: 約 $2
- モードの比較（着物の replace mode と、ボールガウンの素材・静止画・動画 3 本）: 約 $1.3

同じ検証を試すなら、再現スクリプトは [blog-examples の run_pipeline.py](https://github.com/mohhh-ok/blog-examples/tree/main/2026/07-31-outfit-swap-oss-vs-closed) にあります。
