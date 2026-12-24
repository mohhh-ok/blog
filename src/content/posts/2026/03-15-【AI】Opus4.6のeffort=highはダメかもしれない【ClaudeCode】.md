---
title: 【AI】Opus4.6のeffort=highはダメかもしれない【ClaudeCode】
pubDate: 2026-03-15
updatedDate: 2026-04-09
categories: ["AI"]
---

こんにちは、フリーランスエンジニアのmohです。

Claude CodeのOpus4.6で、effort（どれだけ深く思考するかの設定）をhighにすると品質が悪いという話があり、当初は私も、mediumを使う選択肢を考えていました。その後、開発者の一人であるBoris氏は、適応的思考（Adaptive Thinking、推論の量が変わる仕組み）の問題が品質低下につながっていると述べました。暫定的な対策として挙げられているのは、適応的思考を無効にし、effortをhighにすることです。

## 暫定的な対策

*2026年4月9日追記*

品質低下が気になる場合は、次の2つを設定します。

- `CLAUDE_CODE_DISABLE_ADAPTIVE_THINKING=1`（適応的思考を無効にする環境変数）
- `/effort high`（effortをhighにするコマンド）

Boris氏が、品質低下の話題について下記の掲示板で言及した内容です。

https://news.ycombinator.com/item?id=47664442

主なポイントは以下の通りです。

- 2026年3月3日にeffortのデフォルトがmediumに変更されたことが公式に確認された
- 適応的思考に問題があり、品質低下につながっている
- 特に、適応的思考によって推論量が0になった場合、ハルシネーション（事実と異なる出力）が発生する

以下は、この投稿が出る前に私が考察した内容です。参考のため残しておきます。

## highとmediumの選択

コスト面だけではなく、品質のためにmediumを使うのも、選択肢として考慮する必要がありそうです。

effortにはlow, medium, highなどの選択肢があり、モデルごとに指定できます。深く思考するほど品質が良くなると思われがちですが、実はそうとも限らないかもしれません。

## highへの不満の声

2026年2月10日には、Redditで、highよりmediumの方が品質がいいという投稿がありました。

> DefaultのHighは、毎回のように信頼性が後退してる気がするんだよね。なんでMediumをデフォルトにしないんだろ？

https://www.reddit.com/r/ClaudeCode/comments/1r0bb5z/opus_46_medium_effort_coding_is_huge

これはhighがデフォルトだった時の投稿で、highに不満を持つユーザーがいたことが確認できます。

## デフォルトの変遷

Opus4.6のデフォルトは、highからmediumに変わりました。

リリース当初のデフォルトはhighでした。2026年2月5日の公式ブログには、overthinking（考えすぎ）と思ったらeffortをmediumに下げるように書かれています。

> If you’re finding that the model is overthinking on a given task, we recommend dialing effort down from its default setting (high) to medium.

https://www.anthropic.com/news/claude-opus-4-6

2026年3月5日の時点では、MaxとTeamの加入者のデフォルトがmediumになっていました。速度と深さのトレードオフを考慮した変更とされています。

>  Version 2.1.68, shipped this week, restores the community's favorite magic keyword after a two-month absence that triggered hundreds of bug reports about degraded output quality. The same update also sets Opus 4.6 to medium effort by default for Max and Team subscribers - a trade-off between speed and depth that makes the ultrathink comeback more consequential than it sounds.

https://awesomeagents.ai/news/claude-code-ultrathink-returns-medium-effort-default/

時系列的に、highに不満を持つユーザーの反応を受けてmediumをデフォルトにしたのかもしれません。

2026年3月15日時点では、私のClaude CodeでもOpus4.6の使用時に、mediumがデフォルトですよといったメッセージが出ていました。今回調査するきっかけになったメッセージですが、残念ながらスクショは撮れていません。
