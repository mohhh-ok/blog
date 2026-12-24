---
title: "macOS 26 でターミナル配下の外付けボリュームが突然 Operation not permitted になる（設定は許可のまま）"
emoji: "💽"
type: "tech"
topics: ["macos", "ghostty", "terminal", "tcc", "claudecode"]
published: true
---

macOS 26.5.2 (25F84) のターミナル（Ghostty 1.3.1）で、外付けボリュームを触ると全部 `Operation not permitted` になりました。フルディスクアクセスの一覧からターミナルアプリの記録を消すと、再起動なしで戻りました。原因は特定できていません。

## 症状

ターミナルから起動したものは全部、外付けボリュームの一覧と読み書きができなくなります。zsh、`ls`、`mkdir`、`touch` のほか、AI コーディングエージェント、コンテナ管理ツール、パッケージマネージャなどの CLI も同じです。私は 2 回この状態に入り、1 回目は約 25 時間続きました。

- `ls /Volumes/EXTERNAL` が `Operation not permitted`
- `mount` にはマウント済みで出る
- `stat` は通る（メタデータは読める）
- AI コーディングエージェントの Claude Code で、コマンド実行を制限する sandbox を外しても同じ

同時に、設定画面の表示も変わります。

- システム設定 > プライバシーとセキュリティ > フルディスクアクセスに、ターミナルアプリがトグル OFF の状態で自動的に載る。ダイアログは出ない
- 「ファイルとフォルダ」でそのアプリを開くと、フォルダ別のトグル（ダウンロード、リムーバブルボリュームなど）が消えて、「フルディスクアクセス」の 1 行だけになる

![システム設定のプライバシーとセキュリティ「ファイルとフォルダ」で Ghostty.app を開いたところ。フォルダ別のトグルが並ばず、「フルディスクアクセス」の 1 行だけが表示されている](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/09-09-macos26-files-folders-ghostty-fda.webp)

`ls` まで拒否されるのは、macOS がターミナルから起動した子プロセスを、まとめてターミナルアプリの許可で判定するためです（責任プロセス）。確認して直す対象は、`ls` などの個々のコマンドではなく、ターミナルアプリの許可です。

## 見分け方

似た症状に遭遇したら、まず次のログ 2 本で同じ症状かどうかを確かめるのがよいと思います。`log` は zsh の組み込みと衝突するので、`/usr/bin/log` で呼びます。

```
ls /Volumes/EXTERNAL            # Operation not permitted
mount | grep EXTERNAL           # 載っている

/usr/bin/log show --last 10m --style compact \
  --predicate 'eventMessage CONTAINS "System Policy:" AND eventMessage CONTAINS "/Volumes/EXTERNAL"'

/usr/bin/log show --last 10m --info --style compact \
  --predicate 'subsystem == "com.apple.TCC" AND eventMessage CONTAINS "RemovableVolumes" AND eventMessage CONTAINS "Handling access request"'
```

次の 2 つがそろえば、この記事の症状です。

- 前者に `System Policy: ls(12345) deny(1) file-read-data /Volumes/EXTERNAL` の形の行が並ぶ
- 後者が `Allowed (User Consent)` になっている

許可の記録は残っているのに、カーネルが拒否し続けている、という食い違いです。1 回目は 25 時間で拒否の行が 18,070 行出ていました。拒否している間、多くのアクセスは tccd（プライバシーの許可を管理する仕組み TCC の常駐プロセス）への問い合わせすら発生せず、カーネル側で判定が完結しています。

## 直し方

ターミナルアプリのフルディスクアクセスの記録を、`tccutil`（許可の記録をリセットする標準コマンド）で消します。sudo も再起動もログアウトも要りません。

```
tccutil reset SystemPolicyAllFiles com.mitchellh.ghostty
```

`com.mitchellh.ghostty` は Ghostty の bundle id（アプリの識別子）です。他のターミナルを使っているなら置き換えてください。bundle id は `osascript -e 'id of app "iTerm"'` のようにアプリ名から引けます。

設定画面で直すなら、フルディスクアクセスの一覧で、勝手に載ったターミナルアプリの行を「−」で削除します。私の環境では、削除の 4 秒後に読み書きが戻りました。tccd のログには `TCCAccessResetInternal` と `TCCDEvent: type=Delete, service=kTCCServiceSystemPolicyAllFiles` が出ます。`tccutil` でも同じイベントが出ることを確認しています。

ほかに、次の 2 つでも戻ることがあります。

- 別のアプリ宛ての「リムーバブルボリュームへのアクセス」ダイアログを許可したら、3 秒後に戻った。これは偶然見つけたもので、TCC への書き込みで古い判定が捨てられるのだと推定している
- Ghostty の discussion では、ターミナルアプリを Cmd+Q して起動し直すのも有効だと報告されている

## 分かっていないこと

引き金は確定していません。また同じ状態に入ったら、同じ手順で戻すことになります。私が観測できたのは次の 2 件です。

- 1 回目は、`find / -maxdepth 6` が外付け上の `.Spotlight-V100` などを読んで拒否された 21 ms 後から、同じボリュームの通常のパスも拒否に変わった
- 2 回目は、ターミナル配下のプロセスが `~/Documents`（過去にダイアログで拒否したフォルダ）で拒否された 24 秒後に始まった

フルディスクアクセスの一覧に自動で載るのは、フルディスクアクセスでしか読めない場所へアクセスした瞬間です。次の場所がそれに当たります。

- 外付け上の `.Spotlight-V100` `.Trashes` `.DocumentRevisions-V100` `.TemporaryItems`
- `~/Library/Application Support/com.apple.TCC/TCC.db`（許可の記録が入ったデータベース）

このとき tccd のログには `Service kTCCServiceSystemPolicyAllFiles does not allow prompting; recording denied.` が出ます。ただし、同じ形の拒否（TCC.db の読み取り失敗）が起きても壊れなかった例が 1 件あるので、これだけが条件ではありません。

Ghostty の discussion はメモリ圧迫を引き金と推定していますが、私の 2 回はそれと一致しません。2 回とも、拒否が始まる前にメモリ圧迫による強制終了（memorystatus のログ）はありませんでした。

Apple がこの挙動を認めた記録も見つけられていません。

## 仕様との乖離

Apple の文書は、フルディスクアクセスとフォルダ別の許可を別々の項目として書いていますが、私の環境では次の 2 つが起きました。

- フルディスクアクセスの一覧に載っただけ（トグルは OFF）で、設定画面からフォルダ別の許可が見えなくなる。許可自体は残っていて、tccd のログでも `kTCCServiceSystemPolicyRemovableVolumes`（リムーバブルボリュームの許可）の判定は Allowed のままだった
- ログでは許可されているのに、カーネルが拒否し続ける

[Apple Platform Security ガイドの「Controlling app access to files」](https://support.apple.com/guide/security/controlling-app-access-to-files-secddd1d86a6/web)は、"Full internal storage access"（フルディスクアクセス）と "Files and folders"（デスクトップ、書類、ダウンロード、ネットワークボリューム、リムーバブルボリュームを含む）を別々の項目として書いています。片方がもう片方を含むとか、優先順位があるといった記述はありません。サポート記事の [Control access to files and folders on Mac](https://support.apple.com/guide/mac-help/mchld5a35146/mac) と [Full Disk Access](https://support.apple.com/en-us/guide/mac-help/mchl211c911f/mac) も、互いに言及していません。

私の環境では、フォルダ別のトグルが消えていても、tccd のログの判定は Allowed のままで、許可自体は残っていました。

## 既存の報告

上の 4 件は設定画面の表示の話、下の 2 件がアクセスできなくなる話です。読み書きできずに困っているなら、下の 2 件が近い報告です。

| 出典 | 内容 |
|---|---|
| [Eclectic Light Company 2026-04-15](https://eclecticlight.co/2026/04/15/privacy-which-folders-are-protected-in-tahoe/) | テストアプリが個別の Files & Folders（ファイルとフォルダ）ではなくフルディスクアクセス一覧に自動追加された。フルディスクアクセスは付与されておらず、一覧から削除すると個別の Files & Folders が表示された |
| [Eclectic Light Company 2026-04-08](https://eclecticlight.co/2026/04/08/privacy-files-folders-or-full-disk-access/) | フルディスクアクセスが無い場合に Files & Folders の個別設定が適用される、という実地検証 |
| [MacPowerUsers Talk 2026-03-30](https://talk.macpowerusers.com/t/my-full-disc-access-files-folders-settings-views-seem-to-contradict-each-other-re-fda-privileges-macos-26/44841) | Files & Folders でフルディスクアクセスがグレー表示になる |
| [Lapcat Software 2026-07](https://lapcatsoftware.com/articles/2026/7/12.html) | フルディスクアクセスが OFF の Terminal / Xcode が、Files & Folders 側ではフルディスクアクセスありと表示される |
| [ghostty-org/ghostty discussion #12947](https://github.com/ghostty-org/ghostty/discussions/12947) | 拒否しているのはカーネルの Sandbox の System Policy であって、TCC ではない。TCC.db は authValue=2（許可）のまま。外付け APFS 4 台が同時に Ghostty 配下だけで読み書き不能 |
| [anthropics/claude-code issue #58952](https://github.com/anthropics/claude-code/issues/58952) | Tahoe 26.x で、ターミナルとそこから起動したプロセスが `~/Documents` にアクセスすると EPERM（`Operation not permitted` のエラー番号）になる |
