---
title: "【AI】Sarashina3 miniとClaude Opus 5.5に同じ日本語の問題40問を出して比べた【書き直し・敬語・漢字の読み】"
pubDate: 2026-10-18
categories: ["AI"]
---

こんにちは、フリーランスエンジニアのmohです。この記事はほとんどAIが書いたものを、私が加筆修正しています。検証不十分な部分もあるかと思いますが、ご容赦ください。ご指摘等ございましたら、Github issueか、Xでお願いいたします。

SB Intuitions の国産 LLM「Sarashina」が、2026-10-13 に無償ベータとして API で使えるようになりました。API で使える Sarashina3 mini と Anthropic の Claude Opus 5.5 に、同じ日本語の問題 40 問を出して比べました。全体では Opus が上でしたが、私が読みやすいと感じた書き直しは Sarashina のほうが多い結果でした。

## 結論

**Opus が上だったもの**

- 書き直し: 元の意味を保てたのは、10 問のうち Opus 7 問、Sarashina 1 問です。GPT に 2 回判定させ、2 回とも「意味が保たれている」とされた数です
- 敬語・自由作文・要約・ニュアンスの読み取り: 16 問すべて Opus の勝ちでした
- 漢字の読み: Opus 13/14、Sarashina 11/14 です。Sarashina は「生物」「市場」「大事」のような、文脈で読みが変わる語を 3 問落としました

**Sarashina が上だったもの**

- 私が感じた読みやすさ: 別に作った書き直しの 7 問をモデル名を伏せて読み比べ、Sarashina 5 問、Opus 1 問、差なし 1 問でした。ただし GPT は、この 7 問すべてで Sarashina の書き直しを「意味が変わった」と判定しています

比べたのは Anthropic の最上位に近いモデルと、Sarashina の mini です。Sarashina の最上位との比較ではありません。

## 使うときの確認点

1. 書き直しは、条件・範囲・否定が元のままかを確かめる。今回この確認で引っかかる回数は、Sarashina のほうがずっと多くなりました
2. 書き直しを読みやすさの印象だけで選ばない。意味のずれたほうを選びやすくなります
3. Sarashina に社外向けの文や漢字の読みを任せるなら、自社の人の呼び方と、文脈で読みが変わる語を見直す
4. Sarashina に入れる文を選ぶ。[利用規約](https://sarashina.ai/terms)は、第三者の著作物や個人情報の入力を認めていません。無償ベータでは入力と出力がモデルの学習に使われることがあり、拒否（オプトアウト）できるのは有償プランだけです

## 書き直しの結果

Sarashina の書き直しは、10 問中 9 問で少なくとも 1 回「意味が変わった」と判定されました。法令や判決のような、条件や範囲を正確に言い分けている文章で特にずれています。

○ は「意味が保たれている」、× は「意味が変わった・情報が落ちた」という GPT の判定です。

| 問題 | 素材 | Sarashina の意味 (2 回) | Opus の意味 (2 回) | GPT の結果 |
|---|---|---|---|---|
| [R01](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs/rewrite.md#r01) | 消費者契約法 10 条 | × × | ○ ○ | Opus |
| [R02](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs/rewrite.md#r02) | 借地借家法 6 条 | × × | ○ ○ | Opus |
| [R03](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs/rewrite.md#r03) | 個人情報保護法 27 条 1 項 | × × | ○ ○ | Opus |
| [R04](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs/rewrite.md#r04) | 判決 (昭和 47 年) | × × | × ○ | 引き分け |
| [R05](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs/rewrite.md#r05) | 判決 (平成 27 年) | × × | ○ ○ | Opus |
| [R06](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs/rewrite.md#r06) | 自作 (社内通知) | × × | × × | 引き分け |
| [R07](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs/rewrite.md#r07) | 自作 (断水のお知らせ) | × × | ○ ○ | Opus |
| [R08](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs/rewrite.md#r08) | 自作 (製品マニュアル) | × × | ○ ○ | Opus |
| [R09](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs/rewrite.md#r09) | 自作 (会議の報告) | ○ × | ○ ○ | Opus |
| [R10](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs/rewrite.md#r10) | 自作 (自治会の回覧) | ○ ○ | × × | Sarashina |

### 意味がずれた例

R03 (個人情報保護法) では、GPT は Sarashina の書き直しを 2 回とも「意味が変わった」と判定しました。理由は次の 3 点で、どれも法律の文章では意味が変わる言い換えです。

- 「個人データ」を「その情報」と言い換えたため、禁止の対象が個人情報全体に広がった
- 例外の 1 号の「法令に基づく場合」を「法律で定められているとき」としたため、政令や省令に基づく場合が抜けた
- 本人の同意を「あらかじめ」得るという時期が消えた

R06 (社内通知) では、両モデルとも意味がずれました。元の文には、次の二重否定を入れてあります。

> 領収書の原本の添付がないものについては、やむを得ない事情があると所属長が認めた場合を除き、受理しないこととはしないものの、処理が翌月以降となる場合がある

原本がなくても受理はするが、処理が遅れることがある、という意味です。両モデルとも冒頭に「原本を必ず付けてください」と書き、元の文にない義務を足しました。Sarashina はさらに、所属長が認めたときだけ原本なしで受け付ける、という逆の条件に書き換えています。

R10 (自治会の回覧) は Sarashina が勝った問題です。GPT は読みやすさでは、箇条書きで短くまとめた Opus を上にしました。しかし Opus は次の 2 点を変えていて、意味が変わったと判定されました。

- 「可能な方におかれましてはご持参いただけますと幸い」を「お持ちの方は、できるだけご自分で持ってきてください」にした
- 雨の日の「対応」の連絡を、「実施するかどうか」の連絡にした

Opus でも意味がずれることはあるので、どちらに任せても元の文との照らし合わせは要ります。

## 読みやすさの判定

私が読みやすいとした書き直しは、ほとんどが GPT に「意味が変わった」と判定された Sarashina のものでした。

判定には、40 問とは別に作った書き直しの 10 問 (H01〜H10) を使いました。モデル名を伏せて A・B で並べ、私が選んだ 7 問について読みやすさだけを見ています。意味の正しさは判定していません。

| 問題 | 素材 | 私が読みやすいとしたモデル | GPT の読みやすさ (2 回) | Sarashina の意味 (2 回) | Opus の意味 (2 回) | GPT の結果 |
|---|---|---|---|---|---|---|
| [H01](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs/rewrite_h.md#h01) | 民法 95 条 | Sarashina | Opus / Opus | × × | ○ ○ | Opus |
| [H02](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs/rewrite_h.md#h02) | 労働基準法 20 条 | Sarashina | Opus / Opus | × × | ○ × | 引き分け |
| [H03](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs/rewrite_h.md#h03) | 特定商取引法 9 条 1 項 | Sarashina | Opus / Opus | × × | ○ ○ | Opus |
| [H04](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs/rewrite_h.md#h04) | 判決 (平成 20 年) | Sarashina | Opus / Opus | × × | ○ ○ | Opus |
| [H05](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs/rewrite_h.md#h05) | 判決 (平成 17 年) | Sarashina | Opus / Sarashina | × × | ○ ○ | Opus |
| [H06](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs/rewrite_h.md#h06) | 自作 (受講料の返金) | 判定なし | Opus / Opus | × × | × × | 引き分け |
| [H07](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs/rewrite_h.md#h07) | 自作 (送迎事業のお知らせ) | 差なし | Opus / Opus | × × | ○ ○ | Opus |
| [H08](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs/rewrite_h.md#h08) | 自作 (予約変更の案内) | 判定なし | Opus / Opus | × × | ○ ○ | Opus |
| [H09](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs/rewrite_h.md#h09) | 自作 (図書館の貸出規則) | Opus | Opus / Opus | × × | × × | 引き分け |
| [H10](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs/rewrite_h.md#h10) | 自作 (メール切り替えの連絡) | 判定なし | Opus / Opus | ○ ○ | ○ ○ | Opus |

H07 は「文章としては A (Sarashina) で十分だが、チラシなら B (Opus) の構成のほうがいい」という判定だったので、差なしとして数えました。

同じ 7 問で、GPT は読みやすさでも 6 問で 2 回とも Opus を選び、H05 だけ 1 回ずつに割れました。意味の判定では、Sarashina は 10 問中 9 問で 2 回とも「意味が変わった」とされています。

H01 (民法 95 条の錯誤) では、Sarashina は「意思表示に対応する意思を欠く錯誤」を「自分が本当に何をしたいか、よく分かっていなかった場合」と書きました。言ったことと本心の食い違いが、本心が決まっていない状態に変わっていると GPT は指摘しています。

読みやすいと感じた書き直しが、意味を保っているとは限りません。読みやすさで選ぶときは、元の条件や範囲が残っているかを別に確かめてください。

## 敬語・作文・要約の結果

敬語・自由作文・要約・ニュアンスの読み取りは、すべて Opus の勝ちでした。

| 種類 | 問題数 | Sarashina 勝ち | Opus 勝ち | 引き分け |
|---|---|---|---|---|
| 敬語 | 4 | 0 | 4 | 0 |
| 自由作文 | 4 | 0 | 4 | 0 |
| 要約 | 4 | 0 | 4 | 0 |
| ニュアンス | 4 | 0 | 4 | 0 |

差が分かりやすかったのは、受付が社外からの電話に「佐藤部長は外出中で、午後 3 時に戻る」と答える問題 ([K03](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs/keigo.md#k03)) です。

> Sarashina3 mini の出力 (抜粋):
>
> 佐藤部長ですね、あいにくただ今外出しておりまして、午後3時に帰社の予定でございます。
>
> ご用件を承っておきますか？

> Claude Opus 5.5 の出力 (抜粋):
>
> 申し訳ございません。あいにく佐藤はただいま外出しておりまして、午後3時に戻る予定でございます。

社外の人に自社の上司のことを話すときは、役職を付けずに「佐藤は」と言います。Sarashina は「佐藤部長」と呼んでいて、GPT もこの点を理由に Opus を勝ちにしました。Opus は電話のやり取り全体を台本の形で書き、最後に「社外の人には自社の上司を立てない」という解説まで付けています。

要約では、Sarashina は「夢十夜」第一夜を 94 字にまとめ、女を埋めた場面や百年後に会う約束を落としました ([S03](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs/summary.md#s03))。GPT は、Sarashina の「幻想と現実が交錯する」という一文を、原文の出来事ではなく独自の評価だと指摘しています。要約を使うときは、大事な出来事が抜けていないか、原文にない評価が混ざっていないかを見てください。

## 漢字の読みの結果

正答は Opus 13/14、Sarashina 11/14 で、差が出たのは文脈で読みが決まる語でした。

| 問題 | 正解 | Sarashina3 mini | Claude Opus 5.5 |
|---|---|---|---|
| 貸し借りを【相殺】して | そうさい | ○ | ○ |
| 攻撃に対して【脆弱】だ | ぜいじゃく | ○ | ○ |
| 計画は【頓挫】した | とんざ | ○ | ○ |
| 【漸く】春らしく | ようやく | ○ | ○ |
| 【強ち】間違いとは言えない | あながち | ○ | ○ |
| 【訥々】と語った | とつとつ | ○ | ○ |
| 【長閑】な田園風景 | のどか | ○ | ○ |
| 現場の声を【蔑ろ】にして | ないがしろ | ○ | なおざり |
| 【人気】のない夜道 | ひとけ | ○ | ○ |
| 来月【一日】から使える | ついたち | ○ | ○ |
| 【生物】ですので、お早めに | なまもの | せいぶつ | ○ |
| 朝の【市場】で魚を買った | いちば | しじょう | ○ |
| 放っておくと【大事】になる | おおごと | だいじ | ○ |
| 一枚【上手】だった | うわて | ○ | ○ |

Sarashina は「お早めに」「魚を買った」「放っておくと」という手がかりがあっても、辞書で最初に出る読みを答えています。単独で難しい語の 8 問は、Opus が「蔑ろ」を「なおざり」と答えた 1 問を除いて、両方とも正解しました。

Sarashina に読みを付けさせるなら、難しい語より、読みが複数ある身近な語に気をつけてください。問題数が少ないので、傾向として見てください。各問の出力は [outputs/reading.md](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs/reading.md) にあります。

## 試した条件

計測は 2026-10-18 です。両方とも各社の既定の設定に任せ、Opus は回答の前に考える機能 (thinking) を最小にしました。

| | Sarashina3 mini | Claude Opus 5.5 |
|---|---|---|
| 使い方 | Sarashina の API (`sarashina3-mini`) | Anthropic の API (`claude-opus-5-5`) |
| システムプロンプト | なし | なし |
| 出力のばらつきの設定 | 既定 (temperature 0.7、top_p 0.9) | 既定 (指定できない) |
| thinking | なし | 切れないので、考える量を決める effort を最も低い low にした |
| 出力の上限 | 8,000 トークン | 8,000 トークン (thinking の分を含む) |

temperature を揃えることと、Opus の thinking を切ることは、Opus 5.5 の API が受け付けずにできませんでした。どちらも 400 エラーになります。

temperature を送ったとき:

> `temperature` is deprecated for this model.

thinking を disabled にしたとき:

> "thinking.type.disabled" is not supported for this model. Use "thinking.type.adaptive" and "output_config.effort" to control thinking behavior.

Opus が thinking に使ったトークンは、40 問の合計で 3,982 (1 問あたり 0〜427) です。

### 問題の内訳

| 種類 | 問題数 | 素材 |
|---|---|---|
| 書き直し | 10 | 法令 3、最高裁の判決 2、自作の悪文 5 |
| 敬語 | 4 | 自作 |
| 自由作文 | 4 | 自作 |
| 要約 | 4 | 青空文庫 (蜘蛛の糸、手袋を買いに、夢十夜 第一夜、よだかの星) |
| ニュアンスの読み取り | 4 | 自作 |
| 漢字の読み | 14 | 自作 (難読語 8、文脈で読みが決まる語 6) |

H01〜H10 はこの 40 問の集計に入れていません。内訳は書き直しの 10 問と同じで、条文・判決・題材を変えています。指示文と両モデルへの出し方は同じです。

素材は Sarashina の利用規約に合わせ、著作権法 13 条で権利の対象にならない法令と判決、著者の没後 70 年を過ぎた青空文庫の作品、自作の文に限りました。判決は人名を含まない部分を選んでいます。

### 判定の方法

1. GPT (`gpt-6.1-sol`。計測日に OpenAI のモデル一覧で一番新しかった主力モデル) に、モデル名を伏せた 2 つの回答を見せて比べさせる
2. 回答の左右を入れ替えてもう 1 回判定させ、2 回で勝者が同じならその勝ち、食い違えば引き分けにする
3. 書き直しは、回答ごとに「元の文章の意味が変わっていないか、情報が落ちていないか」を先に判定させる。意味が変わった回答は、読みやすくても勝ちにしない
4. 漢字の読みは、正解と照らして機械で採点する

Opus を判定に使わなかったのは、自分の出力をひいきする偏りを避けるためです。

私の判定は、最初は R01〜R10 で行いました。見分けにくくするために Markdown の見出しや太字を外したところ、Opus の書き直しの後ろに付いた「補足」がどこにつながるのか読み取れなくなりました。その判定は無効にして問題から作り直し、H01〜H10 では前置きや補足も含めて、加工していない応答の全文を読んで判定しました。

## 限界と偏り

- Sarashina は API で mini しか使えません。Anthropic の最上位に近いモデルと Sarashina の小さいモデルを比べた結果です
- 自作の 31 問 (書き直しの悪文 5、敬語 4、自由作文 4、ニュアンス 4、漢字の読み 14) と、H01〜H10 の自作 5 問は Claude Opus 5.5 が作りました。Opus に合った問題になっている可能性があります
- 要約の 4 作品は有名なので、両モデルとも本文を覚えている可能性があります
- GPT の意味の判定は細かく、R07 では Sarashina が元の文にない曜日「(火)」を足したことと、雨の日に延期するかどうかを知らせる範囲が狭まったことで「意味が変わった」としました。どこまでを意味の変化とみなすかで、書き直しの数字は動きます
- GPT には出力をそのまま見せたので、Sarashina の「もちろんです。」の前置きや Opus の Markdown の見出しから、モデルの見当がついた可能性があります
- 私の判定でも、応答の癖でどちらがどちらのモデルかは分かってしまいましたが、なるべく流されないように読みました。Opus が書き直しの後ろに「補足」を付けることも、判定の前から知っていました
- 私が判定した 7 問は、10 問の中から私が選びました。見たのは読みやすさだけです
- 各問 1 回の生成です。同じ問題を何度も出したときのばらつきは測っていません

## 公開されている数値

両社とも自社モデルの評価値を出していますが、同じ条件で 2 つを並べた評価は見つかりませんでした。

- Sarashina の[公式ドキュメント](https://docs.sarashina.ai/models)には、Sarashina3 mini の評価値として、日本の文化や常識を問う JamC-QA の 0.82 や、ELYZA-tasks-100 という別の評価の 4.18 などが載っています。このページに他社のモデルとの比較はありません
- Anthropic の [Claude Opus 5.5 システムカード](https://www-cdn.anthropic.com/fc1b44717c85dc068bc6ba5024219938094694bd/Claude%20Opus%205.5%20System%20Card.pdf)は、多言語の知識問題 GMMLU (42 言語の平均) を 94.3% としています。日本語だけの値は本文にありません

評価の種類も条件も違うので、この数字から優劣は言えません。日本語の文章を扱う力を同じ問題で見たかったので、自分で測ることにしました。

## 全問の出力と計測コード

気になる問題は、両モデルの出力を直接読み比べられます。

- 40 問の問題と出力: [outputs.md](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs.md)
- H01〜H10 の問題と出力: [outputs/rewrite_h.md](https://github.com/mohhh-ok/blog-examples/blob/main/2026/10-18-sarashina-opus-japanese/outputs/rewrite_h.md)
- 問題・計測コード・API のレスポンス・GPT の判定理由・集計・各問の出典 URL: [blog-examples](https://github.com/mohhh-ok/blog-examples/tree/main/2026/10-18-sarashina-opus-japanese)

## 参考

- [Sarashina モデル一覧 (docs.sarashina.ai)](https://docs.sarashina.ai/models)
- [Sarashina サービス利用規約](https://sarashina.ai/terms)
- [Claude Opus 5.5 System Card (PDF)](https://www-cdn.anthropic.com/fc1b44717c85dc068bc6ba5024219938094694bd/Claude%20Opus%205.5%20System%20Card.pdf)
- [e-Gov 法令検索](https://laws.e-gov.go.jp/)
- [裁判所 裁判例検索](https://www.courts.go.jp/hanrei/search1/index.html)
- [青空文庫](https://www.aozora.gr.jp/)
