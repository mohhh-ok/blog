---
title: 【Web開発】実機テストを楽にするngrok
pubDate: 2026-01-11
categories: ["開発"]
---

こんにちは、フリーランスエンジニアのmohです。

開発中のWebサイトをスマホの実機でテストするために、ngrokを使ってみました。ngrokを起動すると、PCの開発サーバーにつながる公開URLが表示され、スマホのブラウザで開けます。ただし、URLを知っている人は誰でもアクセスできるので、認証などの制限も必要です。

## 実機テストの手順

ngrokは、開発サーバーをそのまま楽に公開できるツールです。準備ができていれば、次の流れでテストできます。

1. ローカルで開発サーバーを起動します
2. 別のターミナルでngrokを起動します
3. 表示されたForwarding URL（公開用のURL）をスマホのブラウザで開きます
4. 実機でテストを行います

公開する前に、後述の「アクセスの制限」も確認してください。

## インストールと起動

まず、公式サイトでアカウントを登録し、指示に従ってインストールします。

https://ngrok.com/

```sh
brew update
brew install ngrok
ngrok config add-authtoken YOUR_AUTH_TOKEN
```

次に、ngrokを実行します。

```sh
ngrok http 80
```

以下の表示になりました。

```sh
ngrok                                                                                                                     (Ctrl+C to quit)
                                                                                                                                          
🚪 One gateway for every AI model. Available in early access *now*: https://ngrok.com/r/ai                                                
                                                                                                                                          
Session Status                online                                                                                                      
Account                       YOUR_ACCOUNT (Plan: Free)                                                                          
Version                       3.34.1                                                                                                      
Region                        Japan (jp)                                                                                                  
Latency                       22ms                                                                                                        
Web Interface                 http://127.0.0.1:4040                                                                                       
Forwarding                    https://xxx-yyy-zzz.ngrok-free.dev -> http://localhost:80                             
                                                                                                                                          
Connections                   ttl     opn     rt1     rt5     p50     p90                                                                 
                              0       0       0.00    0.00    0.00    0.00                                                 
```

アカウントごとに割り当てられたURLが、ローカルのポート80番につながっています。

## 開発サーバー別の起動

実際の開発では、フレームワークやツールが使うポートを指定してngrokを起動します。

### Next.jsの場合

```sh
# Next.jsのデフォルトポート3000を公開
ngrok http 3000
```

### Viteの場合

```sh
# Viteのデフォルトポート5173を公開
ngrok http 5173
```

### Reactの場合（Create React App）

```sh
# Create React Appのデフォルトポート3000を公開
ngrok http 3000
```

## アクセスの制限

公開したURLには、基本的に何かしらの制限をかける必要があります。生成されたURLを知っている人は、誰でもアクセスできるためです。無料プランの場合、起動するたびに同じURLになるようです。URLは意味のある文字列で構成されているため、辞書攻撃（単語を組み合わせて試す攻撃）で特定される懸念もあります。

### Basic認証

一番手軽なのは、ユーザー名とパスワードで制限するBasic認証ではないかと思います。公式のダッシュボードでは紹介されていませんが、下記の方法で使えます。

```sh
ngrok http 3000 --basic-auth="username:password"
```

Basic認証は、yaml形式の設定ファイルで指定する方法もあります。詳細は公式サイトをご確認ください。

### その他の認証

無料で使える認証は、2026年1月12日現在、以下とされています。手軽さで選ぶなら、前述のBasic認証が一番ではないかと思います。

- OAuth
- Webhook Verification
- JWT Validation
- IP Restrictions
- OpenID Connect
- その他

## 通信内容の確認

実機での表示や動作がおかしいときは、Web Interface（通信内容を見られる画面）がデバッグに役立ちます。ngrokを起動すると、`http://127.0.0.1:4040`でWeb Interfaceが利用でき、以下の情報を確認できます。

- リクエストとレスポンスの詳細
- ステータスコード
- リクエストヘッダー
- レスポンスボディ

## シミュレータとの使い分け

スマホアプリ開発やレスポンシブデザインの確認では、実機での動作確認は必須だと考えています。実機テストには、次のメリットがあります。

- シミュレータでは再現できない部分でも確実なテストができる
- シミュレータよりも端末を操作しやすい
- シミュレータよりもパフォーマンスが良い

一方、テストできるのは手持ちの実機だけです。手元にない端末は、iPhoneやAndroidなどのシミュレータで確認する方法があります。ただし、マウスでスマホやタブレットを操作したり、いつもと違うキーボード配列で文字を打ったりと、なかなか大変です。

## 料金プランの選択

ngrokは無料プランでも十分に実用的です。頻繁に使用する場合は、有料プランも検討する価値があるでしょう。
