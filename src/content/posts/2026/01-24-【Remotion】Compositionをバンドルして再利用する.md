---
title: 【Remotion】Compositionをバンドルして再利用する
pubDate: 2026-01-24
categories: ["React"]
---

こんにちは、フリーランスエンジニアのmohです。

Remotionは、Reactベースで動画を作成できるパッケージです。動画の元になるコンポーネント（Composition）は、一度バンドルしてファイルにしておけば、別のパラメータを渡して何度でも動画に出力できます。この記事では、バンドルからrenderMedia関数での出力までの手順をまとめます。

## バンドルが要る場面

実際に動画として出力するrenderMedia関数では、あらかじめコンポーネントをバンドルする必要があります。

動画として出力せず、Playerなどで確認するだけなら、バンドルは要りません。

## バンドルと出力の手順

### コンポーネントの準備

以下のようなMainがあったとします。

```tsx
// src/Main.tsx
export function Main(props) {
  return (
    <AbsoluteFill>
      MOVIE
    </AbsoluteFill>
  );
}
```

これをCompositionとして登録する、バンドルの入口になるファイルを用意します。ここで設定する各種項目は後で上書きできるため、適当で大丈夫です。idを変えて複数のCompositionを渡すことも可能ですが、いったん1つで実装します。

```tsx
// src/entry.tsx
import { Composition, registerRoot } from "remotion";
import { Main } from "./Main";

registerRoot(() => (
  <>
    <Composition
      id="main"
      component={Main}
      durationInFrames={100}
      fps={30}
      width={1920}
      height={1080}
      defaultProps={{}}
    />
    {/* この後に他のCompositionも設定できる */}
  </>
));
```

### ビルドスクリプト

次に、バンドルを実行するスクリプトを書きます。

```ts
// build.ts
import { bundle } from "@remotion/bundler";
import path from "path";

console.log("Building remotion compositions");
await bundle({
  entryPoint: path.join(process.cwd(), "./src/entry.tsx"),
  outDir: path.join(process.cwd(), "./.remotion-bundle"),
  webpackOverride: (config) => config,
});
console.log("Bundle success");
```

実行すると、`.remotion-bundle`に複数のファイルが生成されます。

### renderMediaでの出力

生成されたファイルをrenderMediaで使用します。コード中のinputPropsは、コンポーネントに渡す値です。

```ts
// render.ts
import { renderMedia, selectComposition } from "@remotion/renderer";

// 成果物のパス
const bundleLocation = path.join(process.cwd(), "./.remotion-bundle");

// Mainに渡すinputPropsをここで設定できる
const inputProps = {}

// inputPropsを渡す
const composition = await selectComposition({
  serveUrl: bundleLocation,
  id: "main", // compositionのid
  inputProps,
});

// ここでinputProps以外を上書きできる
composition.width = 300;
composition.height = 200

// 再びinputPropsを渡す
await renderMedia({
  composition,
  serveUrl: bundleLocation,
  codec: "h264",
  outputLocation: `.out/movie.mp4`,
  inputProps,
});
```

上のコードでinputPropsを何度も渡しているのは、公式の説明どおりの書き方です。読みやすさのため、あえて変数を少なくしています（本来はちゃんと変数を使います）。

これで、Compositionを別のパラメータで再利用して動画に変換できます。

## watchモードの自作

変更のたびに自動でバンドルし直すwatchモードが欲しい場合は、chokidar（ファイルの変更を検知するパッケージ）などで自作する必要があります。調べたところ、2026年1月24日現在、Remotionのbundleにwatchモードはありません。remotion studioも試しましたが、バンドルしたファイルは生成されないようです。

自作といっても、AIに頼めばほぼ一発で生成できます。

```ts
import { bundle } from "@remotion/bundler";
import chokidar from "chokidar";
import path from "path";

let isBuilding = false;
let needsRebuild = false;

async function buildBundle() {
  if (isBuilding) {
    needsRebuild = true;
    return;
  }

  isBuilding = true;
  needsRebuild = false;

  try {
    console.log("Building remotion compositions");
    await bundle({
      entryPoint: path.join(process.cwd(), "./src/entry.tsx"),
      outDir: path.join(process.cwd(), "./.remotion-bundle"),
      webpackOverride: (config) => config,
    });
    console.log("Bundle success");
  } catch (error) {
    console.error("Bundle failed", error);
  } finally {
    isBuilding = false;
    if (needsRebuild) {
      buildBundle();
    }
  }
}

async function main() {
  const isWatch = process.argv.includes("--watch");

  await buildBundle();

  if (isWatch) {
    console.log("Watching for changes...");
    const watcher = chokidar.watch(
      path.join(process.cwd(), "./src"),
      {
        persistent: true,
        ignoreInitial: true,
      },
    );

    watcher.on("change", (filePath: string) => {
      console.log(`File changed: ${filePath}`);
      buildBundle();
    });

    watcher.on("add", (filePath) => {
      console.log(`File added: ${filePath}`);
      buildBundle();
    });

    watcher.on("unlink", (filePath) => {
      console.log(`File removed: ${filePath}`);
      buildBundle();
    });

    process.on("SIGINT", () => {
      console.log("\nStopping watcher...");
      watcher.close();
      process.exit(0);
    });
  }
}

main();
```
