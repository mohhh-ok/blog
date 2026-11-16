# ブログプロジェクト

Astro製の技術ブログ。GitHub Pagesにデプロイ。

## コマンド

- パッケージマネージャ: **bun**（`bun install`, `bun run dev` など）
- `bun run dev` — 開発サーバー起動。`dev` スクリプトは `env -u CLAUDECODE -u AI_AGENT -u CODEX_THREAD_ID -u CURSOR_TRACE_ID astro dev` にしてある。astro 7.2 は `am-i-vibing` でこれらの env を見つけると `astro dev` を自動で背景プロセス (親 launchd) にするため、前景で動かすために判定用 env を外している。背景で動いてしまったら `bun run astro dev stop` で止める
- `bun run build` — ビルド。**dev サーバーが動いている間は回さない。** build が Vite の最適化済み依存 (`node_modules/.vite`) を作り直し、走行中の dev サーバー側で `504 (Outdated Optimize Dep)` が出て photoswipe 等の動的 import が壊れる (画像クリックの拡大が効かなくなる)。dev 走行中に build の確認が要るときは、`vite.cacheDir` を `/tmp` 配下に向けた一時設定を作り `bun run astro build --config <リポ相対パス>` で回す (`--config` は root からの相対で解決され、絶対パスは通らない。例: `--config ../../../../tmp/<dir>/astro.tmp.config.mjs`、中身は `import base from "/Users/.../blog/astro.config.mjs"; export default { ...base, vite: { ...base.vite, cacheDir: "/tmp/<dir>/vite-cache" } }`)
- `bun run check` — 型チェック

## URL

`astro.config.mjs` で `base: "/blog"` を設定しているため、**URLには必ず `/blog` が付く**。さらに**末尾スラッシュ `/` が必須**（ないと404になる）。

- 開発: `http://blog.localhost:4351/blog/posts/YYYY/MM-DD-スラッグ/`
- 本番: `https://mohhh-ok.github.io/blog/posts/YYYY/MM-DD-スラッグ/`

正しい例: `http://blog.localhost:4351/blog/posts/2025/04-24-aipostgres--drizzle--embedding%E3%81%A7%E6%84%8F%E5%91%B3%E6%A4%9C%E7%B4%A2%E3%81%99%E3%82%8B/`

ユーザーに記事URLを提示するときは `/blog` と末尾 `/` を忘れないこと。

### 本番への反映を報告するとき

GitHub Pages は Fastly の複数のキャッシュサーバーから `cache-control: max-age=600` 付きで返る（2020-01 の pages.github.com・2025-12 の本ブログの Web Archive でも同じ値。2026-11 調査）。デプロイ直後は、curl 1 回で新しい版が返っても、ほかのキャッシュサーバーやブラウザには最大 10 分古い版が残りうる（2026-11-10 に、curl では新しい版なのに利用者の再読み込みで古い版が出た）。デプロイ時に CDN を purge するかは公式に書かれていない。反映を報告するときは「最大 10 分は古い版が見えることがある」と添える。

## ブログ記事の作成

### 配置先

`src/content/posts/YYYY/MM-DD-タイトル.md`

例: `src/content/posts/2026/03-30-【Claude Code】freee-mcpで請求書作成してみた.md`

### frontmatter

```md
---
title: "記事タイトル"
pubDate: YYYY-MM-DD
categories: ["カテゴリ名"]
tags: []
---
```

- `categories` は `src/categories.ts` の `CATEGORIES` に定義されたもののみ使用可能
- 現在のカテゴリ: 未分類, Google, Google Cloud, Python, GAS, AI, PHP, Next.js, TypeScript, Node.js, MUI, React, HTML, Prisma, Database, Laravel, Flutter, C2PA, Drizzle, 開発
- `draft: true` で下書き扱い

### 本文

冒頭は「こんにちは、フリーランスエンジニアのmohです。」で始める。
一般的な口調を用いる（AGENT.mdより）。
未来の日付でも問題なし。

#### 読む人の視点で構成する（2026-09決定）

調べた事実を並べるだけの記事にしない。読む人が「自分の場合はどうなのか」を知りたくて来ている前提で組む。

- 節の並びは、読む人が順に抱く疑問の順にする。見出しそのものは疑問形にしない（下の「見出しは節の役割を短い名詞句で」）
- 各節は「読む人の問い → 答え → だからあなたはこうなる（こうする）」の順で閉じる。事実を書いたら、それが読む人に何を意味するかを必ず一文添える
- 結論は最初に置き、「怖がる場所」と「手を打てば済む場所」のように読む人の判断単位で分ける。項目は 1〜2 文に詰め、根拠は本文に送る
- 規約や仕様の原文引用は、読む人の判断に効く一文だけ残し、残りはリンクにする。引用の羅列で節を埋めない
- 「じゃあ何をすればいいのか」に相当する節を必ず置き、効く順に並べる
- 実例や表は、規約より先に見せたほうが伝わる場合は先に出す。表の件数と本文の件数は必ず一致させる

判定の目安: 節の並びが、読む人の疑問が順に解けていく流れになっているか。なっていなければ情報の押し付けなので組み直す。

#### 見出しは節の役割を短い名詞句で（2026-09決定）

- 見出しは「その節に何が書いてあるか」の案内。結論、探索の手順、使い分け、気をつける点、のような名詞句で 10 字前後
- 見出しに結論・主張・仕組みの説明を書かない。書き手が仕掛けを言いたくて書いた見出し（「X には Y を渡し、3 段で降りる」）は自己満足で、読む人の役に立たない。結論は節の最初の 1 文に書く
- 疑問形にしない。「〜のか」の見出しは、読む人がまだ抱いていない問いを書き手が押し付ける形で、並ぶと単調で見下した調子になる
- 判定: 見出しだけ抜き出して、記事の目次として自然に見えるか

#### 分かりにくいと言われたら、短くする（2026-09決定）

「詳しく書けば分かりやすくなる」は誤り。分かりにくさの原因は語の多さと構造の多さで、説明を足すと悪化する。

- 直すときは、文と語を減らす。段落を増やす・手順を細かく割る・例を足す方向の修正は禁止
- 定義が要る語（経路・段・ビーム等）は、その語を使わずに書けないかを先に試す
- LLM を人の役割語（書き手・担当者・筆者等）で呼ばない。人が居るように読める。LLM・モデル・Jev のように、記事で最初に使った呼び名をそのまま使う
- 具体例は 1 つだけ。既に図や JSON が置いてあるなら、本文はそれを指すだけにする
- 直した後の節は、直す前より短くなっていなければやり直し

#### コードは載せず、概念で書く（2026-09決定）

読む人はコードを読みに来ていない。実装は AI に頼む時代なので、記事に必要なのは「何を渡して、何を聞いて、何が返るか」と「結果をどう読むか」で、呼び出しの書き方ではない。

- 実装コードは blog-examples に置き、記事からはリンクだけ張る
- 本文では処理の流れを番号付きの文で書く。関数名・引数・SDK の呼び出し形は書かない
- 載せてよいのは、読む人がそのまま入力する 1 行（インストールコマンド等）と、設定値や定義そのもの（性格文・プロンプト等）が短い場合。後者もコードブロックより箇条書きを優先する
- API に送る JSON と返る JSON のサンプルは 1 組載せてよい。実走した実物を使い、値は本文の数字と一致させる
- 数値の結果は表にし、本文で引く数字は表と一致させる

#### 見せる前に user-reviewer に読ませる（2026-11決定）

書いた・直した記事は、ユーザーに見せる前に `user-reviewer` に、その記事を検索で見つけて読みに来た人の立場（何を知りたくて来たか）で読ませる。

- 見させる点: 知りたいことに答えているか・2 通りに読める語・同じ物の別名や別の物の同名・本文と表の数字の食い違い・説明の無い用語・比べる基準の取り違え
- 指摘は実物と照らして直し、直した版をユーザーに見せる。直すときも上の「分かりにくいと言われたら、短くする」に従う
- user-reviewer のブラウザは `file:` を開けないので、開発の URL（`http://blog.localhost:4351/blog/posts/.../`）を渡す

## ブランドカラー

`src/styles/global.css` の `:root` で定義。図版（SVG等）を作るときもこのパレットに合わせる。

- `--accent: #bb5537`（テラコッタ。メインアクセント）
- `--accent-dark: #8a000d`（深紅）
- ウォームグレー系: `#19120f`（black）/ `#3b2922`（gray-dark）/ `#f2f0ee`（gray-light）
- 図版での使い分け例: 主役ボックス＝テラコッタ、対比ボックス＝ウォームブラウン、ターミナル背景＝`#19120f` + 文字 `#f0b9a4`

### SVG は必ずサイト背景色を明示する（2026-08決定）

**SVG を作るときは必ず最初に `<rect width="..." height="..." fill="#f2f0ee"/>` を入れて、サイト背景色 `#f2f0ee` (= `--gray-light`, rgb(242,240,238)) をキャンバス全面に敷く。** 透明背景のまま出すと、ブラウザで拡大表示したときに OS のダークモードやビューアの背景色に負けて図の線・文字が読めなくなる。透明を許容しない。

- `#f2f0ee` を背景に敷く関係上、**淡い塗りのボックスに `#f2f0ee` を使わない**（背景と同化して消える）。ボックス塗りは `#ffffff` を使う
- viewBox の幅・高さと `<rect>` の width/height は一致させる（部分敷きにしない）
- 既存 SVG を更新するときも先頭 rect の有無を毎回確認

## ホーム（/blog/）

ホームの構成と載せる作品は `docs/home.md`。ホームを直す前に読む。載せる作品は works の frontmatter の `featured` で決める。記事一覧（/blog/posts/）の構成は `docs/posts.md`。

## 進行中の計画

- **Zennfes Spring 2026 応募計画**: `docs/zennfes-spring-2026-plan.md` を参照。既存ブログ記事を優先度順に1日2本ペースでZenn化して応募する（締切 2026-06-26）。Zenn化作業を頼まれたらこのキューの上から進め、完了したらチェックボックスを更新する

## Zenn連携

GitHub連携済み（このリポジトリの `main` ブランチ）。`articles/*.md` がZenn記事として同期される。

### コマンド

- `bun run zenn:new` — 記事の雛形作成（スラッグ・frontmatter自動生成）
- `bun run zenn:preview` — http://blog.localhost:4352 でZennの見た目をプレビュー

### frontmatter（Zenn形式。ブログとは別物）

```md
---
title: "タイトル"           # 【】プレフィックスは付けない（topicsが代替）
emoji: "🐳"
type: "tech"               # tech / idea
topics: ["docker", "macos"]
published: true            # デフォルトは公開（下書きにしたい時だけ false）
---
```

### ルール・注意点

- ファイル名＝スラッグ（半角英数字・ハイフン・アンダースコア、12〜50字）。**`YYYY-MM-` プレフィックスの 8 字も 50 字に含まれる**ので、残りの説明部分は 42 字以内。作成時に `echo -n "<ファイル名から .md を除いたもの>" | wc -c` で数えてから commit する（超えると Zenn のデプロイが中断され、記事は作られない。2026-09 に 54 字で中断した）
- **新規記事のファイル名は `YYYY-MM-` プレフィックス必須（2026-06決定）**。例: `2026-06-multilingual-voice-cloning-benchmark.md`。`articles/` が雑多になるのを防ぐため。**過去のプレフィックス無し記事はそのまま放置**（リネームは別記事化を招くため）
- 記事の同一性はスラッグで判定。**公開後にファイル名を変えると別記事として新規作成される**
- **新規記事は 24 時間に 1 本まで**（2026-09 実測）。Zenn は直近 24 時間の新規投稿数（予約投稿も含む）に非公開の上限を設けていて、超えると「投稿数の上限に達したためデプロイされませんでした」で弾かれる。上限にかかる時間帯でも、新しい記事は `published: true` のまま push してよい。下書き（`published: false`）にして push しても、時間が過ぎてからもう一度 push が要るのは同じで、得るものが無い（2026-10 ユーザーの指摘「なんのためにしたがきにしたの？」を受けて変更）。弾かれた記事は次のデプロイ（何かを push したとき）で再判定されるだけで自動再試行は無いので、上限が解ける時刻（直近の新規記事の `published_at` から 24 時間後。git log の push 時刻は弾かれた記事が後から公開された場合にずれるので使わない）を報告に書き、その時刻を過ぎたら空コミット（`git commit --allow-empty -m "zenn: retry"`）を push する。既存記事の更新は数に入らない
- **公開の確認と直近の公開時刻は、記事一覧の API から取る（2026-10 ユーザーの指示「zennの公開確認はりすとからとるようにるーるへんこうしろ」）**。`curl -s "https://zenn.dev/api/articles?username=mohhh_ok&order=latest&count=5"` の `articles[].slug` と `published_at` を見る。push の前にこれで直近の公開時刻を見て上限にかかるかを判断し、push の後はこの一覧に slug が載ったかで公開を確かめる。記事の URL を繰り返し叩いて 200 を待たない
- ファイルを削除してもZenn側の記事は消えない（ダッシュボードから手動削除）
- 冒頭の挨拶文（「こんにちは、フリーランス…」）はZenn版では入れない
- ブログ記事からの変換時、本文はそのまま・frontmatterと挨拶のみ調整
- SEO: 同一記事をブログとZenn両方に置くと重複判定され、検索結果にはZenn側が出る（ブログ側が落ちる）。Zennはcanonical指定不可。これは許容する方針

### 画像

- Zennの `/images` ディレクトリは png / jpg / jpeg / gif / webp のみ（1ファイル3MB）。**SVG非対応**
- data URLのSVG・インライン`<svg>`・生`<img>`タグはZennのサニタイザーに弾かれる（検証済み）
- **外部URLのSVGは表示できる**（検証済み）
- **画像は既存規約どおり記事の隣に置く**（`src/content/posts/YYYY/MM-DD-名前.svg` 等。`public/images/` のような独自の置き場を作らない）
  - ブログ記事: 相対パスで参照 `![説明](./MM-DD-名前.svg)`
  - Zenn記事: 同じファイルを**raw URL**で参照
    `https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/YYYY/MM-DD-名前.svg`
    （push直後から配信されるため、デプロイ待ちなしで普通にpushするだけでよい）
  - 実体1つ、修正1回で両方に反映。Zenn用画像のファイル名はASCIIにする（raw URLに使うため）
- **Zenn記事の画像にPagesのURL（mohhh-ok.github.io）を使わないこと（2026-06決定）**。Zennの外部画像はCloudinary（マルチCDN: Akamai/Fastly）でプロキシされ、Pagesデプロイ完了前（push後約2分）に記事を開くと404がエッジにキャッシュされて表示されなくなる事故が実際に起きた。raw URLならpush直後から200なのでこの問題自体が発生しない
- もしCloudinaryに失敗キャッシュが残ったら（curlで200なのにブラウザで404等）、**記事側の画像URLに `?v=N` を付けてキャッシュバスト**（新しい署名URLが生成され全エッジで再fetchされる。実証済み）
- 既存SVGの**内容を更新**したときも `?v=N` を上げる（raw側 max-age=300 と Cloudinaryキャッシュがあるため）
- SVGの目視確認は `@resvg/resvg-js` でPNG化できる。絵文字はtofu化するのでSVG内では使わない
- **図版は必ずブログ記事に先に適用する（2026-06決定）**。Zenn側のraw URL参照はpushするまで表示できず、ユーザーが事前確認できない。手順は固定: ① SVGを記事の隣に作成 → ② ブログ記事に相対パスで挿入 → ③ `bun run dev` のブログ側でユーザーが表示確認 → ④ 確認が取れてからZenn記事にraw URLで挿入 → ⑤ コミット・push。②③を飛ばしてZenn記事に先に入れない

### 音声・動画

- **Zennは `<audio>` `<video>` `<iframe>` などのHTMLタグを全部サニタイザーで除去する**（`<br>` 以外不可）。音声系プラットフォームの専用埋め込み記法（`@[soundcloud]`等）も無し。SoundCloud/Spotify/Apple Podcasts のURLを行頭に貼ってもカード化されない（2026-06調査）
- 結論: **Zennで音声インライン再生は不可能**。代替は「リンクで別タブ再生」が最も現実的
- 音声ファイルへのリンクは **`raw.githubusercontent.com` ではなく `cdn.jsdelivr.net/gh/` を使う（2026-06決定）**
  - 理由: `raw.githubusercontent.com` は `Content-Disposition: attachment` が付くためクリックで強制ダウンロードになる（Content-Type自体は `audio/mpeg` 等で正しい）。jsDelivr は `Content-Disposition` を付けないのでブラウザ内蔵プレイヤーで即再生される
  - URL変換: `https://raw.githubusercontent.com/<owner>/<repo>/<branch>/<path>` → `https://cdn.jsdelivr.net/gh/<owner>/<repo>@<branch>/<path>`
  - 制約: jsDelivrはpublicリポジトリのみ・1ファイル50MBまで・初回MISSはやや遅い（以降7日キャッシュ）
- ブログ記事側は `<audio>` で動くので raw URL のままでよい（`<audio src=>` 取得時は Content-Disposition は無視される）。**Zenn記事側だけ jsDelivr に置換する**
- 同様の制約から、Zenn記事に多数の音源を載せる際は「ブログ版に飛ばすほうがUX上は良い」ことを併記検討
