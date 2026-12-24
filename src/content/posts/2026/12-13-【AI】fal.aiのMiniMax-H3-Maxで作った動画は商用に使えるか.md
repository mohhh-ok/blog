---
title: "【AI】fal.aiのMiniMax H3 Maxで作った動画は商用に使えるか。falの規約とH3のライセンスを読んだ"
pubDate: 2026-12-13
categories: ["AI", "動画"]
tags: []
---

こんにちは、フリーランスエンジニアのmohです。この記事はほとんどAIが書いたものを、私が加筆修正しています。検証不十分な部分もあるかと思いますが、ご容赦ください。ご指摘等ございましたら、Github issueか、Xでお願いいたします。

仕事で、fal.ai の MiniMax H3 Max で作った動画を見本に使いたくなりました。H3 のライセンスには「EU・英国・韓国・米国を除く」という地域の制限があると聞き、fal で作った動画にも及ぶのかを調べました。fal は商用に使えると明言していますが、地域の制限が及ぶかを直接書いたものは見つかりませんでした。

公式の規約と公開されている情報は、どれも 2026-12-13 に原文を開いて確かめました。法律の助言ではなく、規約を読んだ範囲の話として読んでください。

## 結論

fal の H3 Max で作った動画は、AI で作ったと示しておけば商用に使える、と読むのが自然です。クライアントの仕事も含みます。ただし、注意の度合いは、出す先と、使う製品・サービスの年間の売上で変わります。

- **米国・EU・英国・韓国の外 (日本など) で公開・納品する**: 年間の売上が 2,000 万米ドルを超える製品・サービスでなければ、fal の FAQ にもライセンスの文面にも、止める理由は見当たりません。AI で作ったと示しておけば足ります。超える場合は、ライセンスの IV.1 が MiniMax の事前の書面の許可を求めていて、fal 経由の利用に当たるかは書かれていないので、問い合わせてください
- **米国・EU・英国・韓国で公開・納品する**: fal の FAQ と MiniMax のメンバーの答えは「使える」側です。ただし、ライセンスの文面を文字どおりに読むと、この 4 地域で動画を使う・見せることは許可の外に読める点も残ります。法務の確認が要る案件では、問い合わせるのが確実です

## fal の商用利用の条件

fal は、ガイド「[How to use MiniMax H3 Max](https://fal.ai/learn/tools/how-to-use-minimax-h3-max)」(2026-09-02) の FAQ で、有料の広告やクライアントの仕事にも使えると答えています。モデルのページにも「Commercial use」のタグが付いています。

> Can I use MiniMax H3 Max clips commercially?
>
> Yes. Anything you generate through it may be used in commercial projects, paid campaigns and client work included.
>
> fal's terms of service carry the licensing detail and anything specific to a given model.

細かい条件は fal の規約にある、という書き方です。その[利用規約](https://fal.ai/terms) (Last Updated: September 8, 2026) に、MiniMax や H3 の名前は出てきません。H3 のライセンスの条件を利用者に課す条文も、地域についての条文も見当たりませんでした。

ただし、4 節には出力についての断りがあります。

> Due to the nature of the AI Features, Output Content may not be unique across users, and the AI Features may generate different, the same, or similar Output Content for other users.

> Company does not represent, warrant, or covenant that any Output Content will be original, will not infringe rights of any third party (including intellectual property rights), or otherwise entitle Company to any intellectual property rights in any Output Content.

fal は出力に権利を主張しませんが、他の人と同じ・似た動画が出ることもあり、他人の権利を侵さないことも保証しません。商用に使えても、出てきた動画が他人の権利を侵していないかは、使う側の責任です。

## H3 Max と無印の H3 の違い

ここまでの話が当てはまるのは H3 Max です。無印の H3 とは、動かしている会社も当たる規約も違います。

fal で動くモデルには、fal が自分のサーバーで動かすものと、開発元が動かして fal が中継するものがあります。後者は fal の画面で「Partner API」と表示されます。

- **H3 Max** (`minimax/h3-max/reference-to-video`): fal が動かしています。モデルのページの HTML で、動かしている主体を示す値が `fal` でした
- **無印の H3** (`minimax/h3/image-to-video`): Partner API で、MiniMax が動かしています。MiniMax の API の規約が当たるので、この記事の話とは分けて考えてください

見分け方は、前の記事「[fal.aiに送った画像は学習に使われるのか](/blog/posts/2026/11-04-aifalaiに送った画像は学習に使われるか規約とpartner-apiの見分け方/)」に書きました。

H3 Max は、公開されている MiniMax H3 に fal が追加で学習させた版です。モデルのページとガイドに、それぞれ次のようにあります。

> fal's H3 Max is a post-trained variant of MiniMax H3

> MiniMax H3 Max is a video generation model that we at fal post-trained on top of the open-weight MiniMax H3 base model, released jointly with MiniMax and hosted on fal.

もとが MiniMax H3 なので、そのライセンスの制限が気になってきます。

## ライセンスの地域の制限

もとの H3 は、モデルの本体のデータ (重み) が [MiniMax H3 Community License](https://huggingface.co/MiniMaxAI/MiniMax-H3/raw/main/LICENSE) (2026-08-02) で公開されています。商用の許可は「Applicable Territory」の中に限られます。これは、世界から次の 4 地域を除いた地域です。日本は許可される側に入ります。

> "Excluded Territories" means the European Union, the United Kingdom, the Republic of Korea and the United States of America.

> Solely within the Applicable Territory, we grant you a non-exclusive, non-transferable, royalty-free, limited license to use, reproduce, distribute, ...

制限は重みだけでなく、出力 (Outputs) にも及びます。V.4 は、4 地域で出力を使う・見せることを許可の外としています。

> You may not use, reproduce, modify, distribute, or display the MiniMax H3 Works or any of their Outputs or results outside the Applicable Territory.

出力の定義 (I.12) には、API などのネット越しのサービスで作った結果も入ります。文字どおりに読むと、fal で作った動画を米国や EU の客に納めることも引っかかりそうに見えます。

なお、出力の権利については、MiniMax は主張しないと書いています (VI.4)。

> MiniMax claims no rights over the Outputs you generate.

## 4 地域での公開についての MiniMax の答え

MiniMax のメンバーは、動画を 4 地域の人に見せるのに、MiniMax へ許可を申し込む必要はないと答えています。ただし、重みを自分の PC で動かす人への答えで、fal を名指ししていません。

答えがあるのは、Hugging Face のディスカッション「[Any License Question Ask here!](https://huggingface.co/MiniMaxAI/MiniMax-H3/discussions/12)」です。オーストラリアの作者が、YouTube で 4 地域の視聴者にも見せてよいか、申し込みが要るかを聞きました。これに対し、MiniMax の組織のバッジが付いたアカウントが、[申し込みは要らないと答えています](https://huggingface.co/MiniMaxAI/MiniMax-H3/discussions/12#6a7413ecee5ef393c8b8a83a) (2026-08-06)。次の引用は、1 つ目が作者の質問、2 つ目がその返事です。

> Does the license let me distribute my H3 outputs into those regions, or do I still need to apply for that?

> Yep, you don't need apply.

MiniMax は同じリポジトリの [Q&A](https://huggingface.co/MiniMaxAI/MiniMax-H3/raw/main/docs/QA-about-License.md) でも、地域の制限は重みを配ることへの対応だと説明しています。理由に挙げているのは、EU AI Act などの規制と、米国で動画生成の著作権をめぐる訴訟を抱えていることです。自社で動かす API は世界中で使えるとしています。

> API: Globally available with built-in safeguards and responsible-use controls.

この「API」は、MiniMax が自分のサーバーで動かし、安全対策をかけられるものを指しています。fal が動かす H3 Max がここに入るかは書かれていません。

## 動画に要る表示

MiniMax のメンバーの答えでは、動画に必須なのは AI で作ったと示すことだけです。「MiniMax H3」という名前を動画に入れる必要はありません。

ライセンス側には、表示の決まりが 2 つあります。

- **AI 生成の表示**: 付属の利用ポリシー (Acceptable Use Policy、略して AUP) の 12 は、公開の場に出すとき、機械で作ったことをはっきり示すよう求めています
- **名前の表示** (IV.2): H3 を使う商用の製品・サービスは、画面に「MiniMax H3」と目立つように出す、とあります

> You shall prominently display "MiniMax H3" on the user interface of commercial product or service that uses MiniMax H3 or MiniMax H3 Works.

この 2 つを、メンバーは 2026-08-18 の[返事](https://huggingface.co/MiniMaxAI/MiniMax-H3/discussions/12#6a8415feea7ce9644f8d1f71)で次のように整理しています。

> Only AUP Item 12 is mandatory for your YouTube / Instagram videos: you need to clearly disclose that content is AI‑generated.

AI で作ったことは、投稿先の AI 表示や説明文で示せばよく、動画の中に文字を焼き込む必要はないとしています。名前の表示は、自分で作ったソフトや Web サービスの話で、出来上がった動画には及ばないとしています。クライアントに納める広告の動画も、同じ扱いだと答えています。

これも、重みを自分の PC で動かす人への答えです。

## 確かめられなかった点

fal・MiniMax・第三者のどれも、fal の H3 Max で作った動画に地域の制限が及ぶかを直接は書いていませんでした。

- fal は商用に使えると明言していますが、地域の制限には触れていません
- MiniMax のメンバーは 4 地域に出すのに申し込みは要らないと答えていますが、fal には触れていません

fal で作った動画について同じ質問をしたディスカッション (例: [#130](https://huggingface.co/MiniMaxAI/MiniMax-H3/discussions/130)) には、MiniMax の返事がまだありません。

第三者の読み方も割れています。

- [The Planet Tools](https://theplanettools.ai/blog/minimax-h3-license-excludes-eu-uk-korea-us-faq-says-api-global-august-2026) は、ライセンスの V.4 と Q&A の「API は世界中」が食い違っているとして、法務に持ち込むべき点だと書いています
- [Atlas Cloud](https://www.atlascloud.ai/hi/blog/guides/minimax-h3-commercial-use-license) は、API 提供元を通すならライセンスは及ばず、提供元の規約が当たると読んでいます。H3 を自社の API で売る側の解釈です

4 地域に出す案件で確かな答えが要るなら、公開されている情報だけでは足りません。

## 使う前にすること

1. 使うモデルが fal の物か Partner API の物かを、モデルのページで見る。H3 Max は fal、無印の H3 は Partner API
2. 公開・納品する動画には、AI で作ったことを投稿の AI 表示や説明文で示す
3. 4 地域で公開・納品する案件で法務の確認が要るなら、fal のサポートに聞くか、MiniMax の[許可の申し込み](https://platform.minimax.io/h3-license)・api@minimax.io に問い合わせる
4. 年間の売上が 2,000 万米ドルを超える製品・サービスなら、問い合わせる。ライセンスの IV.1 が MiniMax の事前の書面の許可を求めていて、fal 経由の利用に当たるかは書かれていない
5. 調べた日付を残す。付属の利用ポリシーは MiniMax が更新できるので、使い続けるなら時々見直す

## 参考

- [fal.ai: MiniMax H3 Max (reference-to-video)](https://fal.ai/models/minimax/h3-max/reference-to-video)
- [fal.ai: How to use MiniMax H3 Max](https://fal.ai/learn/tools/how-to-use-minimax-h3-max)
- [fal.ai Terms of Service](https://fal.ai/terms)
- [MiniMax H3 Community License](https://huggingface.co/MiniMaxAI/MiniMax-H3/raw/main/LICENSE)
- [MiniMax H3: Q&A About License](https://huggingface.co/MiniMaxAI/MiniMax-H3/raw/main/docs/QA-about-License.md)
- [Hugging Face: Any License Question Ask here!](https://huggingface.co/MiniMaxAI/MiniMax-H3/discussions/12)
