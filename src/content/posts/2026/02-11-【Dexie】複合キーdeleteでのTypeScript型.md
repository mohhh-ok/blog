---
title: 【Dexie】複合キーdeleteでのTypeScript型
pubDate: 2026-02-11
categories: ["TypeScript"]
---

こんにちは、フリーランスエンジニアのmohです。

Dexieで複合キーを使うと、`delete`メソッドで型エラーが出ます。原因は、`EntityTable`が複合キーに対応しきれていないことのようです。根本的な解決ではありませんが、`any`を使えば回避できます。

## 回避方法

`delete`に`any`を使用します。一旦これで逃げるのが良さそうです。

```ts
await db.items.delete(["abc", "def"] as any);
```

全体のコードは以下のようになります。

```ts
type CompositeItem = {
  id1: string;
  id2: string;
};

const db = new Dexie("CompositeItems") as Dexie & {
  items: EntityTable<CompositeItem, "id1" | "id2">;
};
db.version(1).stores({
  items: "[id1+id2]",
});

// 更新
await db.items.put({ id1: "abc", id2: "def" });
// データがある
console.log(await db.items.get(["abc", "def"]));
// 削除
await db.items.delete(["abc", "def"] as any);
// データがない
console.log(await db.items.get(["abc", "def"]));
```

## 対象のバージョン

Dexieは、IndexedDBを簡単に使えるライブラリです。

https://dexie.org

今回は下記のバージョンを使用しています。

```
"dexie": "^4.3.0"
```

## エラーが出る条件

単一キーなら、下記のように書いて型エラーもなく、意図通りに動作します。`any`は要りません。

```ts
type Item = {
  id: string;
};

const db = new Dexie("Items") as Dexie & {
  items: EntityTable<Item, "id">;
};
db.version(1).stores({
  items: "id",
});

// 更新
await db.items.put({ id: "abc" });
// データがある
console.log(await db.items.get("abc"));
// 削除
await db.items.delete("abc");
// データがない
console.log(await db.items.get("abc"));
```

複合キーでも、`get`は以下の書き方で特に問題はありません。

```ts
await db.items.get(["abc", "def"])
```

同じように`delete`を書いてみます。

```ts
await db.items.delete(["abc", "def"]);
```

すると、この`delete`だけ型エラーが出ます。

```
Argument of type 'string[]' is not assignable to parameter of type 'string'.
```

## 原因と対応状況

`EntityTable`が複合キーに対応しきれていないことが原因のようで、issueも立てられています。

https://github.com/dexie/Dexie.js/issues/1990

このissueは2024年のもので、書かれている挙動は今と違うようです。ただ、いまだにopenなので、複合キーに対応していないことは変わりないようです。

## 使ってみた感想

Dexieは便利ですが、型が若干弱い点が気になります。もっとも、Dexieが弱いのではなく、PrismaやDrizzleの型が強すぎるのかも知れません。一方で、型が複雑になるにつれ、人間が読むのは困難になってきます。今後はこういう部分でAIが役立ってきそうですね。
