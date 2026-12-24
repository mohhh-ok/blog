---
title: "【Chrome】150でWeb Speech APIのonresultが返ってこない問題【quality】"
pubDate: 2026-07-24
categories: ["開発"]
---

こんにちは、フリーランスエンジニアのmohです。

Chrome 拡張に音声入力を付けようとしたら、`webkitSpeechRecognition` がエラーも出さず、認識結果だけを返さない状態にはまりました。原因は、2026 年 6 月末リリースの Chrome 150 に入った仕様変更です。修正は 1 行で済みます。

## 直し方

自由に話した文を認識させるなら、`quality` に `"dictation"` を指定します。

```js
const rec = new webkitSpeechRecognition();
rec.lang = "en-US";
rec.interimResults = true;
rec.quality = "dictation"; // ← これを足すだけで直る
rec.start();
```

Chrome 149 以前には `quality` プロパティ自体がありません。代入しても使われないプロパティが 1 つ増えるだけで無害なので、バージョンで分岐せず、常に設定して問題ありません。

## 症状

エラーは出ません。イベントを全部購読すると、こうなります。

```
onstart
onaudiostart
onsoundstart      ← 音は検出されている
onspeechstart     ← 発話としても検出されている
onspeechend
onsoundend
onaudioend
(このまま何も起きない。回によっては onerror: no-speech)
```

マイクの音の取り込みも発話の検出も完全に動いているのに、認識結果を受け取る `onresult` だけがゼロ件です。`interimResults: true` なら、本来は話している最中から途中経過が流れ続けます。それも来ないなら、この問題を疑ってください。

MDN の公式デモ（[speech-color-changer](https://mdn.github.io/dom-examples/web-speech-api/speech-color-changer/)）も、執筆時点の Chrome 150 では同じ理由で動きません。「自分のコードが悪いのでは」と公式デモを確認しに行くと、公式デモも死んでいるので「環境が壊れた」と誤診するコースが完成しています。私は完走しました。

## 原因

Chrome 150 で `SpeechRecognitionOptions` に、認識の用途を選ぶ `quality` プロパティが追加されました。デフォルトは、限られた語彙だけを想定した `"command"` です。`quality` を指定していない既存のコードはこのモードになり、自由に話した文には、途中経過も含めて `onresult` が一切呼ばれなくなります。

選べる値は 3 つです（[仕様の explainer](https://github.com/WebAudio/web-speech-api/blob/main/explainers/quality-levels.md) から）。

| 値 | 想定用途 |
|---|---|
| `"command"`（デフォルト） | 短いフレーズ・限定語彙（スマートホーム操作など） |
| `"dictation"` | 連続発話・一般語彙（SMS・メール入力など） |
| `"conversation"` | 複数話者・雑音耐性（会議・字幕など） |

デフォルトは最も制限の強い値です。しかも [Intent to Ship](http://www.mail-archive.com/blink-dev@chromium.org/msg16460.html)（Chrome に機能を入れる前の告知）に、共通テストの web-platform-tests では確かめていないと明記されたまま、全ユーザーに有効化されました。文章を音声で入力させるコードは、どれも `"dictation"` の明示が必要になりました。

## 最小再現コード

ボタン 2 つで、未指定と `"dictation"` を比較できるページを置いておきます。自分の環境で同じ問題が起きるかを確かめられます。

[blog-examples/2026/07-24-web-speech-quality-chrome150](https://github.com/mohhh-ok/blog-examples/tree/main/2026/07-24-web-speech-quality-chrome150)

## 拡張でのマイク許可

Chrome 拡張で音声入力を作るなら、マイクの許可にも落とし穴があります。調査中に確定させたことを書き残しておきます。

どのサイトでも使えるようにする正解は、offscreen document（拡張が裏で開く、画面に出ないページ）です。手順は次のとおりです。

1. **オプションページでマイクを 1 回許可してもらいます。** 拡張のオプションページ（トップレベルの `chrome-extension://` タブ）で、マイクを使う API の `getUserMedia` を一度通すと、許可は拡張のオリジンに記録されます。offscreen document は許可プロンプトを出せないので、この導線は必須です。
2. **offscreen document で `getUserMedia` を呼びます。** 同じ拡張オリジンなので、以後はどのサイトを見ていてもプロンプトなしで使えます。
3. **取得した音声トラックを `start(mediaStreamTrack)` で渡します。** Chrome 135 以降で使えます。`SpeechRecognition` が内部で `getUserMedia` を呼ばなくなるので、offscreen document の中でも完結します。

`rec.start(track)` と `quality: "dictation"` を組み合わせたこの形で、マイクの取得から認識結果が返るまで、実機（Chrome 150）で動作しました。定番の音声入力拡張が、オプションページで 1 回許可すれば全サイトで使えるのも、この形だからです。

次の 2 つの方法では、サイトごとに許可が必要になります。

- **content script（閲覧中のページで動く拡張のスクリプト）から呼ぶ:** `getUserMedia` も `SpeechRecognition` も、マイク許可は閲覧中サイトのオリジンに付きます。ユーザーからは「そのニュースサイトがマイクを要求してきた」ように見えます。
- **拡張のページを iframe で埋め込む:** マイクの許可を持つのは埋め込み先のサイトで、iframe は `allow` 属性でそれを借りるだけです。拡張オリジンの iframe にも特例はありません（実機確認済み）。

## 出典

- [Chrome 150 リリースノート](https://developer.chrome.com/release-notes/150)
- [Web Speech API quality levels explainer](https://github.com/WebAudio/web-speech-api/blob/main/explainers/quality-levels.md)
- [Intent to Ship: SpeechRecognition quality](http://www.mail-archive.com/blink-dev@chromium.org/msg16460.html)
- [SpeechRecognition.start(audioTrack) — MDN](https://developer.mozilla.org/en-US/docs/Web/API/SpeechRecognition/start)
- [Permissions in cross-origin iframes — Chromium](https://www.chromium.org/Home/chromium-security/deprecating-permissions-in-cross-origin-iframes/)
- [chrome.offscreen — Chrome for Developers](https://developer.chrome.com/docs/extensions/reference/api/offscreen)
