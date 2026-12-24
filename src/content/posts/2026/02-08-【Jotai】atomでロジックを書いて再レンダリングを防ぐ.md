---
title: 【Jotai】atomでロジックを書いて再レンダリングを防ぐ
pubDate: 2026-02-08
categories: ["React"]
---

こんにちは、フリーランスエンジニアのmohです。

Jotaiでcountをログするだけのロジックを、通常のフックとatomのそれぞれで書きました。通常のフックでは、フックを使うコンポーネントで不要な再レンダリングが発生しました。Jotaiのatomで書くと、これを防ぐことができます。

## 元になるカウンター

[Jotai](https://jotai.org/)は、日本の方が作られたReactの状態管理ライブラリです。

通常は以下のようにして使うかと思います。シンプルなカウントアップです。

```tsx
import { atom, useAtomValue, useSetAtom } from "jotai";

const countAtom = atom<number>(0);

export default function App() {
  // 一度だけ呼ばれる
  console.log("render App");
  return (
    <div>
      <Count />
      <CountUpButton />
    </div>
  );
}

function Count() {
  // Count Upごとに呼ばれる
  console.log("render Count");
  const count = useAtomValue(countAtom);
  return count;
}

function CountUpButton() {
  // 一度だけ呼ばれる
  console.log("render CountUpButton");
  const setCount = useSetAtom(countAtom);
  return <button onClick={() => setCount(c => c + 1)}>Count Up</button>;
}
```

このcountをログするロジックを足します。

## フックで書いた場合

通常のフックを使うと、Jotaiの良さが生きてきません。以下の例では、フックを使うコンポーネントで不要な再レンダリングが発生しています。

```tsx
import { atom, useAtomValue, useSetAtom } from "jotai";

const countAtom = atom<number>(0);

// countをログするフック
function useLogCount() {
  // ここでcountを参照している
  const count = useAtomValue(countAtom);
  const logCount = () => console.log(count);
  return { logCount };
}

export default function App() {
  const setCount = useSetAtom(countAtom);
  return (
    <div>
      <button onClick={() => setCount(c => c + 1)}>Count Up</button>
      <LogCountButton />
    </div>
  );
}

function LogCountButton() {
  const { logCount } = useLogCount();

  // count更新時に、本来不要な再レンダリングが起きる
  console.log("render LogCountButton");

  return (
    <button onClick={() => logCount()}>
      Log Count
    </button>
  );
}
```

## atomで書いた場合

以下のようにJotaiのatomでロジックを書くと、不要な再レンダリングを防ぐことができます。

```tsx
import { atom, useAtomValue, useSetAtom } from "jotai";

const countAtom = atom<number>(0);

// atomでログ関数を作成する
const logCountAtom = atom(null, (get, set) => {
  const count = get(countAtom);
  console.log(count);
});

export default function App() {
  const setCount = useSetAtom(countAtom);
  return (
    <div>
      <button onClick={() => setCount(c => c + 1)}>Count Up</button>
      <LogCountButton />
    </div>
  );
}

function LogCountButton() {
  const logCount = useSetAtom(logCountAtom);

  // count変更による再レンダリングが起きない
  console.log("render LogCountButton");

  return (
    <button onClick={() => logCount()}>
      Log Count
    </button>
  );
}
```

## まとめ

Jotaiはグローバルステートを持てるだけでなく、パフォーマンス最適化にも優れていることが分かりました。すごいですね。

Jotaiはとてもシンプルなのに、私はいまだに全てを使いこなせていません。今回ご紹介した、ロジックをatomで書く方法は、Jotaiの便利な機能のひとつです。
