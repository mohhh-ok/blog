---
title: 【TypeScript】contentEditableの改行の振る舞い
pubDate: 2026-03-07
categories: ["TypeScript"]
---

こんにちは、フリーランスエンジニアのmohです。

`contentEditable` の要素で Enter キーを押して空行を作ると、`innerText` で取得したテキストに余計な改行が入ります。`innerText` を調整する関数を作り、余計な改行を取り除きました。Chrome でテストし、正常に修正できることを確認しています。

## 余計な改行を除去する関数

`innerText` で取得したテキストを、次の関数に通します。

```ts
/**
 * contentEditable の innerText は、Enterで改行すると <div> 境界が \n\n になる問題がある。
 * この関数は連続する \n\n を \n に正規化し、末尾の余分な \n を除去する。
 */
export function fixInnerText(innerText: string): string {
  return innerText.replace(/\n\n/g, "\n").replace(/\n$/, "");
}
```

調整する対象は `innerHTML` と `innerText` のどちらかになります。`innerHTML` は画面の表示に使う可能性があるため、今回は `innerText` を使うことにしました。

## 結果

Chrome でのテスト結果です。右端の列が、上の関数 `fixInnerText` を通した結果です。

| # | innerText | innerHTML | textContent | 修正後（fixInnerText） |
| --- | --- | --- | --- | --- |
| 1 | "\n" | &lt;br&gt; | "" | "" |
| 2 | "一行目" | 一行目 | "一行目" | "一行目" |
| 3 | "一行目\n二行目" | 一行目&lt;div&gt;二行目&lt;/div&gt; | "一行目二行目" | "一行目\n二行目" |
| 4 | "一行目\n二行目\n三行目" | 一行目&lt;div&gt;二行目&lt;/div&gt;&lt;div&gt;三行目&lt;/div&gt; | "一行目二行目三行目" | "一行目\n二行目\n三行目" |
| 5 | "一行目\n\n\n三行目" | 一行目&lt;div&gt;&lt;br&gt;&lt;/div&gt;&lt;div&gt;三行目&lt;/div&gt; | "一行目三行目" | "一行目\n\n三行目" |
| 6 | "一行目\n\n\n\n\n四行目" | 一行目&lt;div&gt;&lt;br&gt;&lt;/div&gt;&lt;div&gt;&lt;br&gt;&lt;/div&gt;&lt;div&gt;四行目&lt;/div&gt; | "一行目四行目" | "一行目\n\n\n四行目" |

この表で `innerText` の改行が余計に増えているのは、中身が空の 1 と、空行を含む 5・6 です。空行のない 2〜4 は、関数を通しても変わりません。

## 改行が増える原因

`contentEditable` は、任意の HTML 要素をユーザーが編集できるようにする属性です。

```html
<div contentEditable>ここを編集できます</div>
```

この要素で Enter キーを押すと、ブラウザ（Chrome）は新しい `<div>` 要素を生成して改行を表現します。空行を作ると `<div><br></div>` が入り、`innerText` で取得したテキストでは、空行 1 つにつき改行が 1 つ余計に増えます。

## プロパティごとの特性

`textContent` は改行が失われるため、改行を残したい場合は `innerText` か `innerHTML` を使います。

| プロパティ | 特性 |
| --- | --- |
| `innerText` | 空行を含むと、改行が余計に増える問題がある（空行のない改行は `\n` 1 つ） |
| `innerHTML` | `<div>` や `<br>` を含む生の HTML |
| `textContent` | 改行が失われ、テキストが連結される |

## ブラウザによる違い

現代のブラウザはほぼ Chrome と同じ挙動に収束しているため、対応は 1 パターンで良さそうです。ただし、私がテストしたのは Chrome だけで、以下の表の Chrome 以外の行は AI によるまとめです。Chrome 系のブラウザが広く使われているため、おそらくほぼ問題ないと見て、いったんこれで進めます。

| ブラウザ | Enter時の生成要素 | innerText の改行 |
| --- | --- | --- |
| Chrome | `<div>新行</div>` | `\n`（1つ） |
| Edge | `<div>新行</div>` | `\n\n`（2つ） |
| Firefox（旧） | `<br>` | `\n`（1つ） |
| Firefox（新・約60以降） | `<div>` に移行済み | `\n\n`（2つ） |
| Safari | `<div>新行</div>` | `\n\n`（2つ） |

## コード

今回使用したコードです。AI に作成してもらいました。

```tsx
import { useRef, useState } from "react";

type Entry = {
  id: number;
  innerText: string;
  innerHTML: string;
  textContent: string;
  fixed: string;
};

const thStyle: React.CSSProperties = {
  border: "1px solid #ccc",
  padding: "4px 8px",
  textAlign: "left",
};

const tdStyle: React.CSSProperties = {
  border: "1px solid #ccc",
  padding: "4px 8px",
  verticalAlign: "top",
  wordBreak: "break-all",
};

function fixInnerText(innerText: string): string {
  return innerText.replace(/\n\n/g, "\n").replace(/\n$/, "");
}

const escapeHtml = (str: string): string => str.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");

const toMarkdown = (history: Entry[]): string => {
  const header = "| # | innerText | innerHTML | textContent | fixed |";
  const sep = "| --- | --- | --- | --- | --- |";
  const rows = history.map(
    (e) => `| ${e.id} | ${e.innerText} | ${escapeHtml(JSON.parse(e.innerHTML))} | ${e.textContent} | ${e.fixed} |`,
  );
  return [header, sep, ...rows].join("\n");
};

const App = () => {
  const [history, setHistory] = useState<Entry[]>([]);
  const [copied, setCopied] = useState(false);
  const divRef = useRef<HTMLDivElement>(null);
  const counter = useRef(0);

  const handleSave = () => {
    const el = divRef.current;
    if (!el) return;
    counter.current += 1;
    setHistory((prev) => [
      ...prev,
      {
        id: counter.current,
        innerText: JSON.stringify(el.innerText),
        innerHTML: JSON.stringify(el.innerHTML),
        textContent: JSON.stringify(el.textContent),
        fixed: JSON.stringify(fixInnerText(el.innerText)),
      },
    ]);
  };

  const handleCopy = () => {
    navigator.clipboard.writeText(toMarkdown(history)).then(() => {
      setCopied(true);
      setTimeout(() => setCopied(false), 2000);
    });
  };

  return (
    <div style={{ padding: "16px", fontFamily: "monospace" }}>
      <div
        ref={divRef}
        contentEditable
        suppressContentEditableWarning
        style={{
          border: "1px solid #ccc",
          padding: "8px",
          minHeight: "100px",
          marginBottom: "8px",
        }}
      >
        ここを編集してください
      </div>

      <button onClick={handleSave}>保存</button>

      {history.length > 0 && (
        <>
          <div style={{ marginTop: "24px" }}>
            <strong>履歴</strong>
            <table style={{ marginTop: "8px", borderCollapse: "collapse", width: "100%" }}>
              <thead>
                <tr>
                  <th style={thStyle}>#</th>
                  <th style={thStyle}>innerText</th>
                  <th style={thStyle}>innerHTML</th>
                  <th style={thStyle}>textContent</th>
                  <th style={thStyle}>fixed</th>
                </tr>
              </thead>
              <tbody>
                {history.map((entry) => (
                  <tr key={entry.id}>
                    <td style={tdStyle}>{entry.id}</td>
                    <td style={tdStyle}>{entry.innerText}</td>
                    <td style={tdStyle}>{entry.innerHTML}</td>
                    <td style={tdStyle}>{entry.textContent}</td>
                    <td style={tdStyle}>{entry.fixed}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          <div style={{ marginTop: "24px" }}>
            <strong>Markdown出力</strong>
            <button onClick={handleCopy} style={{ marginLeft: "8px" }}>
              {copied ? "コピーした！" : "コピー"}
            </button>
            <pre style={{ marginTop: "8px", padding: "8px", border: "1px solid #ccc" }}>
              {toMarkdown(history)}
            </pre>
          </div>
        </>
      )}
    </div>
  );
};

export default App;
```
