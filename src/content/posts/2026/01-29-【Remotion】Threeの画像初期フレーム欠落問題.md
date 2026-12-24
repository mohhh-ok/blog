---
title: 【Remotion】Threeの画像初期フレーム欠落問題
pubDate: 2026-01-29
categories: ["React"]
---

こんにちは、フリーランスエンジニアのmohです。Remotionでの画像フィルタに関して書かせていただきます。

Remotionで画像に複雑なフィルタをかけるためThree.jsを使ったところ、動画の最初の0.5秒ほど画像が欠落しました。この欠落は、SuspenseとuseLoaderで画像の読み込みを待つと解決しました。ただし、ブラウザで再生するPlayerでは、シーンの切り替え時にちらつく問題が別に起きました。

## 結論

- **レンダリングした動画の初期フレームが欠落する場合**: `useLoader`で画像を読み込み、`Suspense`で待機します。私の環境ではこれで欠落がなくなりました。
- **Playerでシーン切り替え時にちらつく場合**: `Sequence`の薄いラッパーを使い、次のシーンを表示より前にプリロードする方法があります。最初の1シーンはプリロードできないため、上の対策も必要になりそうです。

## 初期フレーム欠落の対策

SuspenseとuseLoaderを使用する事で解決しました。以下のようにします。見通しのためプロパティなどは省略しています。

```tsx
import { useLoader } from "@react-three/fiber";
import { ThreeCanvas } from "@remotion/three";
import { Suspense } from "react";
import { AbsoluteFill } from "remotion";
import * as THREE from "three";

export function ImageBackground() {
  // ...
  return (
    <AbsoluteFill>
      <Suspense fallback={null}>
        <ThreeCanvas>
          <ImageMesh />
        </ThreeCanvas>
      </Suspense>
    </AbsoluteFill>
  );
}

function ImageMesh() {
  const texture = useLoader(THREE.TextureLoader, src);

  return (
    <mesh>
      <planeGeometry />
      <meshBasicMaterial map={texture} />
    </mesh>
  );
}
```

`useLoader`は、画像が読み込まれるまでSuspend（描画を中断）します。それを`Suspense`で待機する形ですね。

### うまくいかなかった方法

最初は、`delayRender`でレンダリングを止め、`TextureLoader`で画像を読み込んだ後に`continueRender`で再開していました。理論的にはこれで正確に表示されるはずですが、実際には0.5秒ほど欠落します。Three.jsのキャンバスの描画タイミングが、どうしても合いませんでした。同じ書き方で欠落しているなら、上のコードの形を試してみてください。

## Playerでのちらつき

上記の方法でレンダリングの問題は解決しましたが、ブラウザで再生するRemotion Playerでは別の問題が発生しました。例えば以下のようなコードです。

```tsx
import { ThreeCanvas } from "@remotion/three";
import { AbsoluteFill, Sequence } from "remotion";

export function ThreeProblem() {
  return (
    <AbsoluteFill>
      <Sequence from={0} style={{ background: "green" }}>
        <AbsoluteFill></AbsoluteFill>
      </Sequence>
      <Sequence from={20}>
        <AbsoluteFill>
          {/* blue背景と時間差でredが表示されてしまう */}
          <ThreeCanvas
            orthographic={true}
            width={800}
            height={800}
            style={{ backgroundColor: "blue" }}
          >
            <mesh>
              <planeGeometry args={[200, 200]} />
              <meshBasicMaterial color="red" />
            </mesh>
          </ThreeCanvas>
        </AbsoluteFill>
      </Sequence>
    </AbsoluteFill>
  );
}
```

決して重い処理でもないシンプルな実装ですが、シーン切り替え時にちらつきます。`Sequence`（シーンの表示区間を決めるコンポーネント）が切り替わるときに中のCanvasがマウント（画面への組み込み）し直され、その再生成に時間がかかるためのようです。

### マウントの確認

下記のコードで、`Sequence`がマウントされるタイミングをテストしてみます。

```tsx
import { useEffect } from "react";
import { AbsoluteFill, Sequence } from "remotion";

export function MountTest() {
  return (
    <AbsoluteFill>
      <Sequence from={10} style={{ background: "blue" }}>
        <Test name="Blue" />
      </Sequence>
      <Sequence from={50} style={{ background: "green" }}>
        <Test name="Green" />
      </Sequence>
    </AbsoluteFill>
  );
}

function Test(props: { name: string }) {
  useEffect(() => {
    console.log(`Test ${props.name} mounted`);
    return () => {
      console.log(`Test ${props.name} unmounted`);
    };
  }, []);
  return <div style={{ fontSize: 50 }}>{props.name}</div>;
}
```

Remotion Studioでの結果は、以下のようになりました。

- 進む時はマウントが蓄積される
- 戻る時はアンマウントされる

シーン切り替え時のちらつきも、進むとき（戻ってから進むのも含む）にだけ発生していたため、納得の結果です。このことから、`Sequence`のアンマウントを防ぐ方法が有効かもしれません。もともと進むだけでもマウントされたシーンは残っていくため、アンマウントを防いでも、メモリはあまり気にしなくていい可能性があります。

## ちらつきの対策

### 薄いラッパー

下記のラッパーは、シーンを表示より前にマウントしておく対策です。

```tsx
export function PreloadedSequence(
  props: Omit<SequenceProps, "from"> & {
    from: number;
    preloadFrames: number;
  },
) {
  const { from, preloadFrames, durationInFrames, children, ...rest } = props;
  const frame = useCurrentFrame();
  const isVisible = frame >= from;

  const actualFrom = Math.max(from - preloadFrames, 0);
  const actualPreloadFrames = from - actualFrom;

  return (
    <Sequence
      from={actualFrom}
      durationInFrames={durationInFrames ? durationInFrames + actualPreloadFrames : undefined}
      {...rest}
    >
      <div
        style={{
          opacity: isVisible ? 1 : 0,
          pointerEvents: isVisible ? "auto" : "none",
        }}
      >
        {children}
      </div>
    </Sequence>
  );
}
```

これを通常の`Sequence`の代わりに使用すると、実際の表示より前にプリロードできます。ただ、最初の1シーンはプリロードできないため、前述のSuspense + useLoaderが必要になってきそうです。

### 内部実装を使う方法

以下では、Remotionの内部実装を使用した解決策が提示されています。

https://github.com/remotion-dev/remotion/issues/4201

ただし、Remotionのバージョンアップに伴って使えなくなる可能性があり、メンテナンスに難があります。

## 画像フィルタの選択肢

Remotionは、Reactコンポーネントをフレームごとにレンダリングし、連結して動画にするライブラリです。画像にフィルタをかける方法は3つ検討し、Three.jsを選びました。

### Context2Dのフィルター

Canvas 2D APIの`filter`プロパティで、`blur()`や`brightness()`などを適用できます。しかし2026年1月29日現在、**Safari未対応**です。サーバーサイドでのレンダリングのみなら問題ありませんが、Remotion Playerを使用してブラウザ上でプレビューする場合は、この互換性がネックになります。

### Pixi.js

RemotionにはPixi.js用の公式ライブラリがなく、組み合わせる実装はかなり難航します。私はどうしても、フィルタをかけた画像のレンダリングまで至れませんでした。

### Three.js

Remotionが公式にサポートしており、`@remotion/three`パッケージが提供されています。これに含まれる`ThreeCanvas`コンポーネントで、Remotionのフレームと同期した3D描画ができます。WebGLで複雑なフィルタ処理を実現でき、React Three Fiber（ReactでThree.jsを扱うライブラリ）のエコシステムも活用できるため、非常に強力な選択肢です。
