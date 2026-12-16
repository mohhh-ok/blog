---
title: "Tomarigi (止まり木)"
featured: 2
personal: true
startDate: 2026-07
techs: ["Tauri 2", "Rust", "React", "TypeScript", "WXT", "IndexedDB", "Web Audio", "Document Picture-in-Picture", "File System Access API"]
summary: Claude Code などの AI エージェントを何本も動かすときに、どれが返事を待っているかを鳥の姿で知らせるアプリ。デスクトップアプリ(オープンソース)と Chrome 拡張がある。
heroImage: ./desktop-garden.webp
---

AI エージェント(Claude Code・Codex など)を何本も動かしながら別の作業をしていると、どれが自分の返事を待っているのか分からなくなる。Tomarigi はエージェントごとに 1 羽の鳥を画面の隅に出し、作業中・返事待ち・完了を見分けられるようにする。

[デスクトップ版をダウンロード](https://moh-tech.net/tomarigi/desktop/) / [GitHub](https://github.com/mohhh-ok/tomarigi-desktop)(MIT) / [Chrome 拡張（Chrome ウェブストア）](https://chromewebstore.google.com/detail/tomarigi/jgkjejameolpmmnohlgahonfejfefjgp)

2026/07 に Chrome 拡張を作り、2026/09 にデスクトップアプリをオープンソースで公開した。今はデスクトップアプリが中心で、2026/12 時点で v0.28.1 まで出している。

## できること

- 鳥はほかの窓の上に浮いていて、鳥以外の場所はクリックが下の窓に届くので、作業の邪魔にならない
- 鳥を押すと、そのエージェントが動いているターミナルのタブや分割した画面へ移れる。Ghostty・iTerm2・WezTerm・tmux などに対応し、VS Code・Cursor でも Tomarigi の拡張を入れれば移れる
- 一覧の画面で、全部のエージェントの状態と、直近にやったことの要約を読める
- Claude Code・Codex・Gemini CLI・GitHub Copilot CLI・Cursor CLI・Sakana Code など 8 種類のエージェントに対応。エージェント側の設定は要らない
- AI の API キーかローカルの AI を設定すると、作業の区切りごとに要約を吹き出しで出し、コンシェルジュのフクロウが次に手を付けるエージェントを勧める
- Claude Code と Codex からは、調べた結果などを画像や動画ごと報告として受け取り、Tomarigi の窓で読める。文にコメントを付けて、まとめてエージェントに返せる(使うには Tomarigi の設定で一度有効にする)
- 要約は声でも読み上げる。OS の音声のほか、VOICEVOX などの手元の音声合成も使える
- アイコンは鳥・ネコ・ロボットなど 5 種類から選べる。画面は 43 言語に対応

![一覧の画面。エージェントごとに状態と要約が並ぶ](./desktop-perch.webp)

![フクロウのおすすめと、全エージェントの状態](./desktop-concierge.webp)

![エージェントからの報告。選んだ文にコメントを付けて返す](./desktop-report.webp)

## 作り

- デスクトップアプリは Tauri 2(Rust と Web 技術で作るアプリの枠組み)。macOS・Windows・Linux 向けに配布し、アプリが自分で新しい版に更新する。Windows と Linux は実機で確かめていない
- 各エージェントが手元に残す記録のファイルを読んで状態を判断する。サーバーは使わない
- Chrome 拡張は、ブラウザから手元のフォルダを読む仕組み(File System Access API)で、ブラウザの中だけで動く。状態が変わると、ブラウザで合成した鳴き声(Web Audio)で知らせる

![Chrome 拡張の画面](./hero.webp)
