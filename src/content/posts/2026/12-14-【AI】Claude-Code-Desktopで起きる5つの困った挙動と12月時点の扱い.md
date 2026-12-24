---
title: "【AI】Claude Code Desktopで起きる5つの困った挙動と、2026年12月時点の扱い【Claude Code】"
pubDate: 2026-12-14
categories: ["AI"]
tags: []
---

こんにちは、フリーランスエンジニアのmohです。この記事はほとんどAIが書いたものを、私が加筆修正しています。検証不十分な部分もあるかと思いますが、ご容赦ください。ご指摘等ございましたら、Github issueか、Xでお願いいたします。

Claude のデスクトップアプリの Code タブ（以下 Desktop）で Claude Code を使うと、困った挙動がいくつか起きます。そのうち 5 つの公式の扱いを、2026 年 12 月 14 日の時点で、GitHub の issue・公式の更新履歴・公式 docs で調べました。4 つは Desktop だけで起き、残る 1 つはターミナルアプリで動かす Claude Code（以下 CLI）でも同じでした。

## 結論

**CLI に移れば避けられる 4 つ**

- 3 つは不具合として GitHub に報告され、Open（未解決）のままです。Anthropic の返答も、直した版もありません
  - Auto モード（安全そうな操作を確認なしで通すモード）でも、Claude が Code タブ内のターミナルの欄（ペイン）に打つコマンドが毎回確認になる
  - effort（モデルがどれだけ考えてから答えるかの段階）が、新しいセッションで勝手に medium に落ちる
  - アプリのメモリが増え続ける
- 1 つはアプリの作りです。Desktop が Claude に渡すツールと指示が、自分の CLAUDE.md（Claude への決まりを書くファイル）とぶつかることがあります

この 4 つを避けたいなら、CLI に移るのが一番確実です。

**設定で戻せる 1 つ**

- 新しいモデルでは、TaskCreate などのタスクの道具が既定で外れます。CLI でも同じ公式の仕様で、環境変数 1 つで戻せます

## 5 つの挙動の一覧

| 挙動 | 起きる所 | 公式の扱い | 出どころ |
|---|---|---|---|
| Auto でもターミナルのペインのコマンドが毎回確認になる | Desktop | 不具合の報告が Open | [#107177](https://github.com/anthropics/claude-code/issues/107177) |
| effort が勝手に medium に落ちる | Desktop | 不具合の報告が Open | [#106142](https://github.com/anthropics/claude-code/issues/106142) |
| アプリのメモリが増え続ける | Desktop | 不具合の報告が Open | [#94559](https://github.com/anthropics/claude-code/issues/94559) |
| Desktop が専用のツールと指示を Claude に渡す | Desktop | アプリの作り | 12 月 10 日の版のアプリ本体にあるツールの説明文 |
| タスクの道具が既定で外れる | Desktop と CLI | 公式の仕様 | [公式 docs](https://code.claude.com/docs/en/tools-reference#task-tool-availability) |

## ターミナルのペインのコマンド

設定に Bash の `ask` か `deny` のルールが 1 つでもあると、Claude がターミナルのペインに打つコマンドは、Auto でも毎回確認になります。`ask` は特定のコマンドを確認に回すルール、`deny` は止めるルールで、`settings.json` の `permissions` に書きます。ルールがそのコマンドに当たるかどうかは関係ありません。

Auto は Code タブの既定のモードで、本来は危なそうな操作だけを止めます。

#107177 の報告では、`.env` を読むコマンドを確認に回すルールが 1 つあるだけで、`node --version` にも確認が出ました。11 月 1 日までは起きなかったとされ、11 月 4 日に立った issue は今も Open です。同じ報告によると、打つコマンドそのものを `allow`（許可）のルールに足しても確認は消えません。ルールを全部外すと出なくなります。

確認が毎回出るのは、開発サーバーの起動のように、Claude が専用のツールでペインに打つコマンドです。ふつうの Bash のツールで打つコマンドは、同じセッションでも Auto の判定に回ります。

Bash の `ask`・`deny` のルールを残したまま、Desktop で Claude にペインのコマンドを打たせるなら、今は毎回、確認に答えることになります。

## effort が medium に落ちる

Desktop で新しいセッションを始めると、effort を high や xhigh にしていても、最初のメッセージを送ったところで medium に落ちます。effort はメッセージ欄の下のメニューで選びますが、落ちてもメニューの表示は変わらないので、気づきにくいです。

#106142 は、10 月 30 日公開の Desktop の版から起きるようになったとして立ち、今も Open です。同じ症状の [#104336](https://github.com/anthropics/claude-code/issues/104336)・[#99862](https://github.com/anthropics/claude-code/issues/99862) は、直らないまま、しばらく動きが無かったので自動で閉じられました。

Desktop で high 以上を使うなら、最初のメッセージを送った後に effort を見て、落ちていたら選び直すしかありません。

## アプリのメモリ

Desktop は使っているうちにメモリが増えます。#94559 は、Desktop が 131〜140 GB まで増えて macOS が固まるという報告で、9 月から Open です。同じ作業で CLI は 200 MB 以下だった、とも書かれています。

更新履歴では、メモリが増え続ける件の修正が 8〜9 月の版に何度か出ています。ただ、#94559 はその後の 9 月 15 日に立っていて、それより後の版に修正はありません。

CPU にも似た報告があります。Desktop が起動した Claude Code の処理が、何もしていない間も CPU を 1 コアずつ使い、作業が終わったセッションの分も残り続ける件です（[#107009](https://github.com/anthropics/claude-code/issues/107009)、Open）。

今のところ、使わないセッションを閉じ、重くなったらアプリを立ち上げ直すしかありません。

## アプリが渡すツールと指示

自分の CLAUDE.md でタスクの管理や答えの終わり方を決めていると、Desktop の指示とぶつかります。Desktop は、次の 2 つのツールを Claude に渡すからです。

- `update_plan`: アプリにタスクの一覧を出す
- `wrap_up`: Claude が答え終わるときに、まとめと次の一手の案を出す。説明には、作業をしたときは毎回呼べ、と書かれている

たとえば TaskCreate でタスクを積む決まりにしていても、アプリはタスクの一覧に `update_plan` を使わせます。`update_plan` は呼ぶたびに一覧を丸ごと置き換えるので、前に積んだ項目が消えることがあります。

12 月 10 日の版には、2 つのツールも、`wrap_up` の「毎回呼べ」という説明も入っています。CLI ではこの 2 つは渡されないので、自分の決まりとのぶつかりを避けたいなら CLI を使うことになります。

## タスクの道具

Opus 4.7・Sonnet 4.6・Haiku 4.5 より新しいモデル（Opus 5.5 など）では、TaskCreate・TaskGet・TaskUpdate・TaskList が既定で外れます。Claude がタスクの一覧を作って更新する道具で、外れるのは CLI でも Desktop でも同じです。

これは不具合ではなく、[公式 docs](https://code.claude.com/docs/en/tools-reference#task-tool-availability) に書かれた仕様です。理由は、新しいモデルはタスクの一覧が無くても作業を追えることと、ツールの説明の分だけ、モデルが一度に読める量が減ることとされています。

使いたいなら、`~/.claude/settings.json` の `env` に次を入れると、どのモデルでも戻ります。

```
CLAUDE_CODE_ENABLE_TODO_TOOLS=1
```

## 対処

効く順に並べます。

1. CLI に移る。Desktop だけで起きる 4 つをまとめて避けられます
2. Desktop を使うなら、新しいセッションでは最初のメッセージを送った後に effort を見る
3. Desktop で使わないセッションは閉じ、重くなったら立ち上げ直す
4. タスクの道具を使いたいなら、`CLAUDE_CODE_ENABLE_TODO_TOOLS=1` を `env` に入れる

## 調べた版

| | 版 |
|---|---|
| Desktop | v19.9903.1（2026-12-10 公開。中で動く Claude Code は 2.1.345） |
| CLI | 2.1.346 |

公式の更新履歴は [Claude Desktop の更新履歴](https://claude.com/docs/cowork/claude-desktop-changelog) を 12 月 10 日の版まで読みました。これより新しい版では、扱いが変わっているかもしれません。
