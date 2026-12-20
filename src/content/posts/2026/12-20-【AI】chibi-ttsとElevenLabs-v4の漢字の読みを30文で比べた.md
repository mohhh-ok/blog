---
title: "【AI】約10MBの日本語TTS chibi-tts と ElevenLabs v4 に読み分けが要る30文を読ませると、正しく読めたのは chibi-tts 22文、ElevenLabs 24文"
pubDate: 2026-12-20
categories: ["AI"]
tags: []
---

こんにちは、フリーランスエンジニアのmohです。この記事はほとんどAIが書いたものを、私が加筆修正しています。検証不十分な部分もあるかと思いますが、ご容赦ください。ご指摘等ございましたら、Github issueか、Xでお願いいたします。

ブラウザで動く小さな日本語の音声合成 [chibi-tts と chibi-yomi](https://nyosegawa.com/posts/chibi-tts-and-chibi-yomi/) が公開されました。読みとアクセントを決める chibi-yomi と、音声にする chibi-tts を合わせて、ブラウザ向けの版で約 10 MB です。小さなモデルで漢字の読みがどこまで正しいかが気になったので、ElevenLabs の最新モデル `eleven_v4` と同じ 30 文を読ませて比べました。

## 結論

- 30 文で正しく読めたのは、chibi-tts が 22 文、ElevenLabs `eleven_v4` が 24 文でした。30 文・1 回ずつの結果なので、2 文の差は文の選び方で入れ替わる程度の差として読んでください
- ElevenLabs が強かったのは、文脈で読みが変わる語です（15 文中 chibi-tts 10 文、ElevenLabs 13 文）。「生物は早めに冷蔵庫へ」の生物（なまもの）、「会議は十分で終わった」の十分（じゅっぷん）を、chibi-tts はせいぶつ・じゅうぶんと読みました
- chibi-tts が強かったのは、難読語・人名・地名です（6 文中 chibi-tts 4 文、ElevenLabs 2 文）。東海林（しょうじ）・続柄（つづきがら）を、ElevenLabs はとうかいし・ぞくがらと読みました
- 数字・日付・電話番号・英単語は、ElevenLabs が全部正しく読みました。chibi-tts が誤ったのは分数の 1/4 だけです
- 読み違えた語は、どちらも文の中でかなに書き換えて渡すと、試した語は全部正しく読みました。読ませる文が前もって決まっているならこれで潰せます。利用者が自由に書いた文を読ませるなら、書き換える語を決めておけないので、文脈で変わる語に強かった ElevenLabs の方が誤りは少なくなると考えます
- chibi-tts は Hugging Face で公開されているモデルを Python で動かしました。ブラウザ向けに小さくした版の読みは測っていません

## 試したこと

読み分けが要る 30 文を作りました。種類は次の 4 つです。

| 種類 | 文の数 | 例 |
|---|---|---|
| 文脈で読みが変わる語 | 15 | 市場（いちば／しじょう）、一日（いちにち／ついたち）、辛い（からい／つらい） |
| 難読語・人名・地名 | 6 | 御手洗・小鳥遊・東海林、日暮里・御徒町、杜撰・市井 |
| 数字・日付・単位 | 6 | 2026年12月20日の午後3時15分、03-1234-5678、全体の1/4 |
| 英単語・略語 | 3 | GitHubにpushして、APIのレスポンス、DBのindex |

それぞれ次の条件で音声にしました。

- chibi-tts: chibi-tts の記事の手順どおり Python で動かし、声は yamato
- ElevenLabs: `eleven_v4`（2026-09-28 公開）。日本語の声 1 つで、言語の指定は `ja`

読みの判定は、両方の音声を同じ音素認識モデル（音声から発音をかなで書き起こすモデル）で書き起こし、各文で決めておいた語の読みを見ました。モデルは [prj-beatrice/japanese-hubert-base-phoneme-ctc-v4](https://huggingface.co/prj-beatrice/japanese-hubert-base-phoneme-ctc-v4) で、chibi-tts の記事が評価に使ったものです。書き起こしと私の耳が食い違った 12 番だけは、耳で判定しました（下の「判定で気をつける点」）。

30 文と道具、生成した音声は [blog-examples](https://github.com/mohhh-ok/blog-examples/tree/main/2026/12-20-chibi-tts-vs-elevenlabs) に置いています。

## 結果

| 種類 | 文の数 | chibi-tts | ElevenLabs v4 |
|---|---|---|---|
| 文脈で読みが変わる語 | 15 | 10 | 13 |
| 難読語・人名・地名 | 6 | 4 | 2 |
| 数字・日付・単位 | 6 | 5 | 6 |
| 英単語・略語 | 3 | 3 | 3 |
| 合計 | 30 | 22 | 24 |

どちらかが読み違えた文は次の 11 文です。

| # | 文 | 正しい読み | chibi-tts | ElevenLabs v4 |
|---|---|---|---|---|
| 06 | 生物は早めに冷蔵庫へ入れてください。 | なまもの | せいぶつ | 正しい |
| 07 | 上手から役者が登場した。 | かみて | じょうず | 正しい |
| 08 | 人気のない夜道は怖い。 | ひとけ | にんき | 正しい |
| 10 | 会議は十分で終わった。 | じゅっぷん | じゅうぶん | 正しい |
| 11 | 辛いカレーを食べて、辛い思い出がよみがえった。 | からい・つらい | 思い出の方も からい | 思い出の方も からい |
| 13 | 床の間に花を飾り、床を拭いた。 | とこのま・ゆか | 正しい | ゆかのま |
| 16 | 御手洗さんと小鳥遊さんが、東海林さんの家へ行った。 | みたらい・たかなし・しょうじ | 正しい | 小鳥遊が崩れる（とたない）、東海林を とうかいし |
| 17 | 秋葉原から日暮里を経て、御徒町へ向かった。 | にっぽり・おかちまち | 御徒町を おかちちまう | 日暮里を ひぐれざと |
| 18 | 雰囲気を相殺しないよう、凡例と続柄を早急に直す。 | つづきがら・さっきゅう | 正しい | ぞくがら・そうきゅう |
| 19 | 漸く彼は徐に口を開いたが、強ち間違いでもなかった。 | ようやく・おもむろに・あながち | じょに・つよち | じょに・つよち（漸くも崩れる） |
| 27 | 全体の1/4が残った。 | よんぶんのいち | さんぶんのよっか | 正しい |

18 番の ぞくがら・そうきゅう は、辞書に本来の読みでない読みとして載っていますが、誤りに数えました。27 番の分数は、chibi-tts の記事でも読めないと書かれているものです。

## 差が出た文の音声

17 番「秋葉原から日暮里を経て、御徒町へ向かった。」は、両方が別の所を読み違えました。

chibi-tts（御徒町を おかちちまう）

<audio controls src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/12-20-chibi-tts-vs-elevenlabs/output/chibi/17.wav"></audio>

ElevenLabs v4（日暮里を ひぐれざと）

<audio controls src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/12-20-chibi-tts-vs-elevenlabs/output/eleven_v4/17.mp3"></audio>

16 番「御手洗さんと小鳥遊さんが、東海林さんの家へ行った。」は、chibi-tts だけが正しく読めました。

chibi-tts

<audio controls src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/12-20-chibi-tts-vs-elevenlabs/output/chibi/16.wav"></audio>

ElevenLabs v4

<audio controls src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/12-20-chibi-tts-vs-elevenlabs/output/eleven_v4/16.mp3"></audio>

06 番「生物は早めに冷蔵庫へ入れてください。」は、ElevenLabs だけが なまもの と読めました。

chibi-tts

<audio controls src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/12-20-chibi-tts-vs-elevenlabs/output/chibi/06.wav"></audio>

ElevenLabs v4

<audio controls src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/12-20-chibi-tts-vs-elevenlabs/output/eleven_v4/06.mp3"></audio>

## 読み違いの直し方

それぞれが読み違えた語を全部、文の中でかなに書き換えて渡し直すと、どちらも書き換えた語は全部正しく読みました。

- chibi-tts: 8 文で誤った語（生物・上手・人気・十分・辛い・御徒町・徐に・強ち・1/4）を、なまもの・かみて・ひとけ・じゅっぷん・つらい・おかちまち・おもむろに・あながち・よんぶんのいち に書き換えた。確かめたのは chibi-yomi の出す読みで、chibi-tts はこの読みどおりに音声にする
- ElevenLabs: 6 文で誤った語（辛い・床の間・小鳥遊・東海林・日暮里・続柄・早急・徐に・強ち）を同じように書き換え、音声を書き起こして確かめた。書き換えなかった 19 番の「漸く」は崩れたまま

chibi-yomi には読みを足す辞書もありますが、足せるのは英字 4 文字以上の英単語と英語の句だけで、漢字の語は足せません（足そうとするとエラーになります）。漢字の読みはかなへの書き換えで直すことになります。

## 使い分け

- 読ませる文が前もって決まっている用途（アプリの決まった文言、商品名）なら、誤る語をかなに書き換えておけば、どちらでも読みの誤りは潰せます。小ささとブラウザで動くことが要るなら chibi-tts が選べます。ただし今回測ったのはブラウザ向けの版ではないので、ブラウザ版でも読みを確かめてください
- 利用者が自由に書いた文を読ませるなら、書き換える語を前もって決められません。文脈で読みが変わる語は 15 文中 chibi-tts 10 文、ElevenLabs 13 文で、差は 3 文と大きくはありませんが、ElevenLabs の方が誤りは少ないと見ています
- 人名・地名はどちらも誤るので、固有名詞の多い文を読ませるなら、どちらを使っても読みを確かめる手間は残ります

## 判定で気をつける点

12 番「角を曲がると、牛の角が見えた。」の chibi-tts は、音素認識では「つど」と書き起こされ、chibi-yomi の出した読みも「ツド」でした。ところが私が聞くと「つの」に聞こえます。chibi-tts の声で「ど」が「の」に近く聞こえるためで、聞こえ方を優先して正しく読めた側に数えています。書き起こしどおりに数えると、chibi-tts は 21 文です。

<audio controls src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/12-20-chibi-tts-vs-elevenlabs/output/chibi/12.wav"></audio>

書き起こしと人の耳がずれることがあるので、ほかの文の判定も音声で確かめてもらえると確実です。今回見たのは読み（どの音を出すか）だけで、声の自然さ・アクセント・速さ・費用は比べていません。
