---
title: 【C2PA】npxでc2patoolがECONNREFUSEDエラーになる【safe-chain】
pubDate: 2026-04-07
categories: ["C2PA"]
---

こんにちは、フリーランスエンジニアのmohです。

C2PAのデータにタイムスタンプを埋め込むために、vitest経由でc2patoolを呼び出すと、タイムスタンプサーバーにアクセスできず`ECONNREFUSED`エラーになりました。原因は、npmのセキュリティ対策ツールであるsafe-chainが設定する`HTTPS_PROXY`環境変数でした。c2patoolに渡すプロキシ関連の環境変数を空にすれば、成功します。

## 回避策

次のどちらかの方法で、c2patoolにプロキシの環境変数が渡らないようにします。他の環境変数をそのまま使いたいなら方法 1、渡す変数を自分で決めたいなら方法 2 です。どちらも、Node.jsからコマンドを実行するライブラリのexecaを使っています。

### 方法 1: プロキシ環境変数を空にして渡す

```ts
const result = await $({
  env: {
    HTTPS_PROXY: "",
    HTTP_PROXY: "",
    GLOBAL_AGENT_HTTP_PROXY: "",
  },
})`c2patool input.jpg -m manifest.json -o output.jpg`;
```

親プロセスの環境変数を引き継ぐオプション`extendEnv`は、デフォルトで`true`です。そのため、`process.env`の他の変数はそのまま引き継がれつつ、プロキシ関連だけ無効化できます。

### 方法 2: 必要な変数だけ渡す

```ts
const result = await $({
  env: {
    PATH: process.env.PATH!,
    HOME: process.env.HOME!,
    C2PA_TA_URL: "http://timestamp.digicert.com",
  },
  extendEnv: false,
})`c2patool input.jpg -m manifest.json -o output.jpg`;
```

`extendEnv: false`にすると、親プロセスの環境変数を一切引き継がないので確実です。ただし、必要な変数を自分で列挙する必要があります。

## エラーの原因

C2PAのデータにタイムスタンプを埋め込む場合、c2patoolはタイムスタンプサーバーにアクセスする必要があります。vitestを経由せずに呼び出すと、問題なくアクセスできていました。

私は昨今のnpmセキュリティの問題から、Aikido Securityのsafe-chainを愛用しています。npm, pnpm, bunなどのパッケージマネージャーをラップして、遅延などを挿入してくれるツールです。

https://github.com/AikidoSec/safe-chain

このsafe-chainが設定する`HTTPS_PROXY`がc2patoolにも渡り、タイムスタンプサーバーにアクセスできない状態になっていました。

## 再現テスト

vitest + execa で再現テストを作りました（もちろんAIが）。

```ts
import { describe, it, expect } from "vitest";
import { $ } from "execa";

describe("safe-chain HTTPS_PROXY breaks c2patool timestamp", () => {
  it("HTTPS_PROXY is injected by safe-chain", () => {
    // safe-chain 経由で npx vitest を実行すると注入される
    expect(process.env.HTTPS_PROXY).toMatch(/^http:\/\/localhost:\d+$/);
  });

  it("c2patool fails to reach timestamp server", async () => {
    try {
      await $({
        env: { C2PA_TA_URL: "http://timestamp.digicert.com" },
        timeout: 15000,
      })`c2patool test-input.jpg -m test-manifest.json -o output.jpg --no_signing_verify -f`;
    } catch (e: any) {
      // HTTPS_PROXY のせいでタイムスタンプサーバーに接続できない
      expect(e.stderr).toContain("error");
    }
  });

  it("works when HTTPS_PROXY is cleared", async () => {
    const result = await $({
      env: {
        C2PA_TA_URL: "http://timestamp.digicert.com",
        HTTPS_PROXY: "",
        HTTP_PROXY: "",
        GLOBAL_AGENT_HTTP_PROXY: "",
      },
      timeout: 30000,
    })`c2patool test-input.jpg -m test-manifest.json -o output.jpg --no_signing_verify -f`;

    expect(result.exitCode).toBe(0);
    const manifest = JSON.parse(result.stdout);
    const sigInfo = manifest.manifests[manifest.active_manifest]?.signature_info;
    // タイムスタンプが付与されている
    expect(sigInfo?.time).toBeTruthy();
  }, 60000);
});
```

`HTTPS_PROXY`を空にして渡すだけで成功します。ここから、問題はsafe-chainが注入する環境変数にあることがわかります。

## safe-chain側の対応

今回のエラーはsafe-chainが設定する`HTTPS_PROXY`が原因なので、issueを提出しました。今後解決されれば回避策は不要となりますが、当分はユーザー側での対策が必要かと思います。

https://github.com/AikidoSec/safe-chain/issues/398
