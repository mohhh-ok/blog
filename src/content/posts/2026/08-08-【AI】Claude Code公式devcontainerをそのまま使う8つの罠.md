---
title: "【AI】Claude Code公式devcontainerをそのまま使う8つの罠"
pubDate: 2026-08-08
categories: ["AI"]
---

こんにちは、フリーランスエンジニアのmohです。

macOS で、公式の `.devcontainer` を使って Claude Code をコンテナに隔離してみました。現時点では、公式の `.devcontainer` と公式 feature（dev container に機能を足す部品）をそのまま使うと、起動すら通りません。動くまでに罠を8つ踏んだので、ログと対処を全部記録します。

## 結論

起動するだけなら罠1と罠2の対処が要ります。pnpm を使うなら、ホスト側のファイルを守るために罠5〜7も先に塞いでください。

| 罠 | 起きること | 対処 |
| --- | --- | --- |
| 1 | 消えたドメインのせいで起動に失敗する | 解決できないドメインは警告して飛ばす |
| 2 | 直したスクリプトが公式 feature に上書きされる | 起動のたびにコピーし直す |
| 3 | firewall のスクリプトを再実行するとハングする | 冒頭で通信の既定を許可に戻す |
| 4 | IP の重複登録でスクリプトが止まる | `ipset add -exist` を使う |
| 5 | ホストの `node_modules` が壊れる | named volume を被せる |
| 6 | pnpm の store がホストに漏れる | `.pnpm-store` にも named volume を被せる |
| 7 | `pnpm-lock.yaml` がホストと食い違う | pnpm の版を固定し、`--frozen-lockfile` を付ける |
| 8 | ログインが「Invalid code」で失敗する | `~/.claude` の所有者を直す |

## 導入の手順

1. 対処済みのファイル一式（devcontainer.json / Dockerfile / パッチ済み init-firewall.sh）を [blog-examples](https://github.com/mohhh-ok/blog-examples/tree/main/2026/08-08-claude-code-devcontainer) から取る
2. `myapp` を自分のプロジェクト名に置換する

pnpm プロジェクトなら、これでそのまま使えるはずです。自分の `.devcontainer` を直す場合は、該当する罠の節を見てください。feature や上流スクリプトの更新で状況は変わり得ます。

## 構成と日常の操作

- コードはホストと bind mount で共有し、誤削除や誤コマンドの範囲をコンテナ内に限定する
- 公式の `init-firewall.sh` で、外への通信先を許可リストにある所だけに制限する
- VS Code は使わず、[devcontainer CLI](https://github.com/devcontainers/cli) で完結させる

![構成図。macOSホストとdev containerをbind mountで接続し、node_modules・.pnpm-store・~/.claudeをnamed volumeで分離、出口にegress firewall。罠1〜8の発生位置を注記](./08-08-claude-devcontainer-architecture.svg)

日常の操作は2コマンドです。

```sh
pnpm dlx @devcontainers/cli up --workspace-folder .
pnpm dlx @devcontainers/cli exec --workspace-folder . claude
```

`devcontainer.json` は、Docker が直接解釈するものではありません。feature の解決や、postCreate（コンテナ作成時の処理）と postStart（起動時の処理）の実行には、別にクライアントが必要です。VS Code 拡張はその1つにすぎないので、CLI だけで全部できます。

## 隔離で防げる範囲

用途は「自分のリポジトリで事故範囲を限定する」までです。「コンテナに閉じ込めたから何をさせても安全」は成立しません。

公式の構成は、事故範囲の限定に加えて、`--dangerously-skip-permissions`（全許可の無人運転）を安全に回すことを狙ったものです。それでも次の限界があります。

- **ファイル**: ワークスペースへの書き込みはホストに反映されます。`devcontainer.json` 自体の書き換えや、ホスト側で実行されるもの（git hooks、ビルド成果物）を経由した実質的な脱出は防げません。公式ドキュメントが「trusted repositories でのみ使え」と警告しているのはこのためです
- **通信**: 許可リストは、ドメインを解決した時点の IP で効きます。そのため、許可したドメインと同じ IP で配信されている別ドメインも通ります。DNS（udp 53）は無条件許可なので、DNS トンネリングも防げません

firewall は「悪意あるコードを確実に封じる壁」ではなく、「事故とうっかり持ち出しを防ぐ層」です。

公開後のセキュリティレビューを受けて、blog-examples の最終形には2つのパッチを追加済みです。1つは、スクリプトが途中で失敗しても、通信を全開放したまま止まらないようにするものです。もう1つは、任意ホストへの SSH（port 22）の全許可を削除するものです。

私が隔離を試したのは、エージェントに任せる作業が増えてきたからです。AI エージェントによるディスク消去や本番 DB 消去の話はよく聞きます。しかし、たとえば Claude Code なら Auto Mode Classifier という機能が有効だったかどうかなど、情報がよく分からないこともあります。これがはっきりしないと、どうも対策を練りようがありません。それでも備えるに越したことはないと考えました。

## firewall の罠

### 罠1: 起動の失敗

公式の `init-firewall.sh` は現在、誰が使っても失敗します。許可リストに直接書かれた `statsig.anthropic.com` が、現在 NXDOMAIN（ドメインが存在しないという応答）になるためです。ドメインを管理する側の DNS サーバーによる応答で、複数の DNS サーバーで確認しました。

スクリプトは1ドメインでも解決に失敗すると `exit 1` します。そのため postStart が必ず失敗し、コンテナが使えません。

```
Resolving statsig.anthropic.com...
ERROR: Failed to resolve statsig.anthropic.com
postStartCommand from devcontainer.json failed with exit code 1.
```

対処は「解決できないドメインは警告してスキップ」です。失敗しても余計に塞ぐ側に倒れるので、安全性は落ちません。

```bash
if [ -z "$ips" ]; then
    echo "WARN: Failed to resolve $domain - skipping (stays blocked)"
    continue
fi
```

### 罠2: パッチの上書き

罠1のパッチを Dockerfile の `COPY` でイメージに入れても、効きません。あとのビルド段階で claude-code feature（v1.0.5）が、未パッチ版を同じパス `/usr/local/bin/init-firewall.sh` にインストールするからです。

```
Optional network firewall script installed at /usr/local/bin/init-firewall.sh
```

このインストールを無効化するオプションはなく、順序の関係で `COPY` は必ず負けます。postStart で毎回 cp し直してください。

```json
"postStartCommand": "sudo cp .devcontainer/init-firewall.sh /usr/local/bin/init-firewall.sh && sudo /usr/local/bin/init-firewall.sh"
```

### 罠3: 再実行時のハング

許可リストを更新し、起動中のコンテナでスクリプトを再実行するとハングします。

初回の実行で、外向きの通信は既定で遮断（OUTPUT ポリシーが DROP）になっています。再実行すると、許可のルールと IP の一覧だけが先に消えます。その状態で GitHub の IP range を `curl` で取りに行くため、外に出られません。

ルールを消した直後に、ポリシーを ACCEPT に戻す3行を足せば再実行できます。最後に DROP を張り直すのは従来どおりです。

```bash
iptables -P INPUT ACCEPT
iptables -P FORWARD ACCEPT
iptables -P OUTPUT ACCEPT
```

### 罠4: IP の重複登録

ログイン用のドメインを許可リストに足したところ、スクリプトがここで止まりました。

```
Adding 160.79.104.10 for claude.ai
ipset v7.22: Element cannot be added to the set: it's already added
```

`claude.ai` が `api.anthropic.com` と同じ IP に解決されたためです。IP の一覧に登録する `ipset add` は重複をエラーにするので、`set -e` で即終了します。`ipset add -exist` にすれば、重複しても止まりません。

ログイン用のドメインは、明示的に追加しておくべきです。公式スクリプトの許可リストには、OAuth ログインに必要な `claude.ai` / `claude.com` / `platform.claude.com` が入っていません。公式の [network-config ドキュメント](https://code.claude.com/docs/en/network-config)には必要ドメインとして記載があるので、リファレンス実装側の欠落です。

今回の環境では、認証系の IP がたまたま `api.anthropic.com` と同じだったため、追加前もログインが通っていました。経路が変われば黙って壊れます。

## pnpm の罠

### 罠5: node_modules の破損

コンテナ内で `pnpm install` すると、ホスト macOS 側の `node_modules` が壊れます。共有しているワークスペースに、Linux 用バイナリ（esbuild や rolldown の platform package）が書き込まれるためです。逆も同じです。

`node_modules` だけ、named volume（Docker が管理する保存場所）を被せるのが定石です。コンテナからの書き込みは volume に入り、ホストには届きません。

```json
"mounts": [
  "source=myapp-node-modules,target=${containerWorkspaceFolder}/node_modules,type=volume"
]
```

### 罠6: store の漏れ

ホストのリポジトリに、数百MBの `.pnpm-store/` が出現しました。コンテナ内の pnpm が、store（パッケージの保存場所）をワークスペース直下に作ったためです。

これは設定では防げませんでした。`npm_config_store_dir` で store を volume 側に向けると、パッケージの中身は指定どおり volume に入りました。しかし索引のファイル（SQLite の index.db）だけは、ワークスペース直下の `.pnpm-store/` に書かれ続けました。環境変数を明示して `pnpm store path` を実行しても、ワークスペースのパスが返ることを実測済みです。pnpm 10.25 では、この経路に設定が効いていません。

そこで `.pnpm-store` のパス自体に named volume を被せ、何を書こうとしてもホストに届かないようにします。

```json
"source=myapp-pnpm-store,target=${containerWorkspaceFolder}/.pnpm-store,type=volume"
```

### 罠7: lockfile の食い違い

postCreate で `corepack prepare pnpm@latest --activate` とすると、ホストと違うメジャー版の pnpm が入ることがあります。私の場合、ホストは 10.25、コンテナは 11.17 になりました。

pnpm 11 は `package.json` の `pnpm.overrides` を無視します（10.25 は警告付きで適用）。そのためコンテナ側の install が、`pnpm-lock.yaml` から overrides 由来のエントリを消し、ホストと食い違う lockfile ができ上がります。

対処は2段です。まず標準の `packageManager` フィールドで、ホストとコンテナの版をそろえます。

```json
{ "packageManager": "pnpm@10.25.0" }
```

次に postCreate の自動 install を `--frozen-lockfile` にして、コンテナ作成時に lockfile が書き換わらないようにします。

`CI=true` は、volume に残った古い `node_modules` を pnpm が作り直すときの確認プロンプト対策です。postCreate の自動 install には確認に答える端末がないので、付けないと `ERR_PNPM_ABORTED_REMOVE_MODULES_DIR_NO_TTY` になります。

```json
"postCreateCommand": "sudo chown node:node node_modules .pnpm-store && sudo chown -R node:node /home/node/.claude && sudo corepack enable && CI=true pnpm install --frozen-lockfile"
```

## 権限の罠

### 罠8: ログインの失敗

dev container で「OAuth error: Invalid code」を見たら、まず `~/.claude` の書き込み権限を疑ってください。

私は、コンテナを再作成してもログイン状態が残るように、公式ドキュメントどおり `~/.claude` を named volume にしました。ところが `/login` が何度やっても失敗します。

```
OAuth error: Invalid code. Please make sure the full code was copied
```

コードのコピーミスを疑うメッセージですが、本当の原因は同じ画面に出ていたこちらでした。

```
Command failed: EACCES: permission denied, mkdir '/home/node/.claude/session-env'
```

named volume は、初回は root 所有で作られます。そのため `node` ユーザーの Claude Code がログイン状態を書き込めず、それが「Invalid code」と報告されていました。firewall が認証をブロックしている可能性も疑いましたが、コンテナ内から認証ドメインへの疎通を実測し、無関係と確認しました。

`chown` 一発で解決し、以後は再作成してもログイン不要です。この処理は、罠7の postCreate のコードに組み込み済みです。

## 原因の内訳

- **主犯: 公式リファレンス実装の風化**（罠1〜4、ログイン用ドメインの欠落、罠8のドキュメント不備）。DNS から消えたドメインが残り、誰が使っても起動に失敗する状態が放置されています。ドキュメントとの食い違いもあります
- **従犯: pnpm 10→11 の過渡期**（罠6・7）。罠5も pnpm の罠ですが、過渡期に限らない一般的な問題です。特に罠6は設定で防ぎようがなく、volume で蓋をする以外にありませんでした
- **無罪: devcontainer の仕様と CLI**。変数の展開・named volume・postCreate などの処理・`--remove-existing-container` は、すべて仕様どおり動きました。Claude Code 本体もほぼ無罪で、有罪なのは書き込み権限のエラー（EACCES）を「Invalid code」と報告するメッセージだけです

「よく使われている公式サンプル」の罠は誰かが先に踏んでいますが、「めったに使われない公式サンプル」では自分が最初の踏み手になります。今回はまさにそれでした。8つ全部に再現手順と原因が付いたので、[blog-examples](https://github.com/mohhh-ok/blog-examples/tree/main/2026/08-08-claude-code-devcontainer) にパッチ済みの最終形として固めてあります。

なお、構築作業と本記事の下書きは Claude Code 自身にやらせ、私が確認・修正しています。
