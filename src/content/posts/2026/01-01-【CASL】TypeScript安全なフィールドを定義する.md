---
title: 【CASL】TypeScriptで型安全なフィールドを定義する
pubDate: 2026-01-01
updatedDate: 2026-01-17
categories: ["TypeScript"]
---

こんにちは、フリーランスエンジニアのmohです。

JavaScriptの権限管理ライブラリCASLで、権限の対象になるデータのフィールドを独自に定義するときは、`ForcedSubject`型を使うと型安全にできます。フィールド名の誤りや型の不一致は、権限チェックを書いた時点でコンパイルエラーになります。公式ドキュメントではこの方法が明確でなく、Prismaと連携したサンプルしか見当たらなかったため、私が試行錯誤した実装を共有します。

## 型安全な実装方法

`ForcedSubject`型を使って、権限の対象になるデータ(サブジェクト)の型を定義します。

```typescript
import { 
  AbilityBuilder, 
  createMongoAbility, 
  type ForcedSubject, 
  type MongoAbility, 
  subject 
} from "@casl/ability";

// ユーザー定義
export type UserRole = "user" | "admin";
type User = { 
  id: string; 
  roles: UserRole[] 
};

// アクション定義
export const ACTIONS = ["create", "read", "update", "delete", "manage"] as const;
export type Action = (typeof ACTIONS)[number];

// サブジェクト定義
export const SUBJECT_NAMES = ["post", "comment", "all"] as const;
export type SubjectName = (typeof SUBJECT_NAMES)[number];

// フィールド定義（重要：ForcedSubjectを使用）
export type PostSubject = {
  authorId: string;
  approved: boolean;
} & ForcedSubject<"post">;

export type CommentSubject = {
  authorId: string;
  content: string;
} & ForcedSubject<"comment">;

export type AppSubjects = PostSubject | CommentSubject | SubjectName;
export type AppAbility = MongoAbility<[Action, AppSubjects]>;

// アビリティ定義関数
export function defineAbilityFor(user: User | undefined) {
  const { can, build } = new AbilityBuilder<AppAbility>(createMongoAbility);

  // 全ユーザー共通の権限
  can("read", "post", { approved: true }); // 承認済み投稿は誰でも閲覧可能
  can("read", "comment"); // コメントは誰でも閲覧可能

  if (user) {
    // ログイン済みユーザーの権限
    can("create", ["post", "comment"]); // 投稿とコメントを作成可能
    can("manage", "post", { authorId: user.id }); // 自分の投稿は全操作可能

    // 管理者の権限
    if (user.roles.includes("admin")) {
      can("manage", "all"); // すべてのリソースを管理可能
    }
  }

  return build();
}

// 使用例
const notLoggedIn = defineAbilityFor(undefined);
const normalUser = defineAbilityFor({ id: "1", roles: ["user"] });
const adminUser = defineAbilityFor({ id: "2", roles: ["admin"] });

// 権限チェックの実行
[notLoggedIn, normalUser, adminUser].forEach((ability, index) => {
  const result = ability.can(
    "read",
    subject("post", {
      authorId: "1",
      approved: false, // 未承認の投稿
    })
  );
  
  const userType = ["未ログイン", "一般ユーザー", "管理者"][index];
  console.log(`${userType}: ${result}`);
});

// 出力: 
// 未ログイン: false（未承認投稿は閲覧不可）
// 一般ユーザー: true（自分の投稿は未承認でも閲覧可能）
// 管理者: true（すべての投稿を閲覧可能）
```

`ForcedSubject<"post">`は、サブジェクトの型に明示的な識別子を付けます。これで次のことができます。

- 権限を定義するときに、フィールド名が型チェックされる
- `subject()`関数を使うときに、型推論が効く
- 存在しないフィールドへのアクセスが、コンパイルエラーになる

## 条件付き権限の書き方

「自分が作成した投稿のみ編集可能」のような条件は、`can()`の第3引数にオブジェクトで渡します。この条件も型安全に書けます。

```typescript
// 自分が作成した投稿のみ編集可能
can("update", "post", { authorId: user.id });

// 承認済みの投稿のみ閲覧可能
can("read", "post", { approved: true });
```

## subject関数の実装

CASLには`subject`というユーティリティがあります。これは次のように書き換えます。

```ts
import { subject as caslSubject } from "@casl/ability";
import type {
  PostSubject,
  CommentSubject,
} from "./types";

type SubjectMap = {
  "post": PostSubject;
  "comment": CommentSubject;
};

export function subject<T extends keyof SubjectMap>(
  type: T,
  data: Omit<SubjectMap[T], "__caslSubjectType__">,
): SubjectMap[T] {
  return caslSubject(type, data) as unknown as SubjectMap[T];
}

// 使用例
const postInstance = subject("post", {
  authorId: "1",
  approved: true,
});

const commentInstance = subject("comment", {
  authorId: "2",
  content: "素晴らしい記事です",
});
```

## 検出できるミス

ここまでの実装で、次のようなミスをコンパイル時に検出できます。

```typescript
// ❌ 存在しないフィールドを指定するとエラー
can("read", "post", { nonExistentField: true }); 

// ❌ 型が合わないとエラー
can("read", "post", { approved: "yes" }); // booleanが必要

// ❌ 存在しないアクションを指定するとエラー
ability.can("execute", "post");
```

## CASLの概要

CASLは、JavaScriptアプリケーションに権限管理(Authorization)を実装するためのライブラリです。特定のアクションに対する権限を、ユーザーごとに細かく設定できます。対象のデータを渡して権限を判定する機能もあり、この記事の型定義はそこで使います。

https://casl.js.org
