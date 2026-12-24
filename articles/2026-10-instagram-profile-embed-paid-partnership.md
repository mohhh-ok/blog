---
title: "Instagram のプロフィール埋め込みが、タイアップ投稿があると空になる"
emoji: "🫥"
type: "tech"
topics: ["instagram", "embed", "javascript", "meta"]
published: true
---

Instagram のプロフィール埋め込みで、中身が表示されず、細い線だけになることがあります。調べると、最新 6 投稿の中にタイアップ投稿（「ブランドコンテンツ」「Paid partnership」のラベルが付いた投稿）があるときに、Instagram 側のスクリプトがエラーで止まっていました。埋め込む側のページの作りは関係ありません。

## 結論

- **空になる条件**: 最新 6 投稿にタイアップ投稿が 1 件でもあること。この状態のアカウントは、プロフィール埋め込みでは表示できません
- **影響しないもの**: 単体の投稿・リールの埋め込み（`/p/...` `/reel/...`）は、タイアップ投稿そのものでも表示されます
- **手を打つなら**: 投稿の埋め込みを並べる、または Instagram Graph API（投稿の一覧などを取得できる公式の API）で自前に描く。どちらもタイアップ投稿の有無に左右されません

確認日は 2026 年 10 月 3 日です。Instagram 側が直せば状況は変わります。

## 症状の見分け方

まず、埋め込みの iframe の URL（`https://www.instagram.com/{username}/embed/`）を単体でブラウザで開いてみてください。「Instagram」の文字しか出なければ、この記事の件に当たっている可能性が高いです。埋め込む側の CSS や読み込み順は、ここで原因から外せます。

ページ上では、高さ 2px の線だけが残ります。プロフィール URL を `blockquote` と embed.js（Instagram の埋め込み用スクリプト）で埋め込むと、iframe は作られますが、中身の高さが 0 になります。embed.js は中身の高さに合わせて iframe を伸ばすので、0 だと伸びません。

![同じページに nasa と natgeo のプロフィールを埋め込んだところ。natgeo は線だけになる](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/10-03-instagram-profile-embed-compare.webp)

コンソールには次のエラーが出ます。

```
ErrorUtils caught an error:
Cannot read properties of undefined (reading 'id')
```

## 似ている別の症状

oEmbed API（URL から埋め込み用の HTML を取得する API）がプロフィール URL を「Invalid URL」（HTTP 400、subcode 2207047）で拒む話は、原因が違います（[Spotlight の記事](https://spotlightwp.com/instagram-embed-wordpress/)、[GitHub の issue](https://github.com/akoukovistas/xperience-community-meta-embeds/issues/8)）。

そちらは API を呼んだ段階で弾かれます。この記事の件は API を使わず、iframe の中でスクリプトが止まっています。API のエラーが出ていないのに空になっているなら、こちらの件を疑ってください。

## 対処

効く順に並べます。

1. **投稿の埋め込みを並べる。** 単体の投稿埋め込みはタイアップ投稿でも表示されるので、見せたい投稿の URL を個別に埋め込みます。最新投稿に自動で追従しない点は手間です
2. **Instagram Graph API で自前に描く。** 投稿の一覧を API で取ってきて、自分のページで格子状に並べます。自分が管理するアカウントでないと使えず、アクセストークンの更新も必要です
3. **Meta に報告する。** 直るのを待つ方法です。直る時期は分かりません

タイアップのラベルを外せば表示される可能性はありますが、試していません。外せたとしても、次のタイアップ投稿でまた空になるので、対処にはならないと考えています。

プロフィール埋め込みは、埋め込んだアカウントがタイアップ投稿をした時点で、知らないうちに空になります。置いたまま放っておく運用なら、上の 1 か 2 に切り替えておくのが安全です。

## 空になる条件

表示されるアカウントと空になるアカウントを並べると、違いはタイアップ投稿の有無だけでした。

| アカウント | 最新 6 投稿のタイアップ投稿 | プロフィール埋め込み |
|---|---|---|
| natgeo | 1 件（@rolex） | 空（高さ 2px） |
| nasa | 0 件 | 表示（高さ 558px） |
| visitjapanjp | 0 件 | 表示（高さ 558px） |

位置情報の有無、投稿の種類（画像・カルーセル・リール）、共同投稿者の有無は、表示できるかどうかと対応していませんでした。埋め込みたいアカウントで見るのは、最新 6 投稿のタイアップのラベルです。

natgeo の @rolex とのタイアップ投稿も、単体で埋め込むと普通に表示されます。止まるのは、プロフィール埋め込みで投稿を格子状に並べる処理だけです。

## 原因

Instagram が届けるデータの形と、Instagram のスクリプトの前提が食い違っています。埋め込む側で直せる箇所はありません。

プロフィール埋め込みのページには、最新投稿のデータが JSON で入っています。タイアップ投稿には `is_paid_partnership: true` と、スポンサーの情報が付きます。実際に届いているスポンサー情報はこの形です（プロフィール画像の URL などは省略）。

```json
"edge_media_to_sponsor_user": {
  "edges": [
    { "node": { "id": "1165531538", "username": "rolex", "is_verified": true } }
  ]
}
```

一方、スクリプトは `node.sponsor.id` を読みます。届くデータの `node` の下には `sponsor` が無いので、`undefined` の `id` を読んでエラーになり、投稿の一覧の描画ごと止まります。

エラーの呼び出し履歴（スタックトレース）でも、投稿データを変換する処理（`getPostFromGraphMediaInterface`）からスポンサー情報の変換に入ったところで止まっていました。

## 公式の対応範囲

仕様ではなく、Instagram 側の不具合として扱ってよいと考えています。Meta の [oEmbed のドキュメント](https://developers.facebook.com/docs/instagram-platform/oembed) は、対応する URL に「Profiles: https://www.instagram.com/{username}」を挙げています。対象外として書かれているのは次の 2 つだけで、タイアップ投稿があると表示できないという記述はありません。

> Posts on private, inactive, and age-restricted Instagram accounts are not supported.
> Accounts that have disabled Embeds are not supported.

対象外なのは、非公開・休止中・年齢制限付きのアカウントの投稿と、埋め込みを無効にしたアカウントです。

ネットでも探しましたが、同じ症状の報告は見つかりませんでした。エラーが起きている関数の名前 `polarisGetSponsorFromGraphSponsorTag` や、データの項目名 `edge_media_to_sponsor_user` で検索しても一致はゼロです。いつから起きているのか、Meta が把握しているのかは分かっていません。
