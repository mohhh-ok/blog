---
title: "OSS版Cloudflare OSをローカルで試す — Gadget生成・Gatekeeper自作・GA4連携まで"
emoji: "☁️"
type: "tech"
topics: ["cloudflare", "cloudflareworkers", "ai", "oss"]
published: true
---

Cloudflareの社内AIワークスペース「Cloudflare OS」を、手元でクローンして触ってみました。チャットからのアプリ生成と、Google Analytics 4(GA4)のデータを使うレポートの表示までは動きました。レポートの定期更新は、ローカル環境では登録できませんでした。

Cloudflare OSは2026年8月にOSS化されました([Apache 2.0](https://github.com/cloudflare/cloudflare-os/blob/main/LICENSE))。実装からテストまでほぼAI任せで行い、この記事もAIの書いたものを私が微修正しています。

## 試した結果

- **そのまま動いた**: `pnpm run-local` での起動と、Claude Sonnet 5でのアプリ生成
- **手を入れて動いた**: 生成したアプリのフォーム送信は、本体の1行修正で動きました。GA4連携は、標準にない接続部品を自作して動きました
- **動かなかった**: ローカルLLM(qwen2.5:14b)でのアプリ生成と、ローカル環境での定期実行の登録

READMEには「非常に高機能だが、まだ荒削りな部分が多い。現時点ではearly accessとして捉えてほしい」とあり、触った結果もそのとおりでした。

## Cloudflare OSの概要

READMEの自己紹介を要約すると、次の3つを提供する「AI生産性のためのOS」です。

1. エージェントとのチャットUI
2. サンドボックス化されたアプリ開発。チャットで作った小さな個人用アプリを「Gadget」と呼び、安全に共有できる
3. 「Gatekeeper」というセキュリティ基盤。エージェントとGadgetの両方にガードレールをかけ、非技術者でも安全に使い倒せるようにする

Gadgetは、Google Docsのようなオフィススイートで資料を作る感覚を、AIアプリに当てはめたものと説明されています。スライド資料を作ると、そのユーザー専用のスライドアプリが1つ立ち上がり、他の誰のものとも隔離されます。気に入らない機能は、エージェントにコードを直接直させて構わないという前提です。

Gatekeeperは「強化されたMCPサーバー」という位置付けで、外部サービスへのアクセスをすべて仲介します。担当するのは、認可(OAuthなど)、狭いスコープへの制限、全アクションのログ記録、副作用のあるアクションに対する人間の承認です。

承認待ちの間も、エージェントは止まりません。Gatekeeperがローカルでシミュレートした結果を返して先に進ませ、人間はあとでまとめて承認・却下できます。

なお、READMEには「本リポジトリはv2、v1で学んだことを踏まえた完全な書き直し」ともあります。

## セットアップ

クイックスタートはこれだけです。

```
pnpm run-local
```

LLMのAPIキーは自分で用意します。事前の `.env` 設定ではなく、起動後にアプリ内の「モデルを追加」モーダルへ貼り付けます。対応先はAnthropic / OpenAI / Google / Cloudflare Workers AI / Ollamaです。

LLMをローカルで動かすOllamaなら、API URLに `http://localhost:11434` が自動入力され、API Tokenは空欄で通ります。

![Add AI Modelダイアログ。OllamaのModel IDにqwen2.5:14b-instructを入力、API URLはhttp://localhost:11434が自動入力済み](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/08-08-cloudflare-os-addmodel.webp)

ローカル起動では、ユーザー名を `admin` にしてサインアップすると管理者権限が付きます。開発用に `ADMINS = ["admin"]` が設定されるためです。

## モデルの選択

アプリ生成には、ローカルの14Bクラスではなく、APIキーを用意して性能の足りるモデルを繋ぐ前提で考えるのがよいです。同じプロンプトで読書ログアプリを頼んだ結果は次のとおりです。

| モデル | 結果 |
|---|---|
| qwen2.5:14b-instruct(Ollama) | 2回とも失敗 |
| Claude Sonnet 5 | 約35秒で `server.js` / `client.js` の書き込みまで完了($0.08) |

qwen2.5では、ファイル書き込みなどのツールを正しく呼び出せず、呼び出し風のJSONがチャット本文に出てきました。Cloudflare OS側は正常に動いており、単にモデルの力不足です。

Claude Sonnet 5の生成コードは、`this.ctx.storage.sql.exec` という実在のAPIを正しく使っていました。Cloudflareのデータ保存の仕組みであるDurable ObjectのSQLite APIです。

ただし、ここでの成功はファイル書き込みまでの話です。フォーム送信には次の修正が要りました。

## フォーム送信の不具合

生成された読書ログアプリのプレビューで、書名・評価・メモを入力して「追加する」を押しても、一覧に反映されませんでした。ブラウザコンソールには次のエラーが出ます。

```
Blocked form submission to '' because the form's frame is sandboxed and the 'allow-forms' permission is not set.
```

原因は生成されたコードではなく、Cloudflare OS本体にありました。生成コードは `submit` の処理の先頭で `e.preventDefault()` を呼ぶ素直な実装です。一方、プレビュー用iframe(`srcDoc` 経由)の `sandbox` 属性に、フォーム送信を許可する `allow-forms` が含まれていませんでした。

同じ症状が出たら、`packages/workshop-frontend/src/GadgetUI.tsx` を1行直します。

```diff
-        sandbox="allow-scripts allow-popups allow-popups-to-escape-sandbox"
+        sandbox="allow-scripts allow-forms allow-popups allow-popups-to-escape-sandbox"
```

生成コードを一切変えずにフォームが動き、リロード後もデータがSQLiteに残ることを確認しました。このバグは、2026-08-08時点で本家には未報告です。

![パッチ後の読書ログGadget。書名「三体」を追加すると一覧に即反映される](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/08-08-cloudflare-os-gadget-fixed.webp)

## GA4への接続

Google Analytics用のGatekeeperは標準では存在しないため、GA4に繋ぐには自作が必要です。GadgetやエージェントのWorkerは `globalOutbound: null` で外部通信が遮断されており、いきなり `fetch` させることもできません。

そこで、公式の `write-gatekeeper` スキルの手順に沿って、読み取り専用のGatekeeperを新規に実装しました。

![Cloudflare OSのGatekeeperアーキテクチャ。エージェント/GadgetのWorkerは外部fetchが遮断され、Gatekeeperの3層(Vendor/Account/Session)だけがGA4への唯一の経路になる](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/08-08-cloudflare-os-gatekeeper.svg)

### 接続からレポート表示まで

`/gatekeepers` の一覧に自作の「Google Analytics」が自動で現れ、サービスアカウント(プログラム用のGoogleアカウント)のJSONキーを貼るだけで接続が完了します。続けてチャットに次のプロンプトを送信しました(実際のプロパティ名・IDは伏せます)。

> Google Analyticsのプロパティ「(プロパティ名)」に接続して、週次アクセスレポートのGadgetを作って。期間セレクタ(開始日・終了日)つきで、日別のactiveUsersとscreenPageViewsの推移テーブルと合計を表示して。初期表示期間は2025-10-01〜2025-10-31にして

エージェントは勝手にデータへアクセスできず、まず接続の承認カード(Deny / Set up)を出してきます。「Set up」からアカウントを選び、Gatekeeperが用意する設定画面でプロパティを選びます。すると接続に `GA_PROPERTY` という名前が自動で付き、Gadgetから使えるようになります。

生成は承認操作込みで約3分、$0.12でした。

![生成された週次アクセスレポートGadget。2025-10の日別activeUsers/screenPageViewsテーブルと期間合計を表示](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/08-08-cloudflare-os-ga4-report.webp)

データのある期間は、日別テーブルと合計が正しく表示されました。データのない期間に切り替えてもクラッシュせず、「データがありません」と表示されました。

### 認証方式

認証は、サービスアカウントのJSONキーをそのまま貼り付ける方式にしました。OAuthの「Testing」ステータスではリフレッシュトークンが約7日で失効しますが、サービスアカウントにはその概念自体がありません。無人の定期実行と相性が良い、という判断です。

OAuth同意画面の用意も要りません。貼り付け方式は、「URL+トークンを1テキストエリアに貼り付ける」既存の `gatekeeper-homeassistant` にならいました。

接続時には4段階で確認します。1〜3は失敗すると接続エラーになり、4は警告だけで接続は完了します。

1. JSONをパースし、`type` / `client_email` / `private_key` があるか
2. `crypto.subtle.importKey("pkcs8", ...)` で、秘密鍵として妥当か
3. `oauth2.googleapis.com/token` で、署名付きトークン(JWT Bearer)をアクセストークンに実際に交換できるか
4. GA4 Admin APIの `accountSummaries` で、閲覧できるプロパティが1件以上あるか

JWTの署名(RS256)は `jwt.ts` に新規実装しました。Nodeの暗号ライブラリは使わず、Workers標準のWeb Crypto API(`crypto.subtle.sign`)だけで書いています。リポジトリ内に前例はありませんでした。

### 自作部品の構成

Gatekeeperは3つの層に分かれます。

- **Vendor**(状態なし): `connectAccount()` が、アカウント用のDurable Object(`UserAccount`)を新規に作り、使い捨ての値(nonce)を付けた接続URLを返します。`createAccount()` は、JSONの貼り付けというユーザー操作が前提のため未実装です
- **Account**: `UserAccount` が保存するのは `clientEmail` / `privateKeyPem` / `privateKeyId` / `projectId` だけで、JSON全体は保存しません。`getAccountInfo()` は秘密鍵を一切返さず、鍵を扱う処理は `getAccessToken()` 内に閉じ込めました
- **Session**: 1つのインスタンスを1つのGA4プロパティに固定したDurable Objectのfacet(内部の区画)です。`describe()` / `getMetadata()` / `runReport()` の3メソッドを提供します

読み取り専用なら、承認まわりの実装はかなり削れます。`applyAction` / `revertAction` は例外を投げるだけ、`rejectAction` は何もしない実装です。

一方、権限チェックの `authorizeObservation()` は、読み取りでも3メソッドすべてで省略できません。全プロパティが同じサービスアカウント鍵を共有するため、個別の検証(Observer)は成立せず、この検証だけを何もしない実装(no-op)にしました。

### 実装の注意点

- **`nodejs_als` フラグの付け忘れ**: 型チェックも検証コマンドの `capnweb-validate` も正常終了するのに、起動時だけ `Uncaught Error: No such module "node:async_hooks"` で失敗しました。共有ライブラリがAsyncLocalStorageを使うため、`wrangler.jsonc` にこの互換フラグが要ります。参照元の `gatekeeper-email` にはあり、新規パッケージで漏れていました。モジュール解決はworkerd(Workersの実行環境)の起動時にしか走らず、型チェックでは検出できません
- **`types.txt` はシンボリックリンク**: コピーではなく `src/types.d.ts` へのリンクで、`ls -l` で確認しました。新規Gatekeeperを作る際の既存の慣習です
- **`wrangler types` の後処理**: 生成される `worker-configuration.d.ts` は、`mainModule` が `.wrangler/validate/...` を指したままです。`scripts/generate-worker-types.mjs` が行うパスの書き換えなどを、手動で再現する必要がありました。このスクリプトは全パッケージ一括再生成用で、新規パッケージ単体には使えません
- **型の二重定義**: `jwt.ts` で独自定義した `MintedAccessToken` 型が、コピー元の `auth-retry.ts` にある同名・同形状の型と重複していました。`tsc` は通りますが、定義が2箇所に分かれるため、`auth-retry.ts` からimportする形に統一しました

## 定期実行の制限

ローカル環境では、レポートの定期更新は登録できませんでした。「このレポートを毎週月曜9時JSTに自動更新して投稿して」と依頼しましたが、次の3つが妨げになりました。

- Durable Objectの時刻指定の実行(`ctx.storage.setAlarm()`)が、ローカルでは `alarms are not yet implemented for SQLite-backed Durable Objects` で失敗する。本番Cloudflareでの挙動は未検証です
- 同梱のscheduler(Scheduled Tasks)Gatekeeperが、エージェントから見える接続先の一覧に含まれていない。自作したGA4用のGatekeeper(`analytics`)は自動で出てきました
- `/gatekeepers` 画面から手動で接続はできるが、Gadgetへ繋ぐ経路がUIにもエージェントの `env` にも現れない。URLで指定する個別リソースを持たない設計のためかもしれません

ソースコード(`packages/gatekeeper-scheduler/src/scheduler.ts`)を読む限り、スケジュール登録の書き込みは承認待ちを正しく経由する設計です。「読み取りは即時・書き込みは承認待ち」という方針は守られていますが、今回はその手前に到達できませんでした。

## 試すときの進め方

1. APIキーを用意し、アプリ生成に性能の足りるモデルを繋ぐ
2. プレビューのフォームが動かなければ、`allow-forms` の1行を足す
3. 標準にないサービスへ繋ぐなら、`write-gatekeeper` スキルの手順でGatekeeperを自作する
4. 定期実行は、ローカルでは登録できない前提で考える

1行パッチとGA4 Gatekeeperの自作は、どちらも完走できました。AIの下書きには「半日〜1日程度の作業」とありましたが、これは誇張で、実際はそれほどかかっていません。

README通り「early access」として触るのが妥当です。そのうえで、Gatekeeperの自作フローは一通り機能したので、自社の内部ツールに繋ぎたいサービスが決まっている人には試す価値があります。

Cloudflare Workers上でエージェント基盤を作ろうとしている人にも、参考になると思います。権限を持つ相手だけに操作を渡す設計(Capability-based security)や、Cap'n Web RPC・Dynamic Worker Facetといった技術の使い方を、実プロダクトの形で見られるためです。
