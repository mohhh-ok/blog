---
title: 【Sharp】HDRのAVIF読み込みでBitstream not supported by this decoder
pubDate: 2026-01-01
categories: ["Node.js"]
---

こんにちは、フリーランスエンジニアのmohです。

Node.jsの画像処理ライブラリ「Sharp」でAVIF画像を変換しようとしたところ、エラーが発生しました。画像は10-bitでした。原因は、ビルド済みで配布されているSharp（プリビルドバイナリ）が、10-bit以上のAVIFの読み込みに対応していないことでした。10-bitのAVIFを読み込むには、FFmpegやImageMagickを使う必要があります。

## エラーの内容

メタデータの取得は成功し、実際の変換処理でエラーになります。以下のコードで再現できます。

```ts
import sharp from "sharp";

const TEST_FILE = "test.avif";

async function test() {
  try {
    const metadata = await sharp(TEST_FILE).metadata();
    console.log("Metadata:", metadata);
    
    // リサイズして別ファイルに出力
    await sharp(TEST_FILE).resize(100, 100).toFile("converted.avif");
    console.log("変換完了");
  } catch (error) {
    console.error(error);
  }
}

test();
```

メタデータは正常に取得できます。

```js
Metadata: {
  format: "heif",
  width: 416,
  height: 740,
  space: "rgb16",
  channels: 3,
  depth: "ushort",
  isProgressive: false,
  isPalette: false,
  bitsPerSample: 10,  // ← 10-bitであることに注目
  pages: 1,
  pagePrimary: 0,
  compression: "av1",
  hasProfile: false,
  hasAlpha: false,
  autoOrient: {
    width: 416,
    height: 740,
  },
}
```

しかし、変換処理でエラーが発生します。

```sh
error: test.avif: bad seek to 13948
test.avif: bad seek to 13921
test.avif: bad seek to 13917
heif: Invalid input: Unspecified: Bitstream not supported by this decoder (2.0)
```

メタデータが取れても、変換できるとは限りません。

## 原因

プリビルドのSharpが対応しているAVIFは、8-bit depth（ビット深度）のみです。公式ドキュメントには次のように書かれています。

> Prebuilt binaries limit AVIF support to the most common 8-bit depth.

参考: [Sharp Changelog v0.28.0](https://sharp.pixelplumbing.com/changelog/v0.28.0/)

関連issue: https://github.com/lovell/sharp/issues/2688

## 画像の確認方法

ビット深度は、画像の詳細を表示する`heif-info`コマンドで確認できます。

```sh
% heif-info -d test.avif | grep bit
| | | bits_per_channel: 10,10,10
| | | high_bitdepth: 1
| | | twelve_bit: 0
```

今回の画像は10-bitでした。手元の画像も10-bit以上なら、プリビルドのSharpでは読み込めません。

## 対処法

10-bitのAVIFは、Sharpの代わりに、10-bitに対応しているFFmpegやImageMagickで変換します。

## 10-bit出力の対応状況

2024年3月リリースのv0.33.3から、10-bit/12-bit AVIFの**出力**には対応しています（[PR #4036](https://github.com/lovell/sharp/pull/4036)）。

```ts
// v0.33.3以降で使用可能
await sharp(input)
  .avif({ bitdepth: 10 })  // または 12
  .toFile(output);
```

ただし、対応したのは**出力のみ**で、入力は未対応のようです。v0.33.3に上げても、今回のエラーの解決にはなりません。

また、プリビルドバイナリは出力も8-bitのみです。10-bitや12-bitで出力するには、`--build-from-source`を付けてソースからビルドする必要があるようです。

iPhoneが標準で10-bit撮影する時代に、Sharpの入力対応が待たれます。
