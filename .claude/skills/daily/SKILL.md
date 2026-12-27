---
name: daily
description: このブログの毎日の確認。依存と Bun の脆弱性を見て、あれば直して公開中のサイトに反映するところまで進める。「daily」「デイリー」「脆弱性を見て」などと言われたとき、または `/daily` で発火する。
---

# daily

## 1. 脆弱性を見る

GitHub のアラートは `bun.lock` の中を見ないので、アラートが 0 件でも脆弱性が無いとは扱わない。次を全部見る。取れなかった物（403・通信の失敗）は当たりなしと扱わず、報告する。

- `bun audit`
- `gh api --paginate "repos/mohhh-ok/blog/dependabot/alerts?state=open"`
- `gh api "/advisories?ecosystem=npm&affects=bun@<package.json の packageManager の版>"`（ローカルで使う Bun）

「直せないと確かめた物」にある当たりは、書いてある「確かめ方」で、直せるようになったかだけを見る。ほかに当たりが無ければ 2 と 3 は飛ばす。

## 2. 直す

1. 上げる前に、下の「確かめ」を流して結果を取る
2. 当たったパッケージだけを上げる。先に `bun audit fix --dry-run` で中身を見てから `bun audit fix` を流す。親の指定で止まる物は `bun why <パッケージ>` で親を見て、親を上げる。Bun は `packageManager` を上げる
3. 直せない物（修正版が無い・親が古い版に固定している）は「直せないと確かめた物」に、勧告の URL・理由・確かめ方を足す
4. lock の差分を読む。同じパッケージの版が新しく分かれていないか、組で使う物の片方だけが上がっていないか（`tailwindcss` と `@tailwindcss/vite`、`astro` と `@astrojs/*`、`zenn-cli` と `zenn-markdown-html`）を見る
5. 「確かめ」と 1 をもう一度流す

### 直せないと確かめた物

| 物 | 理由 | 確かめ方 |
|---|---|---|
| css-what 7.0.0・domutils 3.2.2（svgo の下） | astro が引く svgo 4.1.0 が css-what `^7.0.0` と css-select `^6.0.0` に、css-select 6.0.0 が domutils `^3.2.2` に固定している。修正版は css-what 8.1.0・domutils 4.1.0。astro が svgo を読むのは設定で `svgoOptimizer` を使ったときだけで、このリポは使っていない | `npm view svgo dependencies --json` の css-select が `^7` 以上、css-what が `^8` 以上になったら上げる |
| css-what 6.2.2・domutils 3.2.2・parse5 7.3.0（cheerio の下、開発用） | zenn-cli と zenn-markdown-html が cheerio を 1.2.0 に固定し、cheerio 1.2.0 が古い版の範囲を指定している。修正版は css-what 8.1.0・domutils 4.1.0・parse5 8.1.1。Zenn の記事をローカルで見るときだけ動き、公開するサイトには入らない | `npm view cheerio dependencies --json` の parse5 が `^8`、domutils が `^4` になり、`npm view zenn-cli dependencies.cheerio` がその版になったら、zenn-cli を上げる |

勧告の URL:

- css-what（moderate）: https://github.com/advisories/GHSA-4x64-245j-54h4 、https://github.com/advisories/GHSA-2xp8-p559-r942 、https://github.com/advisories/GHSA-9j36-46c5-8qff
- domutils（high）: https://github.com/advisories/GHSA-42h4-gpjh-8xhf 、https://github.com/advisories/GHSA-67qx-9g9r-35qr
- domutils（moderate）: https://github.com/advisories/GHSA-qx47-vpjg-465w 、https://github.com/advisories/GHSA-f3vc-4w2g-4762 、https://github.com/advisories/GHSA-5pwf-qwq7-cwxj 、https://github.com/advisories/GHSA-pvqx-4ghw-x6gp
- parse5（high）: https://github.com/advisories/GHSA-wp8c-jm64-5g84

この表に無い URL が出たら、同じパッケージでも新しい当たりとして見る。

## 3. 確かめ

- `bun run check`・`bun run build`（テストは無い）。build は dev サーバーが動いている間は回さない（AGENTS.md「コマンド」）
- 出力の比べ: Markdown の変換に関わる物（`@astrojs/*`・`hast-util-*`・`rehype-*`・`parse5` など）を上げたら、上げる前の `dist` を `/tmp/blog/` に写しておき、記事の HTML の差が意図したものだけかを見る
- 画面の確かめ: ビルドした後に `bun run preview` で起動し、http://localhost:4351/blog/posts/ で検索に語を入れて結果が出ること、画像のある記事で画像を押して拡大が開くことを見る。エージェントから起動すると背景に回るので、終わったら `bun run astro preview stop` で止める
- `zenn-cli` の下の物を上げたら、`bun run zenn:preview` で起動し、http://localhost:4352 で記事の一覧と本文が出ることも見る。終わったら止める

## 4. 出し方

`main` への push で GitHub Actions の「Deploy to GitHub Pages」が動く。push した commit の CI と Deploy が成功し、https://mohhh-ok.github.io/blog/ が 200 を返すまで見る。反映の伝え方は AGENTS.md「本番への反映を報告するとき」

公開しているのは静的なファイルで、本番で Bun は動かない。ローカルは `package.json` の `packageManager`、CI とデプロイのビルドは `.github/actions/setup-site/action.yml` の `latest` を使う

## 5. 報告

直した物・サイトに反映されたか・直せない物の変化だけを報告する。当たりも変化も無い日は「脆弱性なし（直せない物は変わらず）」の 1 行にする。
