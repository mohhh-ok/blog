---
title: 【React】依存配列に配列やオブジェクトを入れてはダメな理由【Maximum update depth exceeded】
pubDate: 2026-01-10
categories: ["React"]
---

こんにちは、フリーランスエンジニアのmohです。

依存配列は、useEffect内の関数を呼び直すかどうかを、値の比較で決める配列です。ここに配列やオブジェクトを直接書き、useEffect内で状態を更新すると、関数が無限ループしてエラーになります。レンダリングのたびに新しい配列やオブジェクトが生成され、比較で常に「変更があった」と判断されるためです。依存配列には、数値や文字列などの**プリミティブ型**を入れるのが基本です。

## エラーになる書き方

### 配列を入れた場合

依存配列に配列を入れてみます。

```tsx
import { useEffect, useState } from "react";

export default function App() {
  const [dummy, setDummy] = useState(0);

  useEffect(() => {
    setDummy(d => d + 1);
  }, [[1]]); // 依存配列に固定配列を入れている

  return dummy;
}
```

すると以下のエラーになります。

```
Maximum update depth exceeded. This can happen when a component calls setState inside useEffect, but useEffect either doesn't have a dependency array, or one of the dependencies changes on every render.
```

`[1]===[1]`が常にfalseとなり、useEffect内の関数が無限ループしてしまうためです。

### オブジェクトを入れた場合

オブジェクトを入れても同じ結果となります。

```tsx
import { useEffect, useState } from "react";

export default function App() {
  const [dummy, setDummy] = useState(0);

  useEffect(() => {
    setDummy(d => d + 1);
  }, [{ a: 1 }]); // 依存配列にオブジェクトを入れている

  return dummy;
}
```

こちらも`{a:1}==={a:1}`が常にfalseとなるためです。

### 正常に動く場合

以下は正常なコードです。

```tsx
import { useEffect, useState } from "react";

export default function App() {
  const [dummy, setDummy] = useState(0);

  useEffect(() => {
    setDummy(d => d + 1); // useEffect内で状態更新
  }, [1]); // 依存配列に固定値1を入れている

  return dummy;
}
```

`1`は固定値で変化しません。比較は`1===1`で常にtrueとなり、useEffect内の関数は1度だけ呼ばれます。

## 型による比較の違い

JavaScriptのデータ型には**プリミティブ型**と**参照型**の2つがあり、比較されるものが違います。

### プリミティブ型

プリミティブ型（number, string, boolean等）は、値そのものが比較されます。値が同じなら、依存配列でも「変更なし」と判断されます。

```tsx
1 === 1 // true
"hello" === "hello" // true
true === true // true
```

### 参照型

参照型（配列、オブジェクト）は、メモリ上の参照（アドレス）が比較されます。中身が同じでも、新しく生成されたものは「変更があった」と判断されます。

```tsx
[1] === [1] // false（異なるメモリアドレス）
{ a: 1 } === { a: 1 } // false（異なるメモリアドレス）

// 同じ参照を指す場合のみtrue
const arr = [1];
arr === arr // true
```

## 解決策

推奨されるのは、`useMemo`の使用、要素の展開、スプレッド構文による展開です。参照を保持するか、プリミティブ型にして渡します。

### 1. useMemoを使用する

`useMemo`は、値をメモ化する（前回の値を使い回す）Reactの機能です。配列やオブジェクトをメモ化することで、参照を保持できます。

```tsx
import { useEffect, useState, useMemo } from "react";

export default function App() {
  const [dummy, setDummy] = useState(0);
  
  const deps = useMemo(() => [1], []); // メモ化された配列

  useEffect(() => {
    setDummy(d => d + 1);
  }, [deps]); // 参照が保持されるため、1度だけ実行される

  return dummy;
}
```

### 2. 配列の要素を個別に指定する

配列の各要素をプリミティブ型として依存配列に入れます。

```tsx
import { useEffect, useState } from "react";

export default function App() {
  const [dummy, setDummy] = useState(0);
  const arr = [1, 2, 3];

  useEffect(() => {
    setDummy(d => d + 1);
  }, [arr[0], arr[1], arr[2]]); // 配列の要素を展開

  return dummy;
}
```

### 3. スプレッド構文で展開する

配列をスプレッド構文（`...`）で展開して依存配列に渡すことで、各要素がプリミティブ型として扱われます。

```tsx
import { useEffect, useState } from "react";

export default function App() {
  const [dummy, setDummy] = useState(0);
  const arr = [1, 2, 3];

  useEffect(() => {
    setDummy(d => d + 1);
  }, [...arr]); // スプレッド構文で展開

  return dummy;
}
```

### 4. JSON.stringifyを使用する（非推奨）

オブジェクトを文字列化して比較する方法もありますが、パフォーマンス上の理由から推奨されません。

```tsx
import { useEffect, useState } from "react";

export default function App() {
  const [dummy, setDummy] = useState(0);
  const obj = { a: 1, b: 2 };

  useEffect(() => {
    setDummy(d => d + 1);
  }, [JSON.stringify(obj)]); // 文字列化して比較

  return dummy;
}
```

依存配列を正しく理解することで、パフォーマンスの良いアプリケーションを構築できます。
