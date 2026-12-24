---
title: "【Google Cloud】Gemini APIのBANがプロジェクトを巻き込む危険性"
pubDate: 2026-09-16
categories: ["Google Cloud", "AI"]
---

こんにちは、フリーランスエンジニアのmohです。この記事はほとんどAIが書いたものを、私が加筆修正しています。検証不十分な部分もあるかと思いますが、ご容赦ください。ご指摘等ございましたら、Github issueか、Xでお願いいたします。

Geminiの利用や漫画原稿のアップロードで、GoogleアカウントごとBANされた話を見つけました。自分のサービスも止まり得るのかを、サービス提供者側の視点でAIに調査してもらいました。Geminiの呼び出しを別プロジェクトに分ければ本体を守れる場合がありますが、アカウント単位の停止までは防げません。

見つけたのは次の2つです。誰にとっても他人ごとではありません。機械検出の誤検知で同じ目に遭う可能性があり、サービス提供者なら、利用者側の粗相でも同じことが起こり得ます。

GeminiでチャHしてたらアカウントBANされた\
https://anond.hatelabo.jp/20251211104855

マンガ原稿をクラウドに上げただけでGoogleアカウントBAN　Gmailも道連れ……日本では合法なのになぜ？\
https://www.itmedia.co.jp/news/article/2609/16/2000001527/

## 結論

自分のサービスが Gemini を呼んでいて、ユーザーの入力をそのまま流しているなら、心配は当たっています。

怖がるべき場所は次の 2 つです。

- **アカウント単位の停止**: Google Cloud アカウントや Google アカウント全体が止まると、別プロジェクトに分けていても、所有者が同じなら一緒に止まります
- **ユーザーの違反**: そのユーザーだけを切る仕組みは Gemini にありません。流す前に自分でフィルタするしかありません

手を打てば済む場所は次の 3 つです。

- **API キーの漏洩**: 確認できた 11 件のうち 2 件は、ユーザーの粗相ではなく、これがきっかけでした。約 2 ドルの不正利用で本番プロジェクトが止まった例があります
- **プロジェクト単位と請求先単位の停止**: Gemini の呼び出しを、請求先も分けた別プロジェクトに隔離すれば、本体を守れます
- **Cloud Storage の画像**: Google が勝手にスキャンして止める、という条文はありません。代わりに、違反の通知を受けたら 24 時間以内に直す必要があります

![停止処分の 5 段階を入れ子で描いた図。外側から Google アカウント全体、Google Cloud アカウント、Billing アカウント、プロジェクト、API クライアント。アプリ本体プロジェクトと鍵専用プロジェクトを別 Billing に置くと 1〜3 段は切れるが、4〜5 段は所有者の Google アカウントを分けないと切れない](./09-16-gemini-isolation-tiers.svg)

## 停止の実例

当事者の投稿や報道の実ページで確認できた 11 件です。表の HN は、技術者向け掲示板の Hacker News です。

| きっかけ | 何が止まったか | 戻ったか |
|--------|---------------|---------|
| API キーが数時間だけ公開バンドル（ブラウザに配るファイル）に露出、1 日 1,900 ドル超の不正利用 ([投稿](https://discuss.ai.google.dev/t/appeal-gcp-project-bibi-3817-suspended-after-api-key-abuse-apr-30-may-1-2026/143360)) | プロジェクト。同居していた Maps と OAuth も一緒に停止 | 未解決 |
| 第三者による約 2 ドルの不正呼び出し ([投稿](https://discuss.ai.google.dev/t/production-project-suspended-for-hijacked-resources-after-gemini-api-key-abuse-appeal-filed-business-fully-down-remediation-technically-impossible-what-can-i-do/175636)) | プロジェクト。同居の Firestore・Auth・Storage も停止し、有料サービスが全停止 | 未解決 |
| AI Studio（Gemini API の鍵を作る Google のサービス）のプロジェクトを自動検知が違反と判定 ([投稿](https://discuss.ai.google.dev/t/urgent-account-locked-out-after-automated-ai-studio-project-suspension-gcp-case-72102431/171417)) | プロジェクトから Google Cloud コンソール全体へ | 未解決 |
| サードパーティのコーディングツール経由で高頻度に呼び出し ([GitHub](https://github.com/RooCodeInc/Roo-Code/issues/11922)) | Google Cloud アカウント全体 | 記載なし |
| サードパーティツール経由の利用 ([投稿](https://discuss.ai.google.dev/t/appeal-antigravity-gemini-access-disabled-403-tos-violation/172323)) | アカウント単位の 403（アクセス拒否） | 未解決 |
| Google 推奨の方式で Cloud DNS を使っていた証明書サービス ([HN](https://news.ycombinator.com/item?id=45798827)) | Google Cloud アカウント全体を 3 回 | 3 回とも戻ったが理由の説明なし |
| 無料枠で複数プロジェクトを使い、利用上限を回避していると誤って判定 ([HN](https://news.ycombinator.com/item?id=46839375)) | Google Cloud アカウント全体 | HN で話題になった当日に戻り、Google が謝罪 |
| 請求失敗。サポートに「止めない」と言われた後に停止 ([HN](https://news.ycombinator.com/item?id=32547912)) | 請求先アカウント。本番が全停止 | 不明 |
| 医師向けに撮った幼児の患部写真が、フォトの自動バックアップで児童の性的虐待画像（CSAM）と判定 ([報道](https://www.thedailybeast.com/google-brought-cops-down-on-california-dad-who-took-medical-pics-of-his-naked-toddler-report-says/)、[EFF](https://www.eff.org/deeplinks/2022/08/googles-scans-private-photos-led-false-accusations-child-abuse)) | Google アカウント全体 (Gmail、電話番号まで) | 警察は犯罪なしと結論したが戻らず |
| 元従業員の別アカウントの BAN に「関連している」と判定 ([HN](https://news.ycombinator.com/item?id=30855065)) | 会社の Play Developer アカウント | 戻らず |
| 過去作の漫画原稿をドライブにアップロード ([ITmedia](https://www.itmedia.co.jp/news/article/2609/16/2000001527/)) | Google アカウント全体 | 再審査却下 |

ここから読めることは 3 つです。

1. Gemini がらみの停止は、全部プロジェクトかアカウント単位です。「鍵を無効化されるだけ」と思っていると、同じプロジェクトの無関係なサービスまで止まります
2. きっかけは、ユーザーの粗相より、鍵の漏洩と第三者の不正利用が多いです。金額は関係なく、2 ドルでも止まっています
3. Google アカウント全体が止まった例は、戻った例がありません。戻ったのは Google Cloud アカウント単位の 2 件で、片方は SNS で話題になった当日でした

## 止まる範囲

Google Cloud の[プロジェクト停止ガイドライン](https://cloud.google.com/resource-manager/docs/project-suspension-guidelines)は、停止の単位を 5 段階で書き分けています。下に行くほど、巻き込まれる範囲が広がります。

1. API クライアント。その鍵が使えなくなる
2. プロジェクト。そのプロジェクトの Cloud Run も Cloud SQL も一緒に止まる。原文は "all the associated Google Cloud workloads will be suspended as well"
3. 請求先（Billing）アカウント。そこに紐付く全プロジェクトが止まる
4. Google Cloud アカウント。Cloud 全部が止まるが、Gmail などは使える。原文に "They will continue to have access to other Google services like Gmail" とある
5. Google アカウント全体。Gmail もドライブも Cloud も止まる。冒頭の報道はここ

AI Studio の鍵で使う Gemini API は、この Cloud の規約とは別の体系です。[Gemini API の追加規約](https://ai.google.dev/gemini-api/terms)自身が "these Terms do not govern your direct use of any Google Cloud Platform service" と書いています。Gemini API 側の[処分の段階](https://ai.google.dev/gemini-api/docs/usage-policies)は、最後がこうです。

> Account closure: As a last resort, and for serious violations, we may permanently close your access to the Gemini API and other Google services.

「other Google services」まで及ぶ書き方なので、鍵やプロジェクトだけで止まる保証はありません。一般の [Google 利用規約](https://policies.google.com/terms)にも、追加規約やポリシーの重大な違反で Google アカウントを削除し得る条項があります。

## 隔離の効果

Gemini の呼び出しだけを、鍵と請求の設定しか置かない別プロジェクトに移すと、上の 3 段目までは本体を守れます。

- **2 段目まで**: 鍵の漏洩や、生成内容の不正利用判定でプロジェクトが止まるパターンです。実例で同居サービスが巻き添えになったのはここです
- **3 段目**: 請求先アカウントも分ければ切れます
- **4・5 段目**: 隔離先が同じ Google アカウント (組織) の下にある限り、一緒に止まります。実例にも、プロジェクトから Google Cloud アカウント全体まで広がった件があります

所有者まで分けても、安全の保証はありません。元従業員の別アカウントの BAN に「関連している」と判定され、会社ごと止められた例があります。関連アカウントを独立と見なす条文も見つかりませんでした。別の Google アカウントと別の支払い手段を用意するかは、技術ではなく体制の話になります。

## ユーザーの違反

違反したユーザーだけを切る仕組みは、Gemini にはありませんでした。ユーザーの入力をそのまま流す用途 (文章の生成、翻訳、危ない表現の監査など) の違反は、全部あなたのプロジェクトの違反として積み上がります。

OpenAI には、エンドユーザーを識別する safety_identifier というパラメータがあります。違反があればそのユーザーだけを止め、開発者の組織全体への影響を減らすと公式に書かれています。

一方、Gemini API で文章を生成する [generateContent](https://ai.google.dev/api/generate-content) と、文章をベクトル化する [embedContent](https://ai.google.dev/api/embeddings) には、相当するパラメータがありません。Google Cloud 側から Gemini を使う Vertex AI の labels も「key-value のメタデータ」とだけ定義されています。検知と処分の単位は、プロジェクトか顧客止まりです。

Google APIs 規約には、エンドユーザーの違反について開発者が Google を補償する条項もあります (Section 9c)。ユーザーの違反でも責任は開発者に来るので、流す前に、OpenAI の moderation endpoint（有害な内容を判定する API）のような無料の判定を挟むのが現実的です。

ベクトル化 (embedding) だけの利用でも、安全の保証はありません。規約の適用範囲は Gemini API 全体で、embedContent を除外する条文は無いからです。実例にはベクトル化がきっかけのものは無く、生成より検知に引っかかりにくい可能性はあります。

## Cloud Storage の画像

ユーザーが危ない画像を上げても、冒頭の報道のドライブと同じ仕組みで止まるわけではなさそうです。[Cloud の利用規約](https://cloud.google.com/terms)を読む限り、Google が Cloud Storage の中身を能動的にスキャンする条文はありません。

5.2 は、顧客データ（Customer Data）の処理目的をサービス提供に限定しています。自動スキャンを明記しているのは、生成 AI のプロンプトと出力についてだけです (4.3)。ただし「スキャンしない」と約束する条文も無いので、確実とは言えません。

代わりに、3.6 で「第三者のコンテンツをホストする顧客」に 3 つの義務が課されます。

- 禁止コンテンツのポリシーを公開する
- 通報を受ける窓口を持つ
- 通報を審査して消す

処分の流れは、4.1 で「Google が違反を知る → あなたに通知 → 24 時間以内に直さなければ停止」です。法令案件は、4.2 で猶予なしの即時停止があり得ます。

つまり分かれ目は、「Google に見つかる」より「誰かに通報されて、通知に 24 時間以内に応じられるか」です。公開 URL で配信しているコンテンツは、第三者から Google に直接通報できます。通報窓口と削除の運用を整え、Google からの通知が誰に届くかを確認するのは、隔離より先に要る話です。

## 対策

上から順に効きます。ユーザー投稿をホストしているなら、5 は隔離より先に要ります。

1. 鍵を漏らさない。Google Cloud の鍵の保管サービス Secret Manager に置き、クライアントに出さない。実例のきっかけにも 2 件あり、隔離と同じくらい効きます
2. Gemini の呼び出しを鍵専用プロジェクトに隔離する。請求先アカウントも分ける。プロジェクト単位の停止から本体を守れます
3. ユーザーの入力を流す前に、自分でフィルタを置く。Gemini 側にユーザー単位で切る仕組みは無いです
4. サービスから Gemini を呼ぶときは、公式 SDK か自前クライアントに限る。サードパーティツール経由がきっかけになった例があります
5. ユーザー投稿をホストしているなら、ポリシー公開・通報窓口・削除の運用を整える。通知から 24 時間以内に直さなければ止まります
6. Google からの通知が届く連絡先と、有料サポート契約を用意する。誤検知は説明なしで止まり、異議申し立てより SNS で話題になったほうが早く戻った例があります
7. それでも Google アカウント全体が止まる危険は残る。そこまで切りたければ、別の Google アカウントと別の支払い手段の話になります

## 学習への利用

AI Studio の鍵を使う場合、入力が学習に使われるかは、請求先の設定で変わります。

- 有料枠 (Paid) では学習に使われません。原文は "Google doesn't use your prompts (...) or responses to improve our products"。ログは違反検知のためだけに一定期間残ります
- 有料かどうかは課金額ではなく、"a Cloud Project associated with an active billing account" 経由かどうかで決まります。請求先を付けていないローカル開発用のプロジェクトで鍵を作っていると、そこに流したものは学習と人間レビューの対象です
- データの保存地域（data residency）の保証は、Vertex AI では得られますが、AI Studio の鍵の経路では付きません。適用されるデータ処理契約（DPA）が、Cloud DPA ではなく汎用の Processor DPA になります
