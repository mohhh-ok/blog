---
title: "他社サイトに置いたiframeの中でTurnstileが動くか試した"
emoji: "🛡️"
type: "tech"
topics: ["cloudflare", "turnstile", "iframe", "csp", "security"]
published: true
---

他社のサイトに自前ドメインの iframe を置き、その中で Cloudflare Turnstile (訪問者が bot でないかを確かめる仕組み) が動くかを試しました。Chrome 156 と Safari 27 のどちらでも動き、設置先のホスト名の登録は要りませんでした。ただし、どのサイトに設置されたかは Turnstile の結果からは分かりません。

## 結論

そのまま使える所

- iframe の中で token (確認に通ると発行される文字列) が取れました。token をサーバーで検証する API の Siteverify も `success: true` でした
- 登録するホスト名は、iframe 側の自前ドメインだけで済みます。設置先のページに同じ sitekey (widget を出すための公開キー) で直接出すと、エラー 110200 (Domain not authorized) になりました

自分で作る所

- Siteverify が返す `hostname` は自前ドメインなので、設置先の判定は別に要ります
- `Origin` ヘッダーの確認だけでは、curl の偽装が通りました。Turnstile の token も確かめると、偽装だけでは 403 でした
- iframe のページは、`frame-ancestors` と `Sec-Fetch-Dest` の確認で、設置を許していないサイトの中と直接開いたときに描画されなくなりました。Chromium と WebKit で同じ結果です

防ぎきれない所

- Turnstile を解く有料のサービスを使う経路と、ブラウザ以外からヘッダーを偽装して iframe のページを取る経路は残ります

自動テストで使う場合は、Playwright で動かしたブラウザでは token が取れなかった点にも注意が要ります。

## ホスト名の登録の上限

Turnstile の widget (ページに出す確認の部品) には、動かすホスト名を事前に登録します。[公式のホスト名の管理のページ](https://developers.cloudflare.com/turnstile/additional-configuration/hostname-management/) によると、上限は無料で 1 widget あたり 10 個、Enterprise で 200 個です。ワイルドカードは使えませんが、登録したホスト名はサブドメインでも有効です。

どのホスト名でも動かせる [Any Hostname](https://developers.cloudflare.com/turnstile/additional-configuration/hostname-management/any-hostname/) は Enterprise だけの機能です。

script タグ 1 行で他社のサイトに設置し、設置先が数十、数百と増えるウィジェットでは、設置先のページに直接出す形は無料では成り立ちません。iframe の中で出す形が使えるかは、公式のページには書かれていませんでした。

## iframe の中での結果

2026-10-24 に、普段使いの Chrome と Safari で、人がページを開いて確かめた結果です。チェックボックスが出たときだけ押しました。

| ブラウザ | widget を出した場所 | token | Siteverify の success | hostname |
|---|---|---|---|---|
| Chrome 156 | 自前ドメインのページに直接 | 取れた | true | 自前ドメイン |
| Chrome 156 | 設置先に置いた iframe の中 | 取れた (2 回) | true | 自前ドメイン |
| Chrome 156 | 設置先のページに直接 | 110200 | - | - |
| Safari 27.0 | 自前ドメインのページに直接 | 取れた | true | 自前ドメイン |
| Safari 27.0 | 設置先に置いた iframe の中 | 取れた | true | 自前ドメイン |

ホスト名の判定は iframe の中のページで行われ、親のページは見ていないと読めます。iframe を別サイトに置いても、token の取得は妨げられませんでした。設置先が増えても、ホスト名の登録を足さずに済みます。

iframe の中で取れた token の Siteverify の応答は次のとおりです (Safari の回。ホスト名は置き換えてあります)。

```json
{"action":"","cdata":"","challenge_ts":"2026-10-24T12:03:55.000Z","error-codes":[],"hostname":"widget.example.com","metadata":{"interactive":false},"success":true}
```

`metadata.interactive` は、Chrome の iframe の 2 回目だけ `true` でした。チェックボックスを押した回です。他の回は押す前に通っています。

設置先のページに直接出すと、widget が再試行を続け、約 10 秒ごとに 110200 が届きました (Chrome で 9 回)。[エラーコードの一覧](https://developers.cloudflare.com/turnstile/troubleshooting/client-side-errors/error-codes/) では 110200 は「Domain not authorized」です。

![X のページに直接 widget を出したときの表示。「Web サイトに接続できません」と出る](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/10-24-turnstile-direct-110200.webp)

Safari で設置先のページに直接出した結果は、記録できていません。このページを開く前に、計測用のサーバーが止まったためです。Chrome と Safari の両方で、自前ドメインに直接出した結果と iframe の中の結果が揃ったら止まる設定でした。110200 は Chrome と Playwright で確認しています。

### 試した構成

- 自前ドメイン: widget にホスト名を登録したドメイン。この記事では `widget.example.com` と書きます。手元では `/etc/hosts` で 127.0.0.1 に向け、mkcert の証明書で https にしました
- 設置先: `lvh.me`。公開 DNS で 127.0.0.1 を返すドメインで、widget には登録していません。自前ドメインとは別のサイトになります
- sitekey: 本物を使いました。テスト用の sitekey (`1x000...`) はホスト名を見ないので、この確認には使えません

widget の結果 (token かエラー) は自前ドメインのサーバーに送り、サーバーが token ごとに Siteverify を呼んで、応答をそのまま記録しました。

## 設置先を守る対策

Siteverify の `hostname` は常に自前ドメインになるので、token がどのサイトから来たかは分かりません。設置先ごとに上限をかけたい場合などは、別の仕組みで見分けます。

ここでは、設置のコードに設置先ごとの key (公開してよい値) を入れ、サーバーに key ごとの設置を許したドメインを持たせる形を考えます。やることは次の順です。

1. `Origin` に加えて、Turnstile の token もサーバーで確かめる
2. iframe のページを、登録したサイトの中でしか表示できないようにする
3. token に key を結び付け、別の key での流用を防ぐ
4. IP や端末ごとの上限と、設置先ごとの月の上限を置く

1 と 2 は、2026-10-24 に試しました。3 の照合と 4 の効果は測っていません。ブラウザは Playwright 1.59.1 の Chromium 147 と WebKit 26.4 (どちらも headless) です。

### Origin の確認の限界

ブラウザの中の JavaScript は `Origin` ヘッダーを書き換えられません。一方、curl などブラウザ以外のプログラムは `Origin` も `Referer` も好きな値で送れます。key もページのソースに載るので、誰でも読めます。

検証用のサーバーに、key と `Origin` だけを確かめる URL (`/session-origin-only`) と、Turnstile の確認を足した URL (`/session`) を作り、curl で送りました。key `site-a` に登録したドメインは `http://lvh.me:4718` です。

```sh
curl -sk -X POST https://widget.example.com:4719/session-origin-only \
  -H 'content-type: application/json' -H 'Origin: http://lvh.me:4718' \
  -d '{"key":"site-a"}'
```

| 送ったもの | 送り先 | ステータス | 応答 |
|---|---|---|---|
| Origin なし | `/session` | 403 | `{"ok":false,"stage":"origin","origin":null}` |
| Origin を偽装 | `/session-origin-only` | 200 | `{"ok":true,"stage":"origin-only","origin":"http://lvh.me:4718"}` |
| Origin を偽装、token なし | `/session` | 403 | Siteverify の `error-codes` が `["missing-input-response"]` |
| Origin を偽装、token に `forged-token` | `/session` | 403 | Siteverify の `error-codes` が `["invalid-input-response"]` |

key と `Origin` の確認だけでは偽装が通るので、token の確認も要ります。[Siteverify のページ](https://developers.cloudflare.com/turnstile/get-started/server-side-validation/) によると token は 1 回しか検証できず、有効なのは発行から 300 秒です。

それでも、正しい token を手に入れる道は 2 つあります。

- 人がブラウザで iframe のページを開き、widget を通す
- Turnstile を解く有料の解決サービスに解かせる

前者は、次の表示の制限で狭められます。

### 表示できるサイトの制限

iframe のページ (`/widget.html?key=site-a`) を返すときに、次の 2 つを入れました。

- [`Content-Security-Policy: frame-ancestors`](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Content-Security-Policy/frame-ancestors): iframe を置けるページをブラウザに制限させる指定です。その key に登録したドメインだけを入れます。`<meta>` では効かないので、HTTP のヘッダーで返します
- [`Sec-Fetch-Dest`](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Sec-Fetch-Dest): 読み込みの用途をブラウザが伝えるヘッダーです。`iframe` でなければ 403 にします。直接開いたときは `document` が届くので、widget を出しません

```ts
const allowed = sites[key]; // 例: { "site-a": ["http://lvh.me:4718"] }
const dest = req.headers["sec-fetch-dest"] ?? null;
if (!allowed) { res.writeHead(404); res.end(); return; }
if (dest !== "iframe") { res.writeHead(403); res.end("iframe の中でだけ開けます"); return; }
res.writeHead(200, {
  "content-type": "text/html; charset=utf-8",
  "content-security-policy": `frame-ancestors ${allowed.join(" ")}`,
});
```

結果は次のとおりで、描画されたのは登録サイトの中だけでした。

| ブラウザ | 開き方 | サーバーに届いた Sec-Fetch-Dest | 応答 | iframe のページの描画 |
|---|---|---|---|---|
| Chromium 147 | 登録サイトの中 | iframe | 200 | 描画された (目印あり、テスト用 widget の callback も呼ばれた) |
| Chromium 147 | 登録外サイトの中 | iframe | 200 | 描画されない (frame の URL は `chrome-error://chromewebdata/`) |
| Chromium 147 | 直接開く | document | 403 | 描画されない (本文は「iframe の中でだけ開けます」) |
| WebKit 26.4 | 登録サイトの中 | iframe | 200 | 描画された (目印あり、テスト用 widget の callback も呼ばれた) |
| WebKit 26.4 | 登録外サイトの中 | iframe | 200 | 描画されない (frame の中身が空) |
| WebKit 26.4 | 直接開く | document | 403 | 描画されない (本文は「iframe の中でだけ開けます」) |

開き方は次の 3 通りです。

- 登録サイトの中: `http://lvh.me:4718/embed.html` に iframe を置く
- 登録外サイトの中: `http://localhost:4718/embed.html` に同じ iframe を置く。lvh.me とは別のサイトです
- 直接開く: `https://widget.example.com:4719/widget.html?key=site-a` をタブで開く

本物の token は自動操作では取れないので、iframe のページが描画されたかで判定しました。ページには目印の要素を置き、テスト用 sitekey (`1x000...`、常に通る) の widget を出しています。

登録外サイトの中に置いたときのコンソールは次のとおりです。

```
Chromium: Framing 'https://widget.example.com:4719/' violates the following Content Security Policy directive: "frame-ancestors http://lvh.me:4718". The request has been blocked.
WebKit:   Refused to load https://widget.example.com:4719/widget.html?key=site-a because it does not appear in the frame-ancestors directive of the Content Security Policy.
```

登録外サイトの中でも、サーバーは 200 を返しています。`frame-ancestors` は、ブラウザが応答を受け取ってから表示を止める仕組みだからです。サーバーの応答のステータスでは、登録外のサイトに置かれたことは分かりません。

サーバーには `Sec-Fetch-Site: cross-site` と `Referer: http://localhost:4718/` も届いていました。ただし `Referer` は設置先の Referrer-Policy で削られることがあるので、判定には使いませんでした。

### 古いブラウザの扱い

[MDN の互換性データ](https://github.com/mdn/browser-compat-data/blob/main/http/headers/Sec-Fetch-Dest.json) では、`Sec-Fetch-Dest` は Chrome 80、Firefox 90、Safari 16.4 からです。`frame-ancestors` は Chrome 40、Firefox 58、Safari 10 からです。

今回のコードは、`Sec-Fetch-Dest` が無いときも 403 にしています。Safari 16.4 より前などのブラウザでは widget を出せません。ヘッダーが無いときだけ通す書き方もできますが、その場合、古いブラウザでは直接開けてしまいます。

また MDN によると、このヘッダーは potentially trustworthy な URL (https など) へのリクエストにしか付きません。iframe のページは https で返す必要があります。

今回の WebKit 26.4 は `iframe` と `document` を送ってきました。手元の Safari の実物では確かめていません。

### token の流用の防止

key ごとに上限をかけるなら、ある key の iframe で取った token を、別の key で使われるのも防ぎたくなります。これには `cData` を使えます。widget に渡しておくと、同じ値が Siteverify の応答に入って返ってきます。[widget の設定のページ](https://developers.cloudflare.com/turnstile/get-started/client-side-rendering/widget-configurations/) によると、最大 255 文字で、英数字と `_`・`-` だけが使えます。

```js
turnstile.render("#w", { sitekey, cData: "site-a", callback: (token) => { /* サーバーへ送る */ } });
```

```ts
const result = await siteverify(token);
if (result.success !== true || result.cdata !== input.key) { /* 403 */ }
```

本物の sitekey の token は自動操作では取れないため、cData の照合は計測していません。cData を渡さずに人がページを開いて確かめた計測では、Siteverify の応答に `"cdata":""` の項目がありました。

### 残る経路

- 解決サービスに解かせる経路は、上の対策では止まりません。サーバーからは見分けられないと考えています
- ブラウザ以外のプログラムは、`Sec-Fetch-Dest: iframe` も付けられます。curl で付けて送ると、iframe のページが 200 で返りました (付けないと 403)。`frame-ancestors` もブラウザ以外には効きません
- 取ったページを解決サービスに渡せば、正しい key の cData が入った token が取れると考えられます

表示の制限で狭められるのは、人が普通のブラウザで登録外の場所から widget を通す経路までです。私の設計では、残りは IP や端末ごとの上限と、設置先ごとの月の上限で被害を抑えます。

## 自動テストでの注意

Playwright で自動で確かめられたのは、ホスト名の判定 (110200 かどうか) までです。token の取得と Siteverify の中身は、人がページを開いて確かめることになります。

Chromium の headless でも、本体の Chrome (`channel: "chrome"`) の headed でも、自前ドメインに直接出した場合と iframe の中の両方でチェックボックスが出ました。押すと 600010 になりました。600 番台は一覧で「Generic challenge failure」です。

![Playwright で開いた X のページの iframe。押した後に「検証に失敗しました」と出る](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/10-24-turnstile-iframe-600010.webp)

自前ドメインに直接出しても同じなので、iframe のせいではなく、自動操作のブラウザが bot と判定されていると見ています。設置先のページに直接出した場合は Playwright でも 110200 で、`localhost` に出しても 110200 でした。

## 測れていないこと

- 設置先のページは http で試しました。実際の設置先は https が普通ですが、https のページには置いていません
- Firefox と iOS の Safari は試していません
- Safari の「サイト越えトラッキングを防ぐ」は既定のままです。設定を変えた場合は試していません
- iframe の結果には親のページを記録しておらず、設置先の中から来たことは、開いた手順でしか示せません。公開したコードでは記録を足してあります
- `frame-ancestors` と `Sec-Fetch-Dest` は Playwright の Chromium と WebKit で測りました。普段使いの Chrome と Safari では試していません
- cData の照合と、IP・端末ごと・設置先ごとの上限の効果は測っていません

## コード

検証用のサーバーとページ、手で押す版と Playwright 版、対策の計測版 (`src/protect.ts`)、計測の結果は [blog-examples](https://github.com/mohhh-ok/blog-examples/tree/main/2026/10-24-turnstile-cross-site-iframe) に置いてあります。Turnstile の widget と、自前ドメインを 127.0.0.1 に向ける設定と証明書があれば動きます。
