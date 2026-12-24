---
title: 【React】React IconsをCSSのcursorとして使う
pubDate: 2026-02-07
categories: ["React"]
---

こんにちは、フリーランスエンジニアのmohです。

React Iconsのアイコンは、スタイルを当てた上でマウスカーソルに使用できます。アイコンをHTML文字列にしてからdataURLに変換し、マウスカーソルに使います。変換には`react-dom/server`の`renderToStaticMarkup`を使います。

## コード

以下のコードでは、`useEffect`内でReact IconsのアイコンをdataURLに変換しています。

```tsx
import { useEffect, useState } from "react";
import { renderToStaticMarkup } from "react-dom/server";
import { IoMdResize } from "react-icons/io";

export default function App() {
  const [dataUrl, setDataUrl] = useState<string | undefined>();

  useEffect(() => {
    // React IconsのコンポーネントをSVG文字列に変換
    const svgString = renderToStaticMarkup(
      <IoMdResize style={{ color: "red" }} />,
    );
    const base64Svg = btoa(svgString);
    setDataUrl(`data:image/svg+xml;base64,${base64Svg}`);
  }, []);
  
  return (
    // cursor: url()の形式でカーソルを指定
    // 12 12はホットスポット(クリック位置)の座標、autoはフォールバック
    <div style={{ cursor: `url(${dataUrl}) 12 12, auto` }}>
      マウスを重ねるとカーソルが表示される
    </div>
  );
}
```

## renderToStaticMarkupの役割

`renderToStaticMarkup`は、要素をHTML文字列に変換します。`react-dom/server`からインポートしますが、クライアントでも普通に使える便利ユーティリティです。そのため、上のコードのように`useEffect`内で呼び出せます。

## React Iconsの特徴

React Iconsは、Font Awesome、Material Design Icons、Ioniconsなど、人気のあるアイコンライブラリを統一的なインターフェースで使用できるライブラリです。SVGベースで提供されるため、サイズやカラーを自由に変更できます。

https://react-icons.github.io/react-icons/
