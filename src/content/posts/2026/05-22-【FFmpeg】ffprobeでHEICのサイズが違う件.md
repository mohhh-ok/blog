---
title: "【FFmpeg】ffprobeでHEICのサイズが違う件"
pubDate: 2026-05-22
categories: ["動画"]
---

こんにちは、フリーランスエンジニアのmohです。

ffprobeでHEICファイルのサイズ（幅と高さ）を取ろうとしたところ、実サイズと違う512x512が返ってきました。原因は、HEICのgridという仕様です。FFmpeg 7.0以降なら、`-show_stream_groups`を使うと実サイズが取れます。

## 正しい取り方（FFmpeg 7.0+）

ffprobeに`-show_stream_groups`を付けます。次の例では、結果のJSONを`jq`コマンドで絞り込みます。

```sh
ffprobe -v error -of json -show_stream_groups test.HEIC \
  | jq -r '.stream_groups[0].components[0] | "\(.width)x\(.height)"'
# → 4032x3024
```

`jq`を使わない場合は、`-show_entries`でフィールドを絞ります。

```sh
ffprobe -v error \
  -show_entries 'stream_group=index,id,type:stream_group_component=width,height,nb_tiles,coded_width,coded_height' \
  -of default=noprint_wrappers=1 \
  test.HEIC
# index=0
# id=0x31
# type=Tile Grid
# nb_tiles=48
# coded_width=4096
# coded_height=3072
# width=4032
# height=3024
```

## 実サイズと違う例

使ったのはFFmpeg 8.1.1です。最初は以下のコマンドでサイズを取ろうとしました。

```sh
ffprobe -v error -select_streams v:0 \
  -show_entries stream=width,height -of csv=p=0 test.HEIC
```

結果は512x512で、実サイズと違います。試しに他のツールでも見てみると、こちらは実サイズが返ってきました。

```sh
sips -g pixelWidth -g pixelHeight test.HEIC
# → pixelWidth: 4032 / pixelHeight: 3024

magick identify -format "%wx%h\n" test.HEIC
# → 4032x3024
```

同じように他のツールと結果が食い違うなら、上の取り方に替えてください。

## 原因

HEICのgridという仕様のため、最初のコマンドでは実サイズが取れません。実サイズを取るには、上のように`-show_stream_groups`を使います。
