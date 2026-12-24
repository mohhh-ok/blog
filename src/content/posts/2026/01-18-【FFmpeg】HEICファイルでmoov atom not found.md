---
title: "【FFmpeg】HEICファイルでmoov atom not found"
pubDate: 2026-01-18
categories: ["動画"]
---

こんにちは、フリーランスエンジニアのmohです。

HEICファイルをFFprobe（動画や画像の情報を調べる、FFmpeg付属のコマンド）で読み込もうとしたところ、`moov atom not found`のエラーになりました。原因は、FFmpegが7.0より古く、HEICに対応していなかったことの可能性が高いです。FFmpegを7.0.2に替えたところ、エラーはなくなりました。

## エラーの内容

```sh
Command failed with exit code 1: ffprobe -v error -select_streams 'v:0' -show_entries 'stream=width,height' -of json /tmp/xxx

[mov,mp4,m4a,3gp,3g2,mj2 @ 0x5579293bf100] moov atom not found
```

HEICファイルは画像ですが中身はmp4だそうで、エラーに出ているmoov atomは、ファイルの後ろに入っています。

このエラーは、テストコードを書くチャンスだ。やっほう（棒読み）。早速該当ファイルを突き止め、ローカルでのテストコードを書きました。しかしローカルでは成功してしまいます。同じファイルでも、環境によってエラーになったりならなかったりするわけです。

## 原因

FFmpegは7.0からHEIC対応になったようです。それより前はHEIC非対応とのことです。

> Support for HEIF/AVIF still images and tiled still images

https://raw.githubusercontent.com/FFmpeg/FFmpeg/master/Changelog

エラーが出た環境では、Dockerイメージの`node:lts-slim`に`apt-get`でFFmpegをインストールしていました。このFFmpegは、おそらく7より前のバージョンです。

## 直し方

`apt-get`をやめて、下記で配布されているFFmpegを使います。2026年1月18日現在、7.0.2となっています。

https://johnvansickle.com/ffmpeg/

```ts
// daggerを使用

const FFMPEG_URL = `https://johnvansickle.com/ffmpeg/releases/ffmpeg-release-amd64-static.tar.xz`;

// ...
.withExec(["wget", FFMPEG_URL, "-O", "/tmp/ffmpeg.tar.xz"])
.withExec(["tar", "xf", "/tmp/ffmpeg.tar.xz", "-C", "/tmp", "--strip-components=1"])
.withExec(["mv", "/tmp/ffmpeg", "/usr/local/bin/"])
.withExec(["mv", "/tmp/ffprobe", "/usr/local/bin/"])
.withExec(["chmod", "+x", "/usr/local/bin/ffmpeg", "/usr/local/bin/ffprobe"])
.withExec(["rm", "-rf", "/tmp/ffmpeg*"])
// ...
```

これで該当エラーがなくなりました。

ビルド時間が長くなることを懸念していたのですが、Claude様によると`apt-get`と大して変わらないそうですので、安心して移行しました。

## バージョンの選び方

HEICを扱うなら、FFmpegは`apt-get`で入れるのではなく、せめて7以上を使うのがいいですね。ただしv7.1.1は回転に関するバグがあるので避け、上記の7.0.2か、あるいは最新の8系が良いのではないかと思います。
