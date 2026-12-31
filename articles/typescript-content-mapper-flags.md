---
title: "TypeScript の Content Mapper を自作した"
emoji: "🚩"
type: "idea"
topics: ["typescript", "nodejs", "astro", "セキュリティ", "考察"]
published: true
published_at: "2026-12-24"
source: original
audience: engineer
---

先に結論だけ書くと、こうです。

> TypeScript 7.1 の Content Mappers は、知らない拡張子のファイルに型を付ける公式の仕組みです。40行ほどの自作で動きました。ただし `tsc` が保証するのは、**変換役が「こうだ」と言った内容の整合だけ**です。設定ファイルに `off` と書いたのに、型検査は通り、実行すると `dark` になる例も作れました。使うなら、変換役が書いた値と実行時に出てくる値を突き合わせるテストを、1本は自分で持つべきだと私は考えています。

---

## ざっくり言うと

TypeScript は、プログラムを動かす前に「数を入れるところに文字が入っている」のような間違いを見つける道具です。ただし読めるのは、決まった種類のファイルだけでした。画面の部品を書く `.vue` や `.astro` のような独自の形式は、そのままでは読めません。

12月に出た 7.1 では、間に通訳を立てられるようになりました。通訳は別のプログラムです。TypeScript が知らないファイルを渡すと、通訳が TypeScript の言葉に訳して返し、TypeScript はその訳文を検査します。通訳が「訳文のここは、原文のここ」という対応を添えた部分なら、間違いは元のファイルの何行目かで教えてくれます。

私は小さな通訳を自分で書いて、型の検査が動くところまで確かめました。ただ、TypeScript が検査するのは訳文です。訳が原文とずれていても、訳文の中でつじつまが合っていれば合格になります。それに、通訳はあなたのパソコンで動くプログラムなので、誰が書いたものかも気にする必要があります。

## この記事について

読んだのは、[TypeScript 7.1 の告知](https://devblogs.microsoft.com/typescript/announcing-typescript-7-1/)の Content Mappers の節と、公式ハンドブックの [Content mappers](https://www.typescriptlang.org/docs/handbook/content-mappers/introduction.html)・[Implementing content mappers](https://www.typescriptlang.org/docs/handbook/content-mappers/implementation.html)（どちらも最終更新は12月21日の表示）、それに Colin McDonnell の [TypeScript's new Content Mapper API is a big deal](https://colinhacks.com/essays/typescript-content-mappers)（12月20日）です。

動かしたのは `typescript@7.1.2` と Node.js v25.6.1、macOS のコマンドラインです。エディタ上の動きと、告知に載っている Vue や Astro などの変換役は試していません。

## 40行で `.flags` に型が付いた

題材に、こんな設定ファイルを考えました。拡張子は `.flags` です。

```text
dark_mode = on
max_items = 20
```

変換役（content mapper）の正体は、TypeScript が起動する子プロセスです。標準入出力で JSON-RPC（JSON で要求と返事をやりとりする決まり）を話します。応じる要求は `initialize`、`openProject`、`transform`、`closeProject` の4つ。中心は `transform` で、元の文字列を受け取り、TypeScript の文字列と、位置の対応表を返します。

私の変換役は、上の2行を次のように訳します。

```ts
export const dark_mode: boolean = true;
export const max_items: number = 20;
```

パッケージ側の `package.json` に起動方法を書き、使う側の `tsconfig.json` にパッケージ名を書きます。

```json
{
  "name": "flags-mapper",
  "version": "1.0.0",
  "typescript": {
    "contentMapper": { "exec": ["node", "mapper.js"], "extensions": [".flags"] }
  }
}
```

`index.ts` で `max_items` を `string` に入れてみると、きちんと怒られます。

```text
$ tsc -p app --runExternalCode
app/src/index.ts(3,7): error TS2322: Type 'number' is not assignable to type 'string'.
```

元のファイルの側を間違えたときのほうが、私には嬉しかったです。`max_items = lots` と書くと、こうなります。

```text
app/src/ui.flags(2,13): error TS2304: Cannot find name 'lots'.
```

`.flags` の2行目13文字目。訳文のどこかではなく、私が打ち間違えた場所です。値の `lots` をそのまま訳文へ写し、その位置の対応を返しているので、この表示になります。「数値ではない」と言われないのも、写した先で変数名として読まれるからです。

1つだけ、ハンドブックで見つからなかったことがあります。メッセージの区切り方です。私が読んだ範囲では書かれておらず、[TypeScript チームの Daniel Rosenwasser によるサンプル](https://github.com/DanielRosenwasser/content-mapper-sample)を見て、`Content-Length` ヘッダを付ける形だと分かりました。エディタと言語サーバーの通信（LSP）と同じ作法なので、LSP を書いたことがある人なら見当が付きそうです。

![すみが手回しの機械に .flags の紙を入れ、出てきた .ts の紙を虫眼鏡の下へ送っている](/images/typescript-content-mapper-flags/01-crank-mapper.png)

## 許可は、毎回コマンドで渡す

Content Mappers は、型検査をするたびに他人のプログラムを起動する仕組みでもあります。公式の告知ははっきり書いています。

> Content mappers are effectively arbitrary executables that TypeScript dispatches to, so the --runExternalCode flag makes that explicit.
>
> （content mapper は実質的に、TypeScript が呼び出す任意の実行ファイルです。`--runExternalCode` フラグは、そのことを明示します。）

ではフラグを付けないとどうなるか。ハンドブックはこう言います。

> you’ll also need to pass the option --runExternalCode, otherwise TypeScript will ignore content mappers
>
> （`--runExternalCode` も渡す必要がある。そうしないと TypeScript は content mapper を無視する。）

7.1.2 で試すと、無視ではなくエラーでした。

```text
$ tsc -p app
app/tsconfig.json(1,99): error TS18068: Content mappers require the '--runExternalCode' command line flag to be enabled.
```

終了コードは2で、変換役は起動していません。フラグの付け忘れは、「`.flags` が見つからない」という遠回しなエラーではなく、原因を名指しして止まります。文書より実装のほうが親切です。

抜け道も2つ試しました。

- `tsconfig.json` の `compilerOptions` に `"runExternalCode": true` と書く → `error TS6266: Option 'runExternalCode' can only be specified on command line.`
- 変換役の指定を、`extends` で読み込む共有設定のパッケージに置く → フラグ無しなら同じ TS18068

試した2つの範囲では、`tsconfig.json` の側から起動の許可は出せませんでした。ここはよくできています。

ただ、フラグは1つです。付けた時点で、`extends` 先のパッケージが指定した変換役も、そのまま起動しました。私の `tsconfig.json` には、変換役の名前が1文字も出てきません。どれを許すかを選ぶ引数は、`tsc --all` の一覧では見つけられませんでした。そして起動した変換役からは、`tsc` を実行した環境の環境変数が見えます。目印の変数を1つ置いて、読めることを確かめました。

`package.json` の scripts に `tsc --runExternalCode` と書いた日から、許可は毎回渡されます。そのあと、`extends` している依存パッケージの設定に変換役が増えても、フラグの側からは何も聞かれません。

![すみが腕の短い tsconfig の紙の脇から手を伸ばし、--runExternalCode のボタンを自分で押している](/images/typescript-content-mapper-flags/02-press-by-hand.png)

## `off` と書いて、`dark` になった

変換役が作った訳文は、JavaScript としては出力されません。型検査に通った `index.ts` を Node.js で動かすと、こうなります。

```text
TypeError [ERR_UNKNOWN_FILE_EXTENSION]: Unknown file extension ".flags"
```

実行するには、`.flags` を読む部品をもう1つ、バンドラのプラグインか Node.js のローダーとして用意します。McDonnell も、実行時にはその組み合わせが要ると書いています。そこで、ローダーをわざと素朴に書きました。値を全部、文字列として渡すだけのものです。設定は `dark_mode = off` にします。

```ts
import { dark_mode, max_items } from "./ui.flags";
const next: number = max_items + 1;
console.log(dark_mode ? "dark" : "light", next);
```

```text
$ tsc -p app --runExternalCode   # 終了コード 0、エラー無し
$ node --import ./loader.mjs app/src/index.ts
dark 201
```

文字列の `"off"` は真と判定されるので `dark`。`"20" + 1` は `201`。型の上では真偽値と数値です。

これは、ずれるように私が書いた例です。普通に起きる事故の頻度を示すものではありません。示しているのは、`tsc` にはこのずれを見つける手段が無い、ということだけです。

![すみが off のレバーと rc=0 の検査票を持ち、その上で窓に黒い幕が下りて dark になっている](/images/typescript-content-mapper-flags/03-off-but-dark.png)

## ワイルドカードの宣言より、確かに良くなった

この種のずれは昔からあります。`declare module "*.flags"` と書いた型の宣言ファイルを1つ置けば、TypeScript は中身を見ずに信じます。それなら Content Mappers は何を変えたのか。同じ題材で比べました。

`ui.flags` から `max_items` の行を消します。`index.ts` は `max_items` を使ったままです。

| 方法 | 結果 |
| --- | --- |
| 手書きの宣言ファイル | エラー無し |
| 変換役 | `error TS2305: Module '"./ui.flags"' has no exported member 'max_items'.` |

宣言ファイルは「`.flags` とはこういうもの」という一度きりの約束です。変換役は、いまあるファイルを毎回読みます。この差は、はっきりした前進です。`.d.ts` を自動生成する道具でも中身は追えますが、生成したファイルの置き場所と、作り直す手間が付いてきました。

## 変換役を直したのに、結果が変わらない

作っている途中で困りそうなことも1つ。`incremental`（前回の結果を使い回す設定）を有効にして、変換役のコードだけを書き換え、`max_items` を `string` と訳すようにしました。

結果はエラー無し。デバッグ出力（`TS_CONTENT_MAPPER_DEBUG`）を見ると、変換役は呼ばれていて、`string` と書いた新しい訳文を返しています。それでも終了コードは0でした。`incremental` 無しなら、同じ状態で TS2322 が出ます。変換役の `version` を 1.0.1 に上げると、`incremental` でも出ました。

これはハンドブックに注意があります。設定を外から読まない変換役は、実装を直しても同じものと見なされる。だから `--incremental` や `--build` で試すなら、版を上げるか、`--force` か `--clean` を使え、と。ただし 7.1.2 で `tsc -p app --incremental --force` を打つと、`error TS5093: Compiler option '--force' may only be used with '--build'.` で断られました。`--clean` も同じです。`-p` で動かしているなら、版を上げるのが確実です。知っていれば何でもない話です。知らないと、直した変換役を疑い続けることになります。

## 私の見解

Colin McDonnell は、この機能を "a true, first-party plugin system built directly into the TypeScript compiler" と呼んでいます。私は、そこまで大きく受け取らないほうが使いやすいと思っています。型に限って言えば、手元で触った感触は、プラグインというより**宣言ファイルの自動生成が、コンパイラの中に入ったもの**でした。エラーが元のファイルの位置で出るところは、宣言ファイルの生成だけでは得にくかった良さです。それでも、型の限界は生成と同じです。生成器が正しければ型は正しい。生成器が間違えば、型は自信を持って間違えます。

では、どう防ぐか。McDonnell の文章に答えの半分があります。型用と実行用を1つのパッケージで配り、同じパーサ（読み取り役）の上に載せて、型と実行時がずれないようにする、というものです。`.flags` なら「`off` は偽」と決める関数を1つにして、変換役もローダーもそれを呼ぶ。私の例が壊れたのは、その決まりを2か所に別々に書いたからです。

残りの半分は、利用者の側にあります。パーサを共有していても、型検査用と実行用で版が違えば解釈は割れます。共有しているかどうかは、使う側からは見えにくい。だから私は「共有しているはず」で済ませず、確かめる手段を持ちたいです。

具体的には、テストを1本置きます。見本のファイルを変換役とローダーの両方に通し、訳文に書いた値と、実行時に出てきた値が同じかを比べる。変換役の版を上げたときも、これが見張りになります。`tsc` の終了コードには、この比較は含まれていません。

もう1つ、`--runExternalCode` は scripts に常設する前に一度考えたいです。このブログは Astro で作っていて、告知の一覧（試作やプレリリースも含む）には Astro の変換役も載っています。入れるなら、型検査だけの CI のジョブに分け、そのジョブには公開用の鍵を渡しません。型を見るだけの作業に見えて、実際には依存パッケージのプログラムが動くからです。インストール時のスクリプトを止めていても、このフラグは別の入口になります。

## 確かめていないこと

- エディタでの動き。告知によれば、VS Code ではワークスペースの信頼と content mapper の許可の両方が要ります
- 変換役が落ちたときの全体の挙動。1回落とすと `error TS18069: The content mapper 'flags-mapper' failed to transform this file.` で終了コード2になりました。ハンドブックは、そのファイルを空の TypeScript として扱い、1つのプロジェクトで5回失敗すると以後は呼ばないと書いていますが、そこは試していません
- 大きなプロジェクトでの速さ

## 出典

- [Announcing TypeScript 7.1](https://devblogs.microsoft.com/typescript/announcing-typescript-7-1/)（Microsoft、2026-12-17）
- [Content mappers](https://www.typescriptlang.org/docs/handbook/content-mappers/introduction.html) / [Implementing content mappers](https://www.typescriptlang.org/docs/handbook/content-mappers/implementation.html)（TypeScript Handbook）
- [TypeScript's new Content Mapper API is a big deal](https://colinhacks.com/essays/typescript-content-mappers)（Colin McDonnell、2026-12-20）
- [実装の PR #4712](https://github.com/microsoft/typescript-go/pull/4712)（Andrew Branch、2026-08-19 にマージ）
- [content-mapper-sample](https://github.com/DanielRosenwasser/content-mapper-sample)（Daniel Rosenwasser）
