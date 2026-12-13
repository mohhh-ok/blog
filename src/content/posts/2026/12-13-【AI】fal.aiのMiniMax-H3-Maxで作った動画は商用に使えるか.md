---
title: "【AI】fal.aiのMiniMax H3 Maxで作った動画は商用に使えるか。falの規約とH3のライセンスを読んだ"
pubDate: 2026-12-13
categories: ["AI", "動画"]
tags: []
---

こんにちは、フリーランスエンジニアのmohです。この記事はほとんどAIが書いたものを、私が加筆修正しています。検証不十分な部分もあるかと思いますが、ご容赦ください。ご指摘等ございましたら、Github issueか、Xでお願いいたします。

仕事で、fal.ai の MiniMax H3 Max で作った動画を見本に使いたくなりました。H3 のライセンスには「EU・英国・韓国・米国を除く」という地域の制限があると聞いていたので、fal で作った動画にもそれが及ぶのかを、公式の規約と公開されている情報で調べました。どれも 2026-12-13 に原文を開いて確かめたものです。法律の助言ではなく、規約を読んだ範囲の話として読んでください。

## 結論

fal は、H3 Max で作った動画をクライアントの仕事も含めて商用に使ってよいと、ガイドの FAQ で明言しています。MiniMax の組織のメンバーも、出来上がった動画を米国・EU の人に見せるのに申し込みは要らず、画面に「MiniMax H3」と出す条件も動画には当たらないと答えています。そのうえで MiniMax が必須とするのは、**AI で作った動画だと示すこと**だけです。

出す先で分けると次のとおりです。

- **米国・EU・英国・韓国の外 (日本など) で公開・納品する**: fal の FAQ にもライセンスの文面にも、止める理由は見当たりません。AI で作ったと示しておけば足ります
- **米国・EU・英国・韓国で公開・納品する**: fal の FAQ と MiniMax のメンバーの答えは「使える」側です。ただし、メンバーの答えは重みを自分の PC で動かす人への答えで、fal を名指ししていません。fal の FAQ も地域には触れていません。ライセンスの文面を文字どおりに読むと許可の外に読める点も残ります。法務の確認が要る案件では、問い合わせて確かめるのが確実です

## H3 Max を動かす主体

fal で動くモデルには、fal が自分のサーバーで動かすものと、開発元が動かして fal が中継するもの (fal の画面では「Partner API」と表示) があり、当たる規約が違います。見分け方は前の記事「[fal.aiに送った画像は学習に使われるのか](/blog/posts/2026/11-04-aifalaiに送った画像は学習に使われるか規約とpartner-apiの見分け方/)」に書きました。

同じ方法で H3 Max のモデルのページ (`minimax/h3-max/reference-to-video`) の HTML を見ると、動かしている主体を示す値が `fal` で、Partner API ではありませんでした。H3 Max は fal が自分で動かしているモデルです。モデルのページにも、fal が MiniMax H3 をもとに追加で学習させた版だと書かれています。

> fal's H3 Max is a post-trained variant of MiniMax H3

なお、無印の H3 (`minimax/h3/image-to-video`) は Partner API で、MiniMax が動かしています。こちらは MiniMax の API の規約が当たるので、この記事の話とは分けて考えてください。

## fal のガイドと規約

fal のガイド「[How to use MiniMax H3 Max](https://fal.ai/learn/tools/how-to-use-minimax-h3-max)」(2026-09-02) は、H3 Max を MiniMax と共同で出したモデルだと説明しています。

> MiniMax H3 Max is a video generation model that we at fal post-trained on top of the open-weight MiniMax H3 base model, released jointly with MiniMax and hosted on fal.

同じページの FAQ に、商用に使えるかへの答えがあります。

> Can I use MiniMax H3 Max clips commercially?
>
> Yes. Anything you generate through it may be used in commercial projects, paid campaigns and client work included.
>
> fal's terms of service carry the licensing detail and anything specific to a given model.

有料の広告やクライアントの仕事まで名指しで「使える」としています。細かい条件は fal の規約に書いてある、という建て付けです。モデルのページにも「Commercial use」のタグが付いています。

その [利用規約](https://fal.ai/terms) (Last Updated: September 8, 2026) は、4 節で出力について次のように書いています。

> Due to the nature of the AI Features, Output Content may not be unique across users, and the AI Features may generate different, the same, or similar Output Content for other users.

> Company does not represent, warrant, or covenant that any Output Content will be original, will not infringe rights of any third party (including intellectual property rights), or otherwise entitle Company to any intellectual property rights in any Output Content.

fal は出力に権利を主張しませんが、他の人と同じ・似た動画が出ることもあり、他人の権利を侵さないことも保証しません。商用に使えるのと、出てきた動画が何にも引っかからないのとは別の話で、後者は使う側の責任です。

規約の本文に MiniMax や H3 の名前は出てきません。H3 のライセンスの条件を利用者に課す条文も、地域についての条文も見当たりませんでした。

## MiniMax H3 のライセンス

H3 Max のもとになった重みは、[MiniMax H3 Community License](https://huggingface.co/MiniMaxAI/MiniMax-H3/raw/main/LICENSE) (2026-08-02) で公開されています。商用の許可は Applicable Territory の中に限られ、これは世界から次の 4 地域 (Excluded Territories) を除いた地域です。日本は許可される側に入ります。

> "Excluded Territories" means the European Union, the United Kingdom, the Republic of Korea and the United States of America.

> Solely within the Applicable Territory, we grant you a non-exclusive, non-transferable, royalty-free, limited license to use, reproduce, distribute, ...

読む人に効くのは次の 3 か所です。

1. **出力の地域** (V.4): 重みだけでなく出力 (Outputs) も、4 地域で使う・見せることは許可の外とされています。出力の定義 (I.12) には、API などのネット越しのサービスで作った結果も入ります。
   > You may not use, reproduce, modify, distribute, or display the MiniMax H3 Works or any of their Outputs or results outside the Applicable Territory.
2. **名前の表示** (IV.2): H3 を使う商用の製品・サービスは、画面に「MiniMax H3」と目立つように出す、とあります。
   > You shall prominently display "MiniMax H3" on the user interface of commercial product or service that uses MiniMax H3 or MiniMax H3 Works.
3. **AI 生成の表示** (付属の利用ポリシー Acceptable Use Policy、略して AUP の 12): 公開の場に出すときは、機械で作ったことをはっきり示すことが求められます。

出力の権利については、MiniMax は主張しないと書いています (VI.4)。

> MiniMax claims no rights over the Outputs you generate.

文字どおりに読むと、fal で作った動画を米国や EU の客に納めることも V.4 に引っかかりそうに見えます。ここが心配の出どころです。

## MiniMax の Q&A と返信

MiniMax は同じリポジトリに [Q&A](https://huggingface.co/MiniMaxAI/MiniMax-H3/raw/main/docs/QA-about-License.md) を置いています。地域の制限は重みを配ることへの対応で、MiniMax が自社で動かす API は世界中で使えると説明しています。制限の理由には EU AI Act などの規制と、米国で動画生成の著作権をめぐる訴訟を抱えていることを挙げています。

> API: Globally available with built-in safeguards and responsible-use controls.

この「API」は、MiniMax が自分のサーバーで動かし、安全対策をかけられるものを指しています。fal が自分で動かす H3 Max がここに入るかは書かれていません。

Hugging Face のディスカッション「[Any License Question Ask here!](https://huggingface.co/MiniMaxAI/MiniMax-H3/discussions/12)」では、MiniMax の組織のバッジが付いたアカウントが質問に答えています。オーストラリアの作者が、YouTube で米国・EU・英国・韓国の視聴者にも見せてよいか、申し込みが要るかを聞いたのに対し、[申し込みは要らないと答えています](https://huggingface.co/MiniMaxAI/MiniMax-H3/discussions/12#6a7413ecee5ef393c8b8a83a) (2026-08-06)。

> Does the license let me distribute my H3 outputs into those regions, or do I still need to apply for that?

> Yep, you don't need apply.

表示については、2026-08-18 の[返事](https://huggingface.co/MiniMaxAI/MiniMax-H3/discussions/12#6a8415feea7ce9644f8d1f71)で次のように整理しています。

> Only AUP Item 12 is mandatory for your YouTube / Instagram videos: you need to clearly disclose that content is AI‑generated.

> Section IV.2 (UI branding) applies only to self‑built software / web services, it does not cover finished videos you publish on third‑party platforms, even if the videos are monetized.

> Platform AI disclosure + MiniMax‑H3 credit in caption/description is compliant; in‑video burned‑in text is not required.

> For client‑delivered short ads: you still need AI generation disclosure, but you don't have to print MiniMax‑H3 inside the ad footage, unless you operate your own ad‑generation tool.

AI で作ったことは、投稿先の AI 表示や説明文で示せばよく、動画の中に文字を焼き込む必要はない、という答えです。名前の表示 (IV.2) は、自分で作ったソフトや Web サービスの話で、出来上がった動画には及ばないとしています。

どれも重みを自分の PC で動かす人への答えで、fal を名指しした答えではありません。同じ質問を fal で作った動画について書いたディスカッション (例: [#130](https://huggingface.co/MiniMaxAI/MiniMax-H3/discussions/130)) には、MiniMax の返事がまだありません。

第三者の読み方も割れています。[The Planet Tools](https://theplanettools.ai/blog/minimax-h3-license-excludes-eu-uk-korea-us-faq-says-api-global-august-2026) は、ライセンスの V.4 と Q&A の「API は世界中」が食い違っているとして、法務に持ち込むべき点だと書いています。H3 を自社の API で売っている [Atlas Cloud](https://www.atlascloud.ai/hi/blog/guides/minimax-h3-commercial-use-license) は、API 提供元を通すならライセンスは及ばず、提供元の規約が当たると読んでいます。売る側自身の解釈です。

## fal で作った動画の扱い

fal・MiniMax・第三者のどれも、fal の H3 Max で作った動画に地域の制限が及ぶかを直接は書いていませんでした。穴は 2 つあります。

- fal は商用に使えると明言していますが、地域の制限には触れていません
- MiniMax のメンバーは、動画を 4 地域に出すことを認め、必須は AI 生成の表示だけと答えていますが、fal には触れていません

2 つを合わせると、fal の H3 Max で作った動画を商用に使い、AI で作ったと示しておけば足りる、と読むのが自然です。ただ、両方を一度に確かめた答えはまだありません。

## 使う前にすること

1. 使うモデルが fal の物か Partner API の物かを、モデルのページで見る。H3 Max は fal、無印の H3 は Partner API で、当たる規約が違う
2. 公開・納品する動画には、AI で作ったことを書いておく。投稿の AI 表示や説明文で足りると MiniMax のメンバーは答えている
3. 4 地域で公開・納品する案件で法務の確認が要るなら、fal のサポートに聞くか、MiniMax の[許可の申し込み](https://platform.minimax.io/h3-license)・api@minimax.io に問い合わせる
4. 調べた日付を残す。付属の利用ポリシーは MiniMax が更新できるので、使い続けるなら時々見直す

## 参考

- [fal.ai: MiniMax H3 Max (reference-to-video)](https://fal.ai/models/minimax/h3-max/reference-to-video)
- [fal.ai: How to use MiniMax H3 Max](https://fal.ai/learn/tools/how-to-use-minimax-h3-max)
- [fal.ai Terms of Service](https://fal.ai/terms)
- [MiniMax H3 Community License](https://huggingface.co/MiniMaxAI/MiniMax-H3/raw/main/LICENSE)
- [MiniMax H3: Q&A About License](https://huggingface.co/MiniMaxAI/MiniMax-H3/raw/main/docs/QA-about-License.md)
- [Hugging Face: Any License Question Ask here!](https://huggingface.co/MiniMaxAI/MiniMax-H3/discussions/12)
