---
title: "【AI】約10MBの日本語TTS chibi-tts と ElevenLabs v4 に読み分けが要る30文を読ませると、正しく読めたのは chibi-tts 22文、ElevenLabs 24文"
pubDate: 2026-12-20
categories: ["AI"]
tags: []
---

こんにちは、フリーランスエンジニアのmohです。この記事はほとんどAIが書いたものを、私が加筆修正しています。検証不十分な部分もあるかと思いますが、ご容赦ください。ご指摘等ございましたら、Github issueか、Xでお願いいたします。

小さな日本語音声合成 chibi-tts と、ElevenLabs の `eleven_v4` に、読み分けが要る同じ30文を読ませました。chibi-tts は Python で動かしたもので、約10MBのブラウザ向けの版ではありません。正しく読めたのは、chibi-tts が22文、ElevenLabs が24文です。読み違えた語は、かなに書き換えて渡すと、試した語はどちらも全部正しい読みになりました。

## 結論

- **全体の差は小さい**: 30文を1回ずつ読ませた結果です。2文の差は、文の選び方で入れ替わる程度と見てください
- **文脈で読みが変わる語は ElevenLabs が強い**: 15文中、chibi-tts は10文、ElevenLabs は13文でした
- **難読語・人名・地名は chibi-tts が強い**: 6文中、chibi-tts は4文、ElevenLabs は2文でした。どちらも誤るので、読みの確認は要ります
- **数字・日付・電話番号・英単語はほぼ読める**: ElevenLabs は全部正しく、chibi-tts が誤ったのは分数の 1/4 だけです
- **読ませる文が決まっているなら、どちらでも手を打てる**: 誤る語をかなに書き換えれば済みます
- **利用者が自由に書いた文なら、ElevenLabs の方が誤りは少ないと考えます**: 書き換える語を前もって決めておけないためです

chibi-tts は、Hugging Face で公開されているモデルを Python で動かしました。ブラウザ向けに小さくした版の読みは測っていません。

## 種類ごとの結果

正しく読めた文の数は、種類ごとに次のとおりです。固有名詞の多い文は、どちらを使っても読みの確認が要ります。

| 種類 | 文の数 | 例 | chibi-tts | ElevenLabs v4 |
|---|---|---|---|---|
| 文脈で読みが変わる語 | 15 | 市場（いちば／しじょう）、一日（いちにち／ついたち）、辛い（からい／つらい） | 10 | 13 |
| 難読語・人名・地名 | 6 | 御手洗・小鳥遊・東海林、日暮里・御徒町、杜撰・市井 | 4 | 2 |
| 数字・日付・単位 | 6 | 2026年12月20日の午後3時15分、03-1234-5678、全体の1/4 | 5 | 6 |
| 英単語・略語 | 3 | GitHubにpushして、APIのレスポンス、DBのindex | 3 | 3 |
| 合計 | 30 | | 22 | 24 |

## 読み違えた文

どちらかが読み違えたのは、次の11文です。読ませたい文に似た語があれば、かなへの書き換えを考えてください。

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

18番の ぞくがら・そうきゅう は、辞書に本来の読みでない読みとして載っていますが、誤りに数えました。27番の分数は、chibi-tts を公開した記事「[chibi-tts と chibi-yomi](https://nyosegawa.com/posts/chibi-tts-and-chibi-yomi/)」でも、読めないと書かれています。

## 差が出た文の音声

06番「生物は早めに冷蔵庫へ入れてください。」は、ElevenLabs だけが なまもの と読めました。

chibi-tts

<audio controls src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/12-20-chibi-tts-vs-elevenlabs/output/chibi/06.wav"></audio>

ElevenLabs v4

<audio controls src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/12-20-chibi-tts-vs-elevenlabs/output/eleven_v4/06.mp3"></audio>

16番「御手洗さんと小鳥遊さんが、東海林さんの家へ行った。」は、chibi-tts だけが正しく読めました。

chibi-tts

<audio controls src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/12-20-chibi-tts-vs-elevenlabs/output/chibi/16.wav"></audio>

ElevenLabs v4

<audio controls src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/12-20-chibi-tts-vs-elevenlabs/output/eleven_v4/16.mp3"></audio>

17番「秋葉原から日暮里を経て、御徒町へ向かった。」は、両方が別の所を読み違えました。

chibi-tts（御徒町を おかちちまう）

<audio controls src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/12-20-chibi-tts-vs-elevenlabs/output/chibi/17.wav"></audio>

ElevenLabs v4（日暮里を ひぐれざと）

<audio controls src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/12-20-chibi-tts-vs-elevenlabs/output/eleven_v4/17.mp3"></audio>

## 読み違いの直し方

読み違える語は、文の中でかなに書き換えて渡します。chibi-tts も ElevenLabs も、書き換えた語は全部正しく読みました。

- **chibi-tts**: 8文で誤った語（生物・上手・人気・十分・辛い・御徒町・徐に・強ち・1/4）を、なまもの・かみて・ひとけ・じゅっぷん・つらい・おかちまち・おもむろに・あながち・よんぶんのいち に書き換えました。確かめたのは、読みとアクセントを決める chibi-yomi が出す読みです。chibi-tts はこの読みどおりに音声にします
- **ElevenLabs**: 6文で誤った語（辛い・床の間・小鳥遊・東海林・日暮里・続柄・早急・徐に・強ち）を同じように書き換え、音声を書き起こして確かめました。書き換えなかった19番の「漸く」は崩れたままです

chibi-yomi には読みを足す辞書もありますが、漢字の語は足せません。足せるのは英字4文字以上の英単語と英語の句だけで、漢字の語を足そうとするとエラーになります。漢字の読みは、かなへの書き換えで直すことになります。

## 使い分け

- **決まった文を読ませる**（アプリの決まった文言、商品名）: 誤る語をかなに書き換えておけば、どちらも使えます。小ささとブラウザで動くことが要るなら、chibi-tts が選べます。ただしブラウザ向けの版は測っていないので、その版でも読みを確かめてください
- **利用者が自由に書いた文を読ませる**: 文脈で変わる語に強かった ElevenLabs の方が、誤りは少ないと見ています。ただし差は15文中3文で、大きくはありません
- **固有名詞の多い文を読ませる**: どちらも誤るので、読みを確かめる手間は残ります

## 試した条件

- **chibi-tts**: [chibi-tts と chibi-yomi](https://nyosegawa.com/posts/chibi-tts-and-chibi-yomi/) の記事の手順どおり Python で動かし、声は yamato にしました。約10MBは、読みを決める chibi-yomi と音声にする chibi-tts を合わせた、ブラウザ向けの版の大きさです
- **ElevenLabs**: 2026-09-28 公開の `eleven_v4` を使いました。日本語の声1つで、言語の指定は `ja` です

読みは、両方の音声を同じ音素認識モデル（音声から発音をかなで書き起こすモデル）で書き起こし、各文で決めておいた語を見て判定しました。使ったのは、chibi-tts の記事が評価に使った [prj-beatrice/japanese-hubert-base-phoneme-ctc-v4](https://huggingface.co/prj-beatrice/japanese-hubert-base-phoneme-ctc-v4) です。

30文と道具、生成した音声は [blog-examples](https://github.com/mohhh-ok/blog-examples/tree/main/2026/12-20-chibi-tts-vs-elevenlabs) に置いています。

## 判定で気をつける点

書き起こしと私の耳が食い違った12番だけは、耳で判定しました。書き起こしどおりに数えると、chibi-tts は21文です。

12番「角を曲がると、牛の角が見えた。」の chibi-tts は、「つど」と書き起こされました。chibi-yomi の出した読みも「ツド」です。ところが私が聞くと「つの」に聞こえます。chibi-tts の声で「ど」が「の」に近く聞こえるためで、聞こえ方を優先して正しく読めた側に数えました。

<audio controls src="https://raw.githubusercontent.com/mohhh-ok/blog-examples/main/2026/12-20-chibi-tts-vs-elevenlabs/output/chibi/12.wav"></audio>

書き起こしと人の耳はずれることがあるので、ほかの文の判定も音声で確かめてもらえると確実です。今回見たのは読み（どの音を出すか）だけです。声の自然さ・アクセント・速さ・費用は比べていません。
