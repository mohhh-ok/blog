---
title: "【Event Sourcing】correlation id / Saga / Property Sourcing の 3 本を読んだメモ"
pubDate: 2026-07-08
categories: ["Database", "開発"]
---

こんにちは、フリーランスエンジニアのmohです。

イベント駆動と event sourcing の記事を 3 本読み、個人メモとして 1 本にまとめました。3 本は別々の話で、それぞれ単独でも役に立ちます。通して読むと、どれも「イベントに業務上の意味があること」を前提にしていました。

## 結論

- **イベントの追跡**: 一連の流れを表す `correlation_id` と、直接の原因を表す `causation_id` を両方持たせる。片方だけでは足りない。（[`correlation_id` と `causation_id` — Arkency](https://blog.arkency.com/correlation-id-and-causation-id-in-evented-systems/)）
- **複数サービスにまたがる処理**: ステップが少なく分岐がほぼなければ Choreography、多くて複雑なら Orchestration を選ぶ。どちらでも、失敗時に打ち消す処理と、途中の状態が外から見えることへの備えが要る。（[Saga と Process Manager — event-driven.io](https://event-driven.io/en/saga_process_manager_distributed_transactions/)）
- **イベントの粒度**: フィールドの変更ごとではなく、業務上の出来事ごとに切る。フィールド更新の告知でしかないなら、CRUD で足りる。（[Property sourcing anti-pattern — event-driven.io](https://event-driven.io/en/property-sourcing/)）

## `correlation_id` と `causation_id`

### 2 つの ID の違い

`correlation_id` は「同じ会話」を、`causation_id` は「直接の因果」を追うための ID です。

|  | correlation_id | causation_id |
|---|---|---|
| 意味 | 会話の識別子 | 直接の親を指すポインタ |
| 範囲 | 会話全体 | 1 つ前の親だけ |
| 引き継ぎ方 | 親の値をコピーする | 親の id を書き込む（毎回変わる） |
| 用途 | 「この一連の流れで何が起きたか」 | 「これは何のせいで起きたか」 |

Greg Young が定式化した慣習で、Rails Event Store・EventStoreDB・NServiceBus などが標準メタデータとして採用しています。

### 値の決め方

> If you are responding to a message, you copy its correlation id as your correlation id, its message id is your causation id.
> — Greg Young

イベント B が「A への応答」として発行されるとき、値はこうなります。

- `B.correlation_id = A.correlation_id`（無ければ `A.id`）
- `B.causation_id  = A.id`

外部からのきっかけで始まり、親を持たない最初のイベントは `correlation_id = self.id`、`causation_id = null` にします。

### サインアップの例

ユーザーがサインアップし、ウェルカムメールが送信され、配信される。イベントが 3 つ、一直線に並ぶ流れです。

![event chain](./07-08-correlation-causation-chain.svg)

| イベント | id | correlation_id | causation_id |
|---|---|---|---|
| UserSignedUp     | `A` | `A` | `—` |
| WelcomeEmailSent | `B` | `A` | `A` |
| EmailDelivered   | `C` | `A` | `B` |

### 調べられること

**この登録が引き起こしたことの全部**

```sql
SELECT * FROM events WHERE correlation_id = 'A' ORDER BY seq;
-- → A, B, C 全部出る
```

**この配信の直接の原因**

```sql
SELECT * FROM events WHERE id = (
  SELECT causation_id FROM events WHERE id = 'C'
);
-- → B (WelcomeEmailSent) が出る
```

**最初のイベントまでの経路**

```sql
WITH RECURSIVE up AS (
  SELECT * FROM events WHERE id = 'C'
  UNION ALL
  SELECT e.* FROM events e JOIN up ON e.id = up.causation_id
)
SELECT * FROM up;
-- → C → B → A の順に出る
```

### 両方を持つ理由

- **correlation_id だけ**だと、会話全体は取れても、どれがどれの子かが分からない。順序が入り乱れるとツリーを復元できない。
- **causation_id だけ**だと、1 つずつ辿らないと会話全体を出せない。ツリーが深いとクエリが重くなり、途中で切れると先が見えない。

両方あれば、会話の範囲は等値検索で切り出せて、その中の親子関係も分かります。片方からもう片方を復元しようとせず、両方を記録します。

### 実装の注意点

- **metadata に入れ、payload には入れない**。業務データと追跡用のデータは分ける。
- **発行する経路の 1 箇所で引き継ぐ**。イベントを処理するコードに毎回書かせると必ず抜ける。`AsyncLocalStorage`（非同期処理の間で値を持ち回る仕組み）などに処理中の親イベントを入れ、発行側で自動でコピーする。
- **最初のイベントの correlation_id は自分の id にする**。null にすると、イベントから読み取り用データを作る処理（projection）で、会話ごとのグルーピングが壊れる。
- **request_id / trace_id を流用しない**。寿命も ID 空間も違う。OpenTelemetry の trace_id は短命で、correlation_id はイベントの記録と同じだけ生き続ける。両方を並存させる。

## Saga と Process Manager

### 対象となる問題

どちらも、複数サービスにまたがる 1 つの業務処理を整合させる方法です。単一 DB なら `BEGIN … COMMIT/ROLLBACK` で済みますが、別々の DB にまたがると RDB のロールバックは効きません。例えば注文です。

1. 在庫を押さえる（Inventory サービス）
2. 決済の承認を取る（Payment サービス）
3. 発送を予約する（Shipping サービス）

3 のあと途中で失敗したら、1 と 2 も無かったことにしたい。

従来の解は 2PC（2-phase commit。X/Open XA・MSDTC など）でした。全参加サービスが最後まで生きていて、全員が準備完了を返せることが前提です。マイクロサービス・SaaS 統合・非同期メッセージングでは、次の点で合いません。

- 全員に同時にロックを掛けるので、可用性が大きく落ちる
- コーディネータが単一障害点になる
- 途中で参加者が落ちると、ロックが延々残る
- そもそも外部 SaaS は XA に参加してくれない

そこで、短時間での原子性は諦め、最終的に整合すればよい（**eventually consistent**）とする方針が主流になりました。その実装が Saga と Process Manager です。

### 流派による用語の違い

**流派で言葉の切り方が違う**ので、どちらの定義で話しているかを先に合わせないと、議論が噛み合いません。

**Oskar Dudycz 流（読んだ記事の定義）** は、状態を持つかどうかで分けます。

|  | Saga | Process Manager |
|---|---|---|
| 状態 | 持たない（ステートレス） | 持つ（state machine） |
| 判断材料 | 受け取ったイベントの内容のみ | イベント + 自身の内部状態 |
| 実装 | イベント → コマンドの単純な対応付け | 現在の状態を保持し、遷移を管理 |
| 複雑さ | 低い | 高い |

Oskar の主張は、**可能な限り状態を持たない Saga で済ませろ**、です。Process Manager は状態を持つ分、永続化・並行制御・状態の復元の複雑さを引き受けます。

**Chris Richardson 流（microservices.io / Manning 本）** は、「Saga」を上位カテゴリとし、実装スタイルで 2 つに分けます。

|  | Choreography | Orchestration |
|---|---|---|
| 調整者 | いない（各サービスが自律） | 中央の orchestrator（= Process Manager） |
| 流れ | イベントを購読して反応し、次のイベントを発行 | orchestrator がコマンドを順に出す |
| 可視性 | 低い（フローが分散） | 高い（1 箇所にある） |
| 結合度 | 低い | 結合が orchestrator に集まる |

Oskar 流の Saga は Choreography に、Process Manager は Orchestration にほぼ対応します。ただし「Saga と Process Manager」「Choreography と Orchestration」は別の分け方なので、混同しないようにします。

### 2 つの方式の流れ

**Choreography（Saga）** では、失敗時に打ち消しのイベントが逆向きに流れます（点線）。

![choreography saga](./07-08-saga-choreography.svg)

**Orchestration（Process Manager）** では、中央の Process Manager が状態を持ち、次に出すコマンドを決めます。返信はイベントで受けます。

![orchestration process manager](./07-08-saga-orchestration.svg)

### 使い分け

**Choreography（Saga）を選ぶとき**

- ステップが少ない（3〜4）
- 分岐がほぼない。あっても失敗 → 補償の 1 択
- 各サービスの疎結合を維持したい
- フローが安定していて、全体像を頻繁に見直さない

**Orchestration（Process Manager）を選ぶとき**

- ステップが多い、分岐が複雑
- 複数のイベントを待ち合わせる
- タイムアウトを明示的に扱いたい
- フロー全体を 1 箇所で見たい・変更したい
- 非開発者（業務フロー図の BPMN で会話するような業務側）と共有したい

### 失敗時の補償

ロールバックが効かないので、打ち消す業務行為を後から流します。これが補償トランザクション（compensating transaction）で、Saga の核です。

| 元の処理 | 補償 |
|---|---|
| StockReserved   | StockReleased |
| PaymentCaptured | PaymentRefunded |
| Dispatched      | ShipmentRecalled（または、そもそも Dispatch 前で止めるべき） |
| EmailSent       | ApologyEmailSent（メールは物理的に取り消せない） |

設計では次の点に気を付けます。

- **べき等（idempotent）にする**: 補償を 2 回流しても壊れないこと。同じメッセージが 2 回以上届きうる配送（at-least-once）では必ず必要。
- **可換（commutative）が理想**: 補償と後続の処理の順序が入れ替わっても、結論が同じになる。
- **意味の上で取り消す**: 決済を無かったことにはできないが、返金はできる。監査ログには両方残る。
- **取り消せない副作用は手前で止める**: メール送信・物理配送・SNS 投稿は、後戻りできる段階を過ぎる前に止める設計にする。

### 途中の状態への備え

|  | ACID（単一 DB） | Saga |
|---|---|---|
| Atomicity  | あり | ない。ステップ単位に緩和 |
| Consistency| 強整合 | eventually consistent |
| Isolation  | あり | **ない**。途中状態が他のトランザクションに見える |
| Durability | あり | あり（各ステップは commit 済み） |

最大の違いは Isolation が無いことです。**まだ確定していない中間状態が外から見える**ため、UI 表記（「保留中」「処理中」）、二重予約防止、読み側の semantic lock（処理中と分かる印を付ける方法）などで補います。ここを設計しないと Saga は破綻します。

### Saga のアンチパターン

- **2PC を Saga で真似する**: 全ステップを予約 → 確定の 2 段構えにして、原子性を回復しようとする。可用性が落ちて 2PC より悪化する。
- **補償を用意しないで先に進む**: 「失敗しないと信じる」実装。デモは動くが、本番で必ず崩れる。
- **orchestrator に業務判断を全部集める**: 「注文の意味」まで知りすぎた、何でも抱える部品になる。orchestrator が知るのは **「どの順で誰を呼ぶか」だけ** にし、金額計算・在庫判定は各サービスに残す。
- **イベントに副作用を混ぜる**: イベントを処理する中で外部 API を叩き、結果をイベントに混ぜて発行する。at-least-once では二重呼び出しになる。**コマンド → 副作用 → イベント発行**の順を守る。
- **Choreography で分岐を増やしすぎる**: 気づくと 12 サービスが互いのイベントを購読し、全体フローを誰も追えなくなる。分岐が増えたら Orchestration に切り替える。

### Saga の起源

原典は 1987 年の SIGMOD 論文です。**長時間トランザクション（LLT, Long-Lived Transaction）** を単一 DB でどう扱うかという、かなり狭い問題設定でした。

> A LLT is a saga if it can be written as a sequence of transactions T₁, T₂, …, Tₙ that can be interleaved with other transactions.
> — Hector Garcia-Molina & Kenneth Salem, *Sagas*, SIGMOD 1987

核となるアイデアは 2 つです。

1. 大きな処理を、独立に commit できる小さいローカルトランザクション T₁…Tₙ に分解する
2. 各 Tᵢ に補償トランザクション Cᵢ を定義する。途中で失敗したら、commit 済みの T₁…Tₖ を Cₖ…C₁ の順で打ち消す

これが 2010 年代にマイクロサービスへ転用されました。普及を主導したのは Chris Richardson の *Microservices Patterns*（Manning, 2018）です。

## Property Sourcing

### 悪い例と良い例

Property Sourcing は、フィールドが 1 個変わるたびに 1 つのイベントを出す設計です。event sourcing のように見えて、実質はイベント型で包んだ CRUD になっています。

> Publishing events like *LastNameChanged* is called *Property Sourcing*. This is an anti-pattern.
> — Oskar Dudycz

![property sourcing と event sourcing の対比](./07-08-property-sourcing-comparison.svg)

**✗ Property Sourcing**

```
FirstNameChanged(userId, "太郎")
LastNameChanged(userId, "山田")
StreetChanged(userId, "○○1-2-3")
CityChanged(userId, "京都市")
PostalCodeChanged(userId, "600-0000")
```

これを読んでも**何が起きたのか**が分かりません。結婚も改名もタイポ修正も引越しも、同じイベントの列に見えます。

**✓ Event Sourcing**

```
UserRegistered(userId, name, address, ...)   // 会員登録
Married(userId, newLastName="鈴木")          // 結婚
Relocated(userId, newAddress={...})         // 引越し
```

こちらは**業務上の出来事**を記録しています。「結婚したから姓が変わった」「引越したから住所が全部変わった」という文脈が、イベント自体に載っています。

### 困ること

1. **業務上の意味が消える**: なぜ変更が起きたかの情報がなく、監査ログとしても価値が低い。残したいのは「LastName が変わった」ではなく「結婚した」。
2. **イベント型が爆発する**: フィールド数 × 変更パターンだけイベントのクラスが要る。100 フィールドあるドメインなら *Changed イベントが 100 個になり、管理できない。
3. **受け取る側が意味を組み立てられない**: projection や Saga は「何が起きたか」で分岐したい。Property Sourcing だと、イベントを集めて何が起きたかを推測する後処理が要る。それをやるくらいなら CRUD で十分。

### CRUD との判断基準

> If our events are only about the fields updates … we should evaluate if simple CRUD wouldn't be better for us.

意訳すると、**イベントが「フィールド更新の告知」以上のことを言えないなら、それは event sourcing ではなく CRUD。素直に CRUD にしろ**、です。

全部を event sourcing にする必要はありません。業務イベントとして残す価値のあるものだけをイベントにし、プロファイル情報のように CRUD で足りるものは CRUD で持ちます。

### フィールド単位でよい例外

Oskar も「常にダメ」とは言っていません。**変更自体が業務イベント**なら、フィールド単位で切って構いません。

| フィールド | イベントとしての意味 | 理由 |
|---|---|---|
| `Email`         | ✓ | 認証・通知に直結する重要変更 |
| `InvoiceNumber` | ✓ | 法的・監査要件で単独の意味あり |
| `MaritalStatus` | ✓ | 下流の業務ワークフローを起動する |
| `FirstName`     | ✗ | 単独では意味が薄い。通常「結婚」「改名」の一部 |

### 陥りやすい原因

> When we learn a new pattern, we subconsciously try to translate our previous habits into it.

Oskar の指摘のとおり、新しいパターンには以前の習慣を持ち込みがちです。RDB 出身者が「1 UPDATE = 1 イベント」と考えると、必然的に Property Sourcing になります。

|  | 記録するもの |
|---|---|
| CRUD の考え方 | 今、何が変わったか（= 差分） |
| event sourcing の考え方 | 今、業務上何が起きたか（= 事実 / 意図） |

差分はイベントの**結果**であって、**中身**ではありません。イベントを設計するときは、業務上何が起きたかを書きます。

## 3 本の共通点

**イベントに業務上の意味があって初めて、周辺のパターン（correlation / Saga / projection）が全部働く。** これが 3 本に共通する根っこでした。

- **correlation_id / causation_id**: イベントを追跡する道具なので、イベントに意味がなければ、追跡しても情報が出ない。
- **Saga**: イベントを購読して次の業務行為を決める。`LastNameChanged` しか来なければ、何をすればいいかを決められない。`Married` が来れば「配偶者控除の再計算」「保険受取人確認」などのフローに繋げられる。

ID による追跡も Saga も、**イベントの粒度を業務の粒度に合わせる**前提で成り立っています。

event sourcing を採用する意味は、業務の出来事を事実として記録に残し、そこから何度でも状態と副作用を再構成できるところにあります。Property Sourcing はその意味を消してしまいます。3 本まとめて読むと、イベントの粒度を業務側で決めることが、いかに全体の設計を左右するかがよく見えました。
