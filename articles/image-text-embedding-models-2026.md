---
title: "画像とテキストのEmbeddingで最適なモデルを探る（2026年4月）"
emoji: "🧭"
type: "tech"
topics: ["ai", "embedding", "rag", "llm", "マルチモーダル"]
published: true
---

画像とテキストを一緒に検索するためのEmbedding（ベクトル化）モデルを、公開されているベンチマークで比べました。総じて良さそうなのは、Qwen3-VL-2B、Gemini Embedding 2、Voyage Multimodal 3.5の3つです。私が自分で測った結果ではなく、Milvus（ベクトルデータベース）のページにある値を読み解いたものです。

## 結論

- **自前で運用するなら**: Qwen3-VL-2B。画像とテキストの比較で最も高いスコアでした
- **Google Cloudを利用しているなら**: Gemini Embedding 2。すぐに導入できます
- **無難に行くなら**: Voyage Multimodal 3.5かもしれません

Jina CLIP v2は、この3つの次です。

## 各モデルの特徴

### Qwen3-VL-2B
オープンソースなので、自前のインフラか、GPU付きのクラウドで運用する形になるかと思います。外部のAPIにデータを送らずに済みます。一方、開発元が中国企業である点は、地政学的リスクとして考慮する必要があります。

### Gemini Embedding 2
Vertex AIやGemini APIから呼び出すだけで使え、インフラの管理が不要です。既にGoogle Cloudを利用している環境であれば、すぐに導入できます。

2026年4月5日現在はパブリックプレビュー版でした。（追記: 2026年4月下旬にGA・一般提供となりました）

### Voyage Multimodal 3.5
Voyage AIのAPIとして利用します。

### Jina CLIP v2 / Jina Embeddings v4
Jinaはオープンソースで提供されており、APIも利用可能です。

## テキストと画像の比較

画像で探すなら、まず見るのはこの表です。テキストのみならず、画像なども入力として扱える「マルチモーダルモデル」を比べています。

![マルチモーダルEmbeddingモデル選定マップ（2026年4月）](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/04-05-multimodal-embedding-models.svg)

テキストと画像を同じベクトル空間に埋め込んだ結果は、下記のとおりです。

| モデル | スコア (R@1) | Modality Gap | パラメータ数 |
|--------|-------------|--------------|------------|
| Qwen3-VL-2B | 0.945 | 0.25 | 2B（オープンソース）|
| Gemini Embedding 2 | 0.928 | 0.73 | 非公開（クローズド）|
| Voyage Multimodal 3.5 | 0.900 | 0.59 | 非公開（クローズド）|
| Jina CLIP v2 | 0.873 | 0.87 | 約1B |
| CLIP ViT-L-14（2021基準） | 0.768 | 0.83 | 428M |

Qwen、Gemini、Voyageの3強で、Jina CLIP v2が後に続いています。VoyageはGeminiよりModality Gapが小さいのに、スコアでは負けています。スコアが低い原因は、Modality Gap以外にありそうです。

## 次元数を落とした時の性能

ベクトルの次元数を減らしても、mxbai-embed-large以外はおおむね、それほど劣化しないようです。これには、MRL（Matryoshka Representation Learning、次元数を切り落としても使えるようにする学習方法）で訓練されているかどうかも重要なようです。

テキストのみの比較で画像は含まれていないため、画像も扱う場合はあくまで参考程度です。

| モデル | ρ（フル次元） | ρ（256次元） | 劣化率 |
|--------|------------|------------|--------|
| Voyage Multimodal 3.5 | 0.880 | 0.874 | 0.7% |
| Jina Embeddings v4 | 0.833 | 0.828 | 0.6% |
| mxbai-embed-large | 0.815 | 0.795 | 2.5% |
| nomic-embed-text | 0.781 | 0.774 | 0.8% |
| OpenAI 3-large | 0.767 | 0.762 | 0.6% |
| Gemini Embedding 2 | 0.683 | 0.689 | -0.8% |

![256次元に切り詰めた時の性能劣化（MRL）](https://raw.githubusercontent.com/mohhh-ok/blog/main/src/content/posts/2026/04-05-mrl-dimension-reduction.svg)

表はフル次元の値の順に並んでいます。本来は劣化率でソートすべきではないかと思いますが、意図はわかりません。

劣化率で言えば、Gemini Embedding 2が最も優秀です。マイナスになっているのは、誤差の範囲かと思います。フル次元の値が低い理由ははっきりしませんが、テストの種類が影響した可能性があります。

## 総合評価

言語をまたぐ検索なども含めて選ぶなら、この表が目安になります。ここまでに紹介しなかった指標も含めた総合評価です。

| モデル | Cross-Modal | Cross-Lingual | Key Info | MRL ρ |
|--------|------------|--------------|----------|--------|
| Gemini Embedding 2 | 0.928 | 0.997 | 1.000 | 0.668 |
| Voyage Multimodal 3.5 | 0.900 | 0.982 | 1.000 | 0.880 |
| Jina Embeddings v4 | — | 0.985 | 1.000 | 0.833 |
| Qwen3-VL-2B | 0.945 | 0.988 | 1.000 | — |
| OpenAI 3-large | — | 0.967 | 1.000 | 0.760 |
| Cohere Embed v4 | — | 0.955 | 1.000 | — |
| Jina CLIP v2 | 0.873 | 0.934 | 1.000 | — |
| BGE-M3 | — | 0.940 | 0.973 | 0.744 |
| mxbai-embed-large | — | 0.120 | 0.660 | 0.815 |
| nomic-embed-text | — | 0.154 | 0.633 | 0.780 |

Gemini Embedding 2のMRL ρは、前の表のフル次元の値（0.683）と違いますが、ミスかもしれません。

## 参考にしたベンチマーク

この記事の値は、Milvusのページにある CCKM（Cross-modal, Cross-lingual, Key information, MRL）のものです。元の値を確かめたい場合は、こちらをご覧ください。

https://milvus.io/ja/blog/choose-embedding-model-rag-2026.md

一般的なEmbeddingのベンチマークは、以下の2つかと思います。

- MTEB (Massive Text Embedding Benchmark): テキストのEmbedding
- MMEB (Massive Multimodal Embedding Benchmark): マルチモーダルのEmbedding

画像も扱うモデルを比べるのはMMEBです。MMEBはHugging Faceに掲載されています。ただ、重要なGemini Embedding 2が漏れていたため、これを含むCCKMを参考にしました。CCKMは、MTEBやMMEBで漏れている観点を補っているとされています。
