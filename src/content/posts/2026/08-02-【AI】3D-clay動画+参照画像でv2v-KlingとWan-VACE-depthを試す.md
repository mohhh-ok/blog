---
title: "【AI】3D clay動画+参照画像でv2v — fal.aiのKlingとWan VACE depthを試す"
pubDate: 2026-08-02
categories: ["AI"]
---

こんにちは、フリーランスエンジニアのmohです。この記事はほぼAIで、私は概要しか理解しておりません。

Three.js で作った質感なしの 3D 動画 (clay render) と参照画像を fal.ai に渡し、写実的な短い動画が作れるか試しました。Kling O3 Edit は、参照画像の構図や人物まで動画に持ち込みました。Wan VACE の depth では冒頭の余計な飛行機は抑えられましたが、後半に出てくる 1 機は消せませんでした。

## 結論

- **Kling O3 Edit**: 質感は写実になります。ただ、参照画像に写っている物が登場物として足されるようなので、数や出る時点を 3D 動画どおりにしたいときは注意が要ります。
- **Wan VACE の depth**: 奥行きの動画で構造を縛れて、単価も Kling より安いです。ただし「そこに物がない」ことは強制できません。
- **手を打てば減らせること**: 冒頭の余計な飛行機と、背景が大きく変わってしまう症状です。冒頭の飛行機は、5 秒への短縮・飛行機の前倒し・`guidance_scale` の引き下げをまとめて行った版で消えました。地面は、3D 側に起伏や木立を足すと、それらしい草原になりました。
- **今回は解決しなかったこと**: 飛行機が去ったあと、反対方向から来る別の 1 機です。

コードと全アセットは [blog-examples](https://github.com/mohhh-ok/blog-examples/tree/main/2026/08-02-3d-proxy-to-vace-video) に置いています。

## 試した動画と素材

AI 動画はガチャ要素が大きいので、できるだけ確定要素を積んでから生成にかけたい。動きは軽く作れる質感なしの 3D 動画で、見た目は参照画像で渡せば、思い通りの動画が作れるんじゃないか、というのが今回の発想です。

作るのは「兵士が草原を歩いている上を、飛行機が離陸直後に低空で通過する」という 5〜8 秒の夕景 (golden hour) のショットです。Blender は使わず Three.js だけで済ませる、というのが縛りです。

### 3D 動画

兵士の歩行と飛行機の通過に、カメラが寄ってから (dolly-in) 見上げる (tilt-up) 動きを付けました。質感なしの見た目です。載せたのは、最後の実験で雲や起伏を足した版です。

![Three.js clay 3D 動画 (5s, RGB pass)](https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/08-02-3d-proxy-to-vace-video/output/01-3d-clay-rgb.webp)

### 参照画像

FLUX Pro Ultra の `raw=true` で、写実寄りに 4 枚生成しました。1 枚目はシーン全体を 1 枚に凝縮したもの、残りの 3 枚は兵士だけ・飛行機だけ・草原だけです。

<div style="display:flex; gap:1rem; align-items:flex-start; flex-wrap:wrap; margin:1.5rem 0;">
<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/08-02-3d-proxy-to-vace-video/output/03-ref-cinematic-full.webp" alt="シーン全体の参照" width="240" />
<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/08-02-3d-proxy-to-vace-video/output/04-ref-soldier.webp" alt="兵士単体の参照" width="240" />
<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/08-02-3d-proxy-to-vace-video/output/05-ref-airplane.webp" alt="飛行機単体の参照" width="240" />
<img src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/08-02-3d-proxy-to-vace-video/output/06-ref-field.webp" alt="草原のみの参照" width="240" />
</div>

## Kling O3 Edit の結果

### 全体の参照画像 1 枚

質感は写実になりましたが、飛行機の出る時点は 3D 動画どおりになりませんでした。

`fal-ai/kling-video/o3/pro/video-to-video/edit` の `video_url` に質感なしの 3D 動画を、`image_urls` に 1 枚目の全体画像を渡しました。プロンプトは「Restyle @Video1 in the style of @Image1」です。料金は $0.14/s × 8s = $1.12 でした。

![Kling + 参照 1 枚 (v1)](https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/08-02-3d-proxy-to-vace-video/output/10-kling-v1-single-ref.webp)

兵士は 1 人、飛行機も 1 機です。ただし参照画像の構図をそのまま踏襲していて、3D 側で飛行機が写るはずのない初期フレームにも飛行機が出ています。参照画像の構図も結果に出るつもりで選ぶ必要があります。

### 役割別の参照画像 3 枚

兵士 2 人・飛行機 2 機に増えてしまいました。

参照画像を役割で分ければ制御しやすいと考え、兵士だけ・飛行機だけ・草原だけの 3 枚を渡しました。プロンプトでは `@Image1 for the soldier, @Image2 for the airplane, @Image3 for the field` と役割を指定しています。

![Kling + 参照 3 枚 (v2)](https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/08-02-3d-proxy-to-vace-video/output/11-kling-v2-three-refs-duplicates.webp)

`image_urls` はドキュメント上 "style/appearance" と説明されています。しかし実際の挙動は「参照に写っている主題を、追加の登場物として合成する」に近く、入力動画の主題と参照画像の主題で 2 つになるようです。入力動画に居る主題を参照画像でも渡すと、数が増えるおそれがあります。

## Wan VACE depth の結果

Kling では参照画像の中身が動画に漏れるので、構造を縛れるモデルに切り替えました。`fal-ai/wan-vace-14b/depth` は、奥行きを白黒で表した depth 動画を受け取り、そのシルエットに参照画像の内容を合成します。$0.08/s × 8s = $0.64 で、Kling より安価です。

同じシーンを depth で出力すると、次のような見た目になります。

![depth pass (VACE 用 control video)](https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/08-02-3d-proxy-to-vace-video/output/02-3d-depth.webp)

### 8 秒の動画

depth 動画の最初の 2.5s には飛行機が写っていないのに、出力の冒頭には写っています。

![VACE 8s 初回](https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/08-02-3d-proxy-to-vace-video/output/12-vace-8s-airplane-early.webp)

depth 動画では、遠くて何もない空は真っ黒になります。VACE はこれを、自由に描いていい領域として扱うようです。そこに `ref_image_urls` で渡した飛行機の写真と、プロンプトの airplane という単語が働いて、空いた空に飛行機を置いてしまう。

depth は「そこに物がある」ことは強制できても、「そこに物がない」ことは強制できません。何も出したくない場所を空けておくだけでは足りない、ということです。

### 5 秒に短縮、飛行機を前倒し

冒頭の余計な飛行機は消えましたが、今度は後半に別の 1 機が出ました。

見上げた瞬間に飛行機がすでに画面中央にあれば、別の 1 機を足す隙がないのではと考え、次のように変えました。

- 長さを 5s に短縮。Wan 2.1 VACE が学習した動画の長さ (81 frame @ 16fps ≒ 5s) でもあります
- 飛行機の登場を 1.5s に前倒し
- プロンプトに従わせる強さの `guidance_scale` を、デフォルトの 5 から 3.5 に下げる

![VACE 5s 前倒し (v3)](https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/08-02-3d-proxy-to-vace-video/output/13-vace-5s-retimed-opposite-plane.webp)

後半、飛行機が右へ抜けたあとで、反対方向から追加の 1 機が飛んできます。VACE は 150 フレーム全体をプロンプトに合うよう生成するだけで、「もう飛行機は去った」という状態を持ちません。プロンプトに airplane と書いてある以上、後半にも配置しにきているようです。主題が去ったあとの時間も、空白として扱う必要があります。

### 雲・起伏・木立の追加

冒頭の空に飛行機が湧きにくくなり、それらしい草原も出るようになりました。

黒い空白が自由に描かれるなら、3D 側で空白を作らないのが筋です。次のように変えました。

- **空**: 平たい雲の塊を計 12 群。頭上はまばらに、中景から遠景は層状に配置
- **地面**: 200x200 の PlaneGeometry の頂点を、なだらかなノイズでずらして起伏を付ける。兵士の足元 6m 半径だけは平らなまま
- **遠景**: 円錐を 3 段重ねた針葉樹のシルエットを 22 本並べ、地平線に大きめの丘を置く
- **depth の範囲**: 遠い側の限界を 45 から 80 に広げ、遠方の雲や丘にも階調を残す
- **参照画像**: 飛行機を外し、兵士と草原の 2 枚に減らす

この版の質感なしの見た目は、「3D 動画」の節に載せたものです。これを depth 動画にして VACE に渡した結果が、次の動画です。

![VACE 5s フィル後 (最終版)](https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/08-02-3d-proxy-to-vace-video/output/14-vace-5s-filled-scene.webp)

runcomfy の一次情報によると、depth で縛った VACE は、全体の配置を保つ一方で背景を大きく変えがちです。地面に起伏を付けたことで、この症状も緩和されました。

## 3D 動画を作るときの要点

動画生成に渡す 3D 動画を作るなら、今回わかった範囲では次の点に気をつけます。

1. 空白を作らない。雲のない空、平坦な壁、何もない背景は、生成側にとって「創作許可」を意味します
2. 主題が居ない秒数を減らす。時間的な空白も、同じ理由で余計な物を呼びます
3. 平面はノイズで起伏を付ける。depth で渡す場合、起伏があるほど「そこは地面」と解釈されやすくなります
4. 雲などの単純な形は、ポリゴン数を多めにして作る。低ポリの八角形の雲は、その形のまま「8 角形の黒い塊」として出力されます
5. 参照画像は「登場物」として合成される前提で作る。写っているものは全部出てくるつもりで、枚数と内容を決めるのが安全です

## 残った課題

- 反対方向から来る追加の飛行機は、空白を埋めても消せませんでした
- 木や雲のディテールは若干甘めです。参照画像に写っておらず、ありがちな想像で描かれるためで、近景の木・雲を参照に混ぜれば改善余地はあります
- カメラが見上げる間の視点変化に、参照画像のスタイルが完全には追従しません

fal の API を単発で呼ぶだけでは、これらに対処しきれません。追い込むなら、ローカルの ComfyUI で次を組み合わせる方向になりそうです。

- depth・姿勢 (pose)・輪郭 (edge) の同時指定 (multi-control)
- 描き直す範囲の指定 (inpainting mask)
- 区間をずらしながらの生成 (sliding window)

## 費用

全部で約 $4.48 でした。

| 項目 | 個数 | 単価 | 小計 |
|---|---|---|---|
| FLUX Pro Ultra (参照画像) | 4 | $0.06 | $0.24 |
| Kling O3 Edit Pro | 2 (8s) | $1.12/回 | $2.24 |
| Wan VACE 14B depth | 4 (5-8s) | $0.40-0.64/回 | ~$2.00 |
| **合計** | | | **~$4.48** |

Wan VACE の 4 回のうち、この記事に出力を載せたのは 3 回分です。

fal の機能を AI から呼び出せる fal MCP を使ったので、モデル選定から入力項目の確認、投入、完了待ち、ダウンロードまで Claude Code の会話の中で完結しました。

## 3D 動画の書き出し方

### シーンと録画

- **兵士**: Three.js 公式サンプルの `Soldier.glb` (Mixamo 由来、歩行モーション内蔵) を GLTFLoader で読み込み
- **飛行機**: 円柱と板ポリの翼で組み立て
- **カメラ**: 寄り、見上げ、飛行機の通過までの 5s の動きを、smoothstep で繋いで手付け
- **質感**: すべて中間グレーの MeshStandardMaterial で統一

録画は、Playwright の headless Chromium で 1 フレームずつ `page.locator('canvas').screenshot()` して PNG に落とし、ffmpeg で mp4 にしています。時間は `frame / FPS` で決めています。`Date.now()` は再現性が崩れるので使っていません。

### depth 動画

同じシーンを depth 出力に切り替えられるようにしました。カスタム ShaderMaterial で、カメラからの奥行きを近い側と遠い側の限界で 0〜1 に正規化し、反転して RGB に書き出しています。近くを白、遠くを黒にしているのは、ControlNet や VACE の慣例に合わせたためです。

兵士のように骨格で動くモデル (SkinnedMesh) の depth を正しく出すには、`#include <skinning_vertex>` を挟む必要がありました。

```js
function makeDepthMaterial({ skinning = false } = {}) {
  return new THREE.ShaderMaterial({
    defines: skinning ? { USE_SKINNING: '' } : {},
    vertexShader: `
      #include <common>
      #include <skinning_pars_vertex>
      varying float vViewZ;
      void main() {
        #include <skinbase_vertex>
        vec4 mvPosition;
        #ifdef USE_SKINNING
          #include <begin_vertex>
          #include <skinning_vertex>
          mvPosition = modelViewMatrix * vec4(transformed, 1.0);
        #else
          mvPosition = modelViewMatrix * vec4(position, 1.0);
        #endif
        vViewZ = -mvPosition.z;
        gl_Position = projectionMatrix * mvPosition;
      }
    `,
    fragmentShader: `
      varying float vViewZ;
      uniform float uNear;
      uniform float uFar;
      void main() {
        float t = clamp((vViewZ - uNear) / (uFar - uNear), 0.0, 1.0);
        float v = 1.0 - t;
        gl_FragColor = vec4(v, v, v, 1.0);
      }
    `,
    uniforms: { uNear: { value: 1.0 }, uFar: { value: 80.0 } },
    fog: false,
  });
}
```

## 参考

- [runpod: The Dos and Don'ts of VACE](https://www.runpod.io/blog/the-dos-and-donts-of-vace)
- [runcomfy: VACE Wan2.1 Video-to-Video Workflow](https://www.runcomfy.com/comfyui-workflows/vace-wan2-1-video-to-video-workflow)
- [Wan2GP / deepbeepmeep](https://github.com/deepbeepmeep/Wan2GP/blob/main/docs/VACE.md)
- [fal.ai wan-vace-14b/depth](https://fal.ai/models/fal-ai/wan-vace-14b/depth)
