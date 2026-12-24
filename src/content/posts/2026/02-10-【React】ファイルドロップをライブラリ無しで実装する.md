---
title: 【React】ファイルドロップをライブラリ無しで実装する
pubDate: 2026-02-10
categories: ["React"]
---

こんにちは、フリーランスエンジニアのmohです。

Reactのファイルドロップをライブラリ無しで素直に実装すると、ドロップゾーンの中にいるのに「外に出た」と判定されることがあります。原因は、子要素を行き来するたびに`onDragLeave`と`onDragEnter`が起きることです。入った回数と出た回数を数えれば防げます。

## 実装方法

色々な対策方法があるかと思いますが、数える方式が一番シンプルかと思います。

- `onDragEnter`(ドラッグしたまま要素に入ると起きるイベント)でインクリメントする
- `onDragLeave`(要素から出ると起きるイベント)でデクリメントする
- 0になれば、全ての要素から出たと判定する

以下のようにします。

```tsx
import { useRef } from "react";

export default function App() {
  // カウント用Ref
  const dragCountRef = useRef(0);

  return (
    <div
      onDragEnter={(e) => {
        e.preventDefault();
        // enterでcountインクリメント
        dragCountRef.current++;
        console.log("onDragEnter");
      }}
      onDragLeave={(e) => {
        e.preventDefault();
        // leaveでcountデクリメント
        dragCountRef.current--;
        console.log("onDragLeave");

        if (dragCountRef.current === 0) {
          // count0で本当に外に出ている
          console.log("外に出ました！");
        }
      }}
      style={{ width: 500, height: 500, background: "gray" }}
    >
      <div style={{ width: 100, height: 100, background: "red" }}>A</div>
      <div style={{ width: 100, height: 100, background: "blue" }}>B</div>
    </div>
  );
}
```

シンプルで良いですね。

ファイルドロップにはライブラリを使うのが通常かと思いますが、ライブラリをできるだけ削りたい事情があって、通常のAPIだけで賄いたいこともあります。

## 単純な実装の問題

ファイルドロップの実装では、以下のような流れが思い浮かびます。

- ドロップゾーンに入ったら、stateを`"over"`にする
- ドロップゾーンから出たら、stateを`"idle"`にする
- ドロップのイベントでファイルを処理する

あれ?簡単じゃね?と思いますが、単純に実装すると、マウスが子要素に入ったところでstateが`"idle"`になります。ドロップゾーンの中にいるのに、外に出た扱いになってしまうわけです。これは困りました。

## イベントの動作確認

以下のようなコードで確認してみます。

```tsx
export default function App() {
  return (
    <div
      onDragEnter={(e) => {
        e.preventDefault();
        console.log("onDragEnter");
      }}
      onDragLeave={(e) => {
        e.preventDefault();
        console.log("onDragLeave");
      }}
      style={{ width: 500, height: 500, background: "gray" }}
    >
      <div style={{ width: 100, height: 100, background: "red" }}>A</div>
      <div style={{ width: 100, height: 100, background: "blue" }}>B</div>
    </div>
  );
}
```

すると以下のようになります。

- 入ったときに`onDragEnter`が起きる
- 子要素を行き来すると、`onDragLeave`と`onDragEnter`が起きる

つまり、ドロップゾーンでも子要素でも、出入りのたびにイベントが起きています。なるほど確かに、これだと`onDragLeave`が起きただけでは、ドロップゾーンの外に出たとは判定できません。
