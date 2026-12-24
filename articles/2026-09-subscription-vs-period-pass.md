---
title: "サブスクの「登録即キャンセル」が常識になった今、期間パスに置き換えると何が変わるか"
emoji: "🎫"
type: "idea"
topics: ["サブスクリプション", "課金", "stripe", "個人開発", "iap"]
published: true
---

個人開発のサービスに月額サブスクを付ける前に、自動更新しない「30 日パス」「7 日パス」に置き換えると何が変わるかを AI に調べてもらいました。期間パスは初回に買ってもらいやすくなる代わりに、長期の売上は月額より下がる可能性があります。実装は、自前サーバーがあれば期間パスの方が軽く、無ければ自動更新の方が軽くなります。

語学アプリ寄りの内容になっているので、適宜読み替えていただけましたら幸いです。

## 結論

- **登録即キャンセル**: もう裏技ではありません。日本の解説記事が普通に勧めていて、事業者側の実測でもトライアル解約の半分以上が初日に起きています
- **解約の手間で引き止める方法**: 法律があるので使えません。自動更新を売るなら「入るのと同じ簡単さで抜けられる」が前提です
- **売上**: 期間パスは実際の使われ方に商品を合わせるだけなので、初回の購入ハードルは下がります。ただし更新のたびに買い直す手間が入り、長期の売上は月額より下がる可能性があります
- **自前サーバーで有効期限を持つ場合の実装**: 期間パスの方がはるかに軽いです。サービス内で使うポイントを、一回払いのたびに有効期限付きで付与するだけで済みます
- **サーバーを持たない場合の実装**: 期間パスの方が面倒です。ストア課金の管理サービス RevenueCat に任せていても、自動更新しない商品の有効期限は誰も管理してくれません

## 即キャンセルの広がり

自分のサービスにサブスクを付けると、ある割合のユーザーは最初から「期間パス」として使うつもりで入ってきます。

日本語で「サブスク 解約 いつまで使える」と検索すると、上位の記事がそろって「登録した瞬間に解約予約をしてしまうのが一番賢い」と勧めています（[BCN＋R](https://www.bcnretail.com/market/detail/stk20260824_654178.html)、[LomWorks](https://lomworks.com/blog/subscription-cancellation-guide-2026)）。X では「バーチャルカードで決済して、年に一度カード番号を作り直して全部リセットする」というさらに踏み込んだやり方まで流れています（[さとり on X](https://x.com/satori_sz9/status/2005913397884510497)）。

海外も同じです。Substack の記事のコメント欄では「登録した直後にキャンセルする。期間は決まっているから最後まで使える」という投稿に「私もやってる」と返事が付いています。例外として「Adobe のように初 14 日以内のキャンセルは即終了＋返金になる型もある」という注意も添えられていました（[shiragill.substack.com](https://shiragill.substack.com/p/its-time-to-cancel-the-subscriptions/comments)）。

## 解約と更新の実測

RevenueCat の 2026 年版レポート（[本編](https://www.revenuecat.com/state-of-subscription-apps)、[要約](https://www.revenuecat.com/blog/growth/subscription-app-trends-benchmarks-2026)、[9to5Mac の記事](https://9to5mac.com/2026/05/27/new-report-shows-annual-app-subscribers-rarely-return-after-they-cancel/)）に、この行動が数字で出ています。

| 指標 | 値 |
|---|---|
| トライアル解約のうち初日（Day 0）に起きる割合 | 55% |
| 3 日トライアルの解約が初日〜翌日（Day 0〜1）に起きる割合 | 84% |
| 年額プランの解約のうち初月に起きる割合 | 35% |
| 初回更新率（年額 / 月額 / 週額） | 83.4% / 41.7% / 約 20% |
| 解約後に戻ってくる割合（年額 / 月額） | 5% / 20% |

レポート自身が、ペイウォールを抜けて中身を確かめ、すぐ解約するこの行動を、衝動買いと同じものとして扱っています。ペイウォールは、課金しないと先へ進めない画面のことです。

月額サブスクの半分以上は、1 回目の更新で消えます。「継続課金だから安定収入」という前提は、少なくとも個人開発の規模では成り立ちにくくなっています。

## 解約に関する法律

解約を面倒にして防ぐことはできません。米国では FTC（連邦取引委員会）の click-to-cancel ルールとカリフォルニア州の自動更新法、英国では DMCC 法が「登録と同じ簡単さで解約できること」を求めています。Apple も、解約への導線を設けるよう求める側に回っています（[Appbot](https://appbot.co/blog/auto-renewal-laws-app-devs-subscription-compliance/)、[Apple Developer Forums](https://developer.apple.com/forums/thread/760580)）。

自動更新を売る以上、「解約しにくさ」を収益の柱にはできません。残るのは「更新したくなる中身」か、「そもそも自動更新しない商品」のどちらかです。

## 売上の変化

長期の売上は、月額より下がる可能性が高いです。期間パスは、更新のたびにユーザーが自分で買い直す商品だからです。週額サブスクの初回更新率が約 20% なので、7 日パスの再購入率もそのあたりが出発点になります。

ただし、影響は層によって違います。

- **即キャンセルする層**: もともと更新しないので、失うものがありません。初回の購入ハードルが下がる分だけ得です
- **解約を忘れて払い続けてくれる層**: この層の売上を失います

選ぶ基準は、解約を忘れている層の売上を収益の柱にしたいかどうかです。私は頼らない方を選びます。法規制があり、この層の売上は今後細る一方だからです。

## 期間パスの需要

期間パスはユーザーの不満には合っていますが、売れるという実測は見つかりませんでした。

米英の消費者調査（Bango、2026 年 3 月）では、43% が「月額課金は使っていない時間にも払っている」と感じています。16% が使った分だけの課金を望み、31% は「単体のサブスクにはもう新規で入らない」と答えています（[The Desk](https://thedesk.net/2026/03/bango-subscription-consumer-price-fatigue-survey-bundles/)、[Nasdaq](https://www.nasdaq.com/press-release/subscription-squeeze:-two-thirds-of-americans-cant-pay-any-more-for-subscription)）。

日本では同じ不満が「買い切り」という言葉で出ています。買い切り型のアプリを勧める記事や、買い切りで使えるサブスク管理アプリを支持する記事が並びます（[LomWorks](https://lomworks.com/blog/subscription-vs-one-time-purchase)、[Subby](https://subby.online/ja/guides/subscription-tracker-one-time-purchase.html)）。

一方で、期間パスそのものの口コミや、自動更新しないパスを主軸にした語学アプリの事例は見つかりません。教育カテゴリは年額プランが 6 割前後を占め、長く契約する人が多い分野です（[RevenueCat Education](https://www.revenuecat.com/state-of-subscription-apps-2026-education)）。

期間パスを出すなら「合っているはず」で決めず、再購入率を自分で測る前提で始めるのがよさそうです。

## 実装の手間

どちらが軽いかは、構成で分かれます。

- **自前サーバーにユーザーごとの記録がある**: 期間パスの方が軽い
- **アプリだけで RevenueCat に全部任せている**: 自動更新の方が軽い。期間パスを出すなら、期限管理を自分で背負う分の工数を見ておく

### 自前サーバーがある場合

差は、自動更新に伴う契約状態の同期を書くかどうかです。

サブスクで書くもの:

- 更新のたびに届く決済の通知（決済サービスの Stripe なら `invoice.paid`）を受け取り、初回か更新かを判定して期間分のポイントを付与する
- 契約の更新・解約の通知を受け取り、自分の DB に控えた契約状態と同期する
- 更新の通知が決済完了の通知より先に届いたら、後で同じ通知を再送してもらい、処理し直す設計
- 解約導線（Stripe のカスタマーポータル等）と、返金時に「解約してから返金」する二段の処理

期間パスで書くもの:

- 一回払いの決済（Stripe なら checkout の `mode=payment`）
- 決済完了の通知を受け取り、「今から 30 日で失効するポイント」を付与する

既にポイントを一回払いのパックで売っているなら、失効日数を変えた商品を 1 つ足すだけです。ポイントを「失効が近い順に減らす」形で持っていれば、ポイントを使う処理も変えずに済みます。

決済とポイント付与のほかに、期間パスで要るのは次の 2 点です。

- 有料機能の解放をプランで判定しているなら、「有効なパスがある期間は有料プラン扱い」という判定を 1 か所足す
- 「残り何日か」を画面に出す。サブスクなら更新日で済んでいた情報です

ストア課金でも同じです。Apple の non-renewing subscription（自動更新しない期間制の商品）は更新通知が無く、購入 1 回につき 1 回付与するだけです。自動更新型への後からの変換はできないので、別商品として最初から決めておく必要があります（[RevenueCat Community](https://community.revenuecat.com/general-questions-7/ios-from-non-renewing-subscription-to-auto-renewable-subscription-premium-vesion-824)）。

### 自前サーバーが無い場合

期間パスは楽ではありません。Apple が non-renewing subscription の有効期限を持たないからです。Apple から届くのは購入日だけで、期限は開発者が決めて自分で管理します。

RevenueCat では、有料機能を使える権利を「エンタイトルメント」として管理します。スタッフの回答も「有効期限を Apple から受け取れないので、エンタイトルメントに紐づけると恒久的なエンタイトルメントとして扱ってしまう。購入日を取って自分で判定してほしい」と書いています（[RevenueCat Community](https://community.revenuecat.com/tips-discussion-56/implementing-non-renewable-purchase-managing-entitlements-652)、[同](https://community.revenuecat.com/general-questions-7/how-to-handle-duration-of-non-renewing-subscription-4200)）。

そのため、次のどれかを自分で書くことになります。

- RevenueCat の CustomerInfo（ユーザーの購入情報）から購入日を取り、端末側で「購入日＋30 日」を毎回計算して判定する
- 期限を iCloud のキーバリューやキーチェーンに置いて、機種変更でも引き継げるようにする
- 結局サーバーを立てて期限を持つ

自動更新型なら、この全部を Apple と RevenueCat がやってくれます。更新も失効もエンタイトルメントに反映されるので、アプリは「有効か」を聞くだけで済みます。

## 個人開発での進め方

1. サブスクを付ける前に、「ユーザーの半分は期間パスとして使う」前提で商品を見直す
2. 最初は期間パス（30 日）と一回払いのポイントパックの 2 本で出す。実装は一回払いの処理 1 本で済む（自前サーバーがある場合）
3. 自動更新を出すなら、解約の簡単さは法律で決まっているので、更新したくなる中身に投資する
4. 期間パスの再購入率を測ってから、自動更新型を足すか決める。逆順（サブスクを先に出して後から消す）は既存契約の扱いが絡んで高くつく

## 参考

- [State of Subscription Apps 2026 – RevenueCat](https://www.revenuecat.com/state-of-subscription-apps)
- [State of Subscription Apps 2026 Education – RevenueCat](https://www.revenuecat.com/state-of-subscription-apps-2026-education)
- [New report shows annual app subscribers rarely return after they cancel – 9to5Mac](https://9to5mac.com/2026/05/27/new-report-shows-annual-app-subscribers-rarely-return-after-they-cancel/)
- [Bango: Consumers feel fatigue from unused subscriptions – The Desk](https://thedesk.net/2026/03/bango-subscription-consumer-price-fatigue-survey-bundles/)
- [Auto-Renewal Laws: What App Developers Need to Know – Appbot](https://appbot.co/blog/auto-renewal-laws-app-devs-subscription-compliance/)
- [サブスクはアプリ削除だけでは解約できない – BCN＋R](https://www.bcnretail.com/market/detail/stk20260824_654178.html)
