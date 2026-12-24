---
title: 【AI格闘記】Cloud RunでApplication exec likely failed
pubDate: 2026-01-06
categories: ["AI"]
description: Cloud Runへのデプロイで発生した「Application exec likely failed」エラーと、AIが生成したコードに潜む落とし穴の記録
---

こんにちは、フリーランスエンジニアのmohです。

Cloud Runへのデプロイが、`Application exec likely failed`というエラーで失敗し続けました。原因は、M2 MacでビルドしたARM64用のDockerイメージを送っていたことでした。ビルドをGoogle Cloud上で行うように直して、解決しました。

## エラーの原因

Cloud Runのログに具体的なエラーメッセージはほとんど出ず、手がかりになったのは次の一文でした。

```
Application exec likely failed
```

探してみると、同じエラーの質問がStack Overflowにありました。

https://stackoverflow.com/questions/69898865/google-cloud-run-failing-with-application-exec-likely-failed-error

これによると、Dockerイメージをビルドする環境と動かす環境で、CPUの種類（アーキテクチャ）が違うと出るエラーのようです。具体的には、M1/M2 MacなどのARM64でビルドしたイメージを、Cloud Run（AMD64/x86_64）で実行しようとすると発生するとのこと。

私のデプロイスクリプトは、下記のようになっていました。

```sh
# Dockerイメージをビルド
echo ""
echo "4. Dockerイメージビルド..."
docker build --no-cache -t ${IMAGE_NAME}:latest .
```

完全にローカル（M2 Mac）でビルドしてプッシュしていました。これではARM64のイメージがCloud Runに送られてしまいます。

## 直し方

以下のように修正して終わりました。

```sh
# Dockerイメージをビルド（Cloud Buildを使用してプラットフォーム問題を回避）
echo ""
echo "4. Dockerイメージビルド（Cloud Buildを使用）..."
gcloud builds submit --tag ${IMAGE_NAME}:latest .
```

`gcloud builds submit`は、ビルドをGoogle Cloud上で行うコマンドです。手元のマシンの種類に関係なく、Cloud Runに合ったAMD64のイメージが生成されます。

## 気づくまでの経緯

もともとは、指定サイトの更新チェックをする自分用のプログラムを、Google Compute Engineで定期的に動かしていました。Compute Engineは常時起動で、地味にコストがかかります。同じ所で動かしていたブログをGithub Pagesに移したのを機に、実行時だけ課金されるCloud Runへ移行しようとした次第です。使わない時は課金されないので、定期実行のバッチ処理には最適な選択肢です。

自分用のツールなので、作業はClaude Sonnet 4.5にまかせて、ステップごとに実装させました。

- Hono（Webフレームワーク）への移行、コード修正
- Dockerfileの作成
- デプロイスクリプトの生成

ローカルでのDockerテストは問題なく動作していたため、完全に油断していました。ところが、なぜか一向にデプロイが成功しません。AIに直させて買い物へ行って、AIに直させてパンを食べて、そうこうしているうちに午前が終わろうとしています。

あきらめて、じっくりエラーを追うことにしました。ログ出力や、動作確認用のヘルスチェックエンドポイントを追加して、どこでエラーが出ているかを確認しようとします。Cloud RunでBun（JavaScriptの実行環境）を使うのは初めてだったので、ずっとそこを疑っていたのですが、違いました。

そこで冒頭のエラー文に注目し、Stack Overflowのページを見つけました。それでも最初は信じられませんでした。ビルドも`gcloud`コマンドを使ってGoogle Cloud上で行われていると思い込んでいたからです。いやいやまさかと思いながら、AIにこのURLを渡してみました。すると

```
AI: 「まさにこれです！」
```

は？何を言ってるんだこのバカAIは。待てよ、いやまさか。慌ててデプロイスクリプトを確認し、ようやくローカルでビルドしていたことに気づきました。

## AIとの前提のずれ

人が当たり前だと思っている前提は、AIにとっては違っていたりします。

### 私の中での暗黙の前提

- Google Cloudへのデプロイなら当然`gcloud`コマンドを使うだろう
- クロスプラットフォームの問題は自動的に考慮されるだろう
- ベストプラクティスに従った実装をしてくれるだろう

### 実際のAIの判断

- Dockerのビルドは`docker build`が最も一般的
- ローカルでビルドしてプッシュするのがシンプル
- 特に指示がなければ標準的な方法を選択

前提のずれは人同士でも起こりますが、どうもAIに対しては過剰な期待感があるのかもしれません。私も、AIだからこれくらいは当たり前だろうと無意識に思っていたのでしょう。

改めて、AIは便利なツールではありますが、盲信してはいけないことを思い知らされた朝でした。
