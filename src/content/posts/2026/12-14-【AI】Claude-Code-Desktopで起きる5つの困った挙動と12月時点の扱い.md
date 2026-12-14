---
title: "【AI】Claude Code Desktopで起きる5つの困った挙動と、2026年12月時点の扱い【Claude Code】"
pubDate: 2026-12-14
categories: ["AI"]
tags: []
---

こんにちは、フリーランスエンジニアのmohです。この記事はほとんどAIが書いたものを、私が加筆修正しています。検証不十分な部分もあるかと思いますが、ご容赦ください。ご指摘等ございましたら、Github issueか、Xでお願いいたします。

Claude のデスクトップアプリの Code タブ（以下 Desktop）で Claude Code を使うと、ターミナルアプリで動かす Claude Code（以下 CLI）には無い困った挙動がいくつかあります。2026 年 12 月 14 日の時点で、5 つについて、公式がどう扱っているかを GitHub の issue・公式の更新履歴・公式 docs で調べました。

## 結論

Desktop だけで起きる物が 4 つ、CLI でも同じ物が 1 つです。

Desktop だけで起きる 4 つ

- 3 つは不具合として GitHub に報告され、未解決（Open）のままです。Anthropic の返答も、直した版もありません
  - 確認を減らすモード（Auto）でも、Code タブのターミナルのペインで打つコマンドが毎回確認になる
  - effort が、新しいセッションで勝手に medium に落ちる
  - アプリのメモリが増え続ける
- 1 つはアプリの作りです。Desktop は自分のツールと使い方の指示を Claude に渡していて、自分の CLAUDE.md の決まりとぶつかることがあります

この 4 つを避けたいなら、CLI に移るのが一番確実です。

CLI でも同じ 1 つ

- 公式の仕様です。新しいモデルでは、TaskCreate などのタスクの道具が既定で外れます。環境変数 1 つで戻せます

## 調べた版

| | 版 |
|---|---|
| Desktop | v19.9903.1（2026-12-10 公開。中で動く Claude Code は 2.1.345） |
| CLI | 2.1.346 |

公式の更新履歴は [Claude Desktop の更新履歴](https://claude.com/docs/cowork/claude-desktop-changelog) を 12 月 10 日の版まで読みました。

## 5 つの挙動の一覧

| 挙動 | 公式の扱い | 出どころ |
|---|---|---|
| Auto でもターミナルのペインのコマンドが毎回確認になる | 不具合の報告が Open | [#107177](https://github.com/anthropics/claude-code/issues/107177) |
| effort が勝手に medium に落ちる | 不具合の報告が Open | [#106142](https://github.com/anthropics/claude-code/issues/106142) |
| アプリのメモリが増え続ける | 不具合の報告が Open | [#94559](https://github.com/anthropics/claude-code/issues/94559) |
| アプリが自分のツールと指示を渡す | アプリの作り | 12 月 10 日の版のアプリ本体にあるツールの説明文 |
| タスクの道具が既定で外れる | 公式の仕様 | [公式 docs](https://code.claude.com/docs/en/tools-reference#task-tool-availability) |

## ターミナルのペインのコマンド

Auto は Code タブの権限のモードの 1 つで、安全そうな操作は確認なしで通し、危なそうな物だけ止めます。Code タブの既定のモードです。

Code タブの中にはターミナルのペインを開けます。Desktop の Claude は、そのペインにコマンドを打つ専用のツールを持っています。設定（`settings.json` の `permissions`）には、特定のコマンドを確認に回す `ask` と、止める `deny` のルールを書けます。ここに Bash のルールが 1 つでもあると、このツールで打つコマンドは Auto でも毎回確認になります。ルールがそのコマンドに当たるかどうかは関係ありません。

#107177 の報告では、`.env` を読むコマンドを確認に回すルールが 1 つあるだけで、`node --version` にも確認が出ました。11 月 1 日までは起きなかったとされ、11 月 4 日に立った issue は今も Open です。同じ報告によると、打つコマンドそのものを許可のルール（`allow`）に足しても確認は消えず、ルールを全部外すと出なくなります。

Claude がふつうの Bash のツールで打つコマンドは、同じセッションでも Auto の判定に回ります。確認が毎回出るのは、開発サーバーの起動のように Claude がペインに打つコマンドです。

設定に Bash の ask・deny のルールがあり、Desktop で Claude にペインのコマンドを打たせるなら、今は毎回押すことになります。

## effort が medium に落ちる

effort は、モデルがどれだけ考えてから答えるかの段階で、メッセージ欄の下のメニューで選びます。

Desktop で新しいセッションを始めると、effort を high や xhigh にしていても、最初のメッセージを送ったところで medium に落ちます。メニューの表示は変わらないので、気づきにくいです。

#106142 は、10 月 30 日公開の Desktop の版から起きるようになったとして立ち、今も Open です。同じ症状の [#104336](https://github.com/anthropics/claude-code/issues/104336)・[#99862](https://github.com/anthropics/claude-code/issues/99862) は、直らないまま、しばらく動きが無かったので自動で閉じられました。

Desktop で high 以上を使うなら、最初のメッセージを送った後に effort を見て、落ちていたら選び直すしかありません。

## アプリのメモリ

Desktop は使っているうちにメモリが増えます。#94559 は、Desktop が 131〜140 GB まで増えて macOS が固まるという報告で、9 月から Open です。同じ作業で CLI は 200 MB 以下だった、とも書かれています。

更新履歴では、メモリが増え続ける件の修正が 8〜9 月の版に何度か出ていますが、#94559 はその後の 9 月 15 日に立っています。それより後の版に修正はありません。

CPU にも似た報告があります。Desktop が起動した Claude Code の処理が、何もしていない間も CPU を 1 コアずつ使い、作業が終わったセッションの分も残り続ける件（[#107009](https://github.com/anthropics/claude-code/issues/107009)、Open）です。

今のところ、使わないセッションを閉じ、重くなったらアプリを立ち上げ直すしかありません。

## アプリが渡すツールと指示

Desktop は、`update_plan`（アプリにタスクの一覧を出す）と `wrap_up`（ターンの終わりにまとめと次の一手の案を出す）という自分のツールを Claude に渡します。ターンは、こちらが 1 回送ってから Claude が答え終わるまでの一往復です。`wrap_up` の説明には、作業をしたターンでは毎回呼べ、と書かれています。

自分の CLAUDE.md でタスクの管理やターンの終わり方を決めていると、アプリの指示とぶつかります。たとえば TaskCreate でタスクを積む決まりにしていても、アプリはタスクの一覧に `update_plan` を使わせます。`update_plan` は呼ぶたびに一覧を丸ごと置き換えるので、前に積んだ項目が消えることがあります。

12 月 10 日の版の中身を見ると、この 2 つのツールは残っていて、`wrap_up` の説明の「毎回呼べ」も残っていました。CLI ではこの 2 つは渡されません。

## タスクの道具

TaskCreate・TaskGet・TaskUpdate・TaskList は、Claude がタスクの一覧を作って更新する道具です。Opus 4.7・Sonnet 4.6・Haiku 4.5 より新しいモデル（Opus 5.5 など）では、既定で外れます。CLI でも Desktop でも同じです。

これは不具合ではなく、[公式 docs](https://code.claude.com/docs/en/tools-reference#task-tool-availability) に書かれた仕様です。理由は、新しいモデルは書いたチェックリストが無くても作業を追えること、ツールの説明が文脈を使うこととされています。

使いたいなら、`~/.claude/settings.json` の `env` に次を入れると、どのモデルでも戻ります。

```
CLAUDE_CODE_ENABLE_TODO_TOOLS=1
```

## 対処

効く順に並べます。

1. CLI に移る。ターミナルのペインのツール、`update_plan`・`wrap_up` は CLI に無く、effort とメモリの報告も Desktop の物です。Desktop だけで起きる 4 つをまとめて避けられます
2. Desktop を使うなら、新しいセッションでは最初のメッセージを送った後に effort を見る
3. Desktop で使わないセッションは閉じ、重くなったら立ち上げ直す
4. タスクの道具を使いたいなら、`CLAUDE_CODE_ENABLE_TODO_TOOLS=1` を `env` に入れる
