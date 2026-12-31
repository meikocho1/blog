---
title: "自己写了一个 TypeScript Content Mapper"
emoji: "🚩"
topics: ["typescript", "nodejs", "astro", "セキュリティ", "考察"]
published_at: "2026-12-24"
---

先把结论写在前面。

> TypeScript 7.1 的 Content Mappers，是给陌生扩展名的文件加上类型的官方机制。我自己写了一个，40行左右就能用。但 `tsc` 能保证的，**只是映射器所说的内容前后一致**。我也做出了这样的例子：配置文件写着 `off`，类型检查通过，运行起来却是 `dark`。如果要用，我认为至少该自己留一个测试，把映射器写出的值和运行时得到的值对照一遍。

---

## 用大白话说

TypeScript 是一种工具，能在程序运行之前找出"该放数字的地方放了文字"之类的错误。不过它以前只读得懂特定种类的文件。像 `.vue`、`.astro` 这种用来写界面部件的特殊格式，它没法直接读。

12月发布的 7.1，允许在中间安排一位翻译。翻译是另一个程序。TypeScript 把不认识的文件交给它，它译成 TypeScript 的语言交回来，TypeScript 再检查译文。只要翻译标明了"译文的这里对应原文的那里"，出错时就会告诉你是原文件的第几行。

我自己写了一个小翻译，确认类型检查能跑起来。只是，TypeScript 检查的是译文。就算译文和原文有出入，只要译文自己说得通，就算合格。而且翻译是在你电脑上运行的程序，是谁写的也需要留意。

## 关于这篇文章

我读了 [TypeScript 7.1 发布公告](https://devblogs.microsoft.com/typescript/announcing-typescript-7-1/)中 Content Mappers 一节、官方手册的 [Content mappers](https://www.typescriptlang.org/docs/handbook/content-mappers/introduction.html) 和 [Implementing content mappers](https://www.typescriptlang.org/docs/handbook/content-mappers/implementation.html)（两页都显示最后更新于12月21日），以及 Colin McDonnell 的 [TypeScript's new Content Mapper API is a big deal](https://colinhacks.com/essays/typescript-content-mappers)（12月20日）。

运行环境是 `typescript@7.1.2`、Node.js v25.6.1 和 macOS 命令行。编辑器里的表现，以及公告列出的 Vue、Astro 等映射器，我没有试。

## 40行就让 `.flags` 有了类型

我设想了这样一个配置文件，扩展名是 `.flags`：

```text
dark_mode = on
max_items = 20
```

映射器（content mapper）其实是 TypeScript 启动的子进程，通过标准输入输出讲 JSON-RPC（用 JSON 收发请求和回复的约定）。它要回应4种请求：`initialize`、`openProject`、`transform`、`closeProject`。核心是 `transform`：接收原文，返回 TypeScript 文本和位置对照表。

我的映射器把上面两行译成这样：

```ts
export const dark_mode: boolean = true;
export const max_items: number = 20;
```

包的 `package.json` 写明如何启动，使用方的 `tsconfig.json` 写上包名。

```json
{
  "name": "flags-mapper",
  "version": "1.0.0",
  "typescript": {
    "contentMapper": { "exec": ["node", "mapper.js"], "extensions": [".flags"] }
  }
}
```

在 `index.ts` 里把 `max_items` 赋给 `string`，它会如期报错：

```text
$ tsc -p app --runExternalCode
app/src/index.ts(3,7): error TS2322: Type 'number' is not assignable to type 'string'.
```

更让我高兴的是原文件写错时的表现。写成 `max_items = lots`，结果是：

```text
app/src/ui.flags(2,13): error TS2304: Cannot find name 'lots'.
```

`.flags` 的第2行第13个字符。不是译文里的某处，而是我打错的地方。能这样显示，是因为映射器把 `lots` 原样抄进译文，并返回了对应位置。它没说"不是数字"，也是因为抄过去之后被当成了变量名。

有一件事我在手册里没找到：消息之间怎么分隔。在我读过的范围内没有写。看了 [TypeScript 团队的 Daniel Rosenwasser 写的示例](https://github.com/DanielRosenwasser/content-mapper-sample)，才知道要加 `Content-Length` 头。这和编辑器与语言服务器之间的通信（LSP）是同一套做法，写过 LSP 的人大概能猜到。

![小黑（sumi）摇动手摇机器，放进 .flags 的纸，把出来的 .ts 的纸送到放大镜下](/images/typescript-content-mapper-flags/zh/01-crank-mapper.webp)

## 许可每次都在命令行上给

Content Mappers 也意味着，每次类型检查都会启动别人的程序。官方公告写得很清楚：

> Content mappers are effectively arbitrary executables that TypeScript dispatches to, so the --runExternalCode flag makes that explicit.
>
> （content mapper 实质上是由 TypeScript 调用的任意可执行文件，`--runExternalCode` 标志把这一点摆明了。）

那么不加标志会怎样？手册这样说：

> you’ll also need to pass the option --runExternalCode, otherwise TypeScript will ignore content mappers
>
> （还需要传入 `--runExternalCode`，否则 TypeScript 会忽略 content mapper。）

在 7.1.2 上试，结果不是忽略，而是报错：

```text
$ tsc -p app
app/tsconfig.json(1,99): error TS18068: Content mappers require the '--runExternalCode' command line flag to be enabled.
```

退出码是2，映射器没有启动。忘了加标志时，看到的不是"找不到 `.flags`"这种绕弯的错误，而是直接点明原因并停下。实现比文档更体贴。

我还试了两条绕过去的路。

- 在 `tsconfig.json` 的 `compilerOptions` 里写 `"runExternalCode": true` → `error TS6266: Option 'runExternalCode' can only be specified on command line.`
- 把映射器设置放进用 `extends` 读入的共享配置包 → 不加标志时，同样是 TS18068

在我试过的这两种情况里，`tsconfig.json` 一侧都无法给出启动许可。这一点设计得很好。

不过，标志只有一个。加上之后，`extends` 所指的包指定的映射器也照样启动了。我自己的 `tsconfig.json` 里，从头到尾没出现过映射器的名字。在 `tsc --all` 的列表里，我没找到用来选择允许哪些映射器的参数。而且，启动后的映射器能看到运行 `tsc` 的环境里的环境变量。我放了一个标记变量，确认它读得到。

从你在 `package.json` 的 scripts 里写下 `tsc --runExternalCode` 那天起，许可每次都会给出去。之后，如果你 `extends` 的依赖包在配置里新增了映射器，这个标志不会再问你什么。

![小黑（sumi）越过手臂太短的 tsconfig 纸张，亲手按下 --runExternalCode 按钮](/images/typescript-content-mapper-flags/zh/02-press-by-hand.webp)

## 写着 `off`，出来却是 `dark`

映射器生成的译文不会作为 JavaScript 输出。用 Node.js 运行通过了类型检查的 `index.ts`，会得到：

```text
TypeError [ERR_UNKNOWN_FILE_EXTENSION]: Unknown file extension ".flags"
```

要运行，还得再准备一个读取 `.flags` 的部件，可以是打包工具的插件，也可以是 Node.js 的加载器。McDonnell 也写到，运行时需要这样搭配。于是我故意写了一个很朴素的加载器，把所有值都当字符串交出去，并把配置设为 `dark_mode = off`。

```ts
import { dark_mode, max_items } from "./ui.flags";
const next: number = max_items + 1;
console.log(dark_mode ? "dark" : "light", next);
```

```text
$ tsc -p app --runExternalCode   # 退出码 0，没有错误
$ node --import ./loader.mjs app/src/index.ts
dark 201
```

字符串 `"off"` 会被判定为真，所以是 `dark`。`"20" + 1` 是 `201`。而在类型上，它们是布尔值和数字。

这是我特意写成会出错的例子，不代表这种事故平时有多常见。它只说明一点：`tsc` 没有办法发现这种偏差。

![小黑（sumi）拿着 off 开关和 rc=0 的检查单，窗上的黑色帘幕却落下来，变成了 dark](/images/typescript-content-mapper-flags/zh/03-off-but-dark.webp)

## 比通配符声明确实更好

这类偏差早就有。放一个写着 `declare module "*.flags"` 的类型声明文件，TypeScript 就会不看内容直接相信。那么 Content Mappers 改变了什么？我用同一个例子做了比较。

从 `ui.flags` 里删掉 `max_items` 那一行，`index.ts` 仍然使用 `max_items`。

| 方法 | 结果 |
| --- | --- |
| 手写的声明文件 | 没有错误 |
| 映射器 | `error TS2305: Module '"./ui.flags"' has no exported member 'max_items'.` |

声明文件是一次性的约定："`.flags` 就是这样的东西"。映射器则每次都读取当前的文件。这个差别是明显的进步。自动生成 `.d.ts` 的工具也能跟上内容，但要给生成的文件找地方放，还要费事重新生成。

## 映射器改好了，结果却没变

还有一件开发时可能让人困惑的事。我开启 `incremental`（复用上次结果的设置），只改映射器的代码，让它把 `max_items` 译成 `string`。

结果没有报错。看调试输出（`TS_CONTENT_MAPPER_DEBUG`），映射器被调用了，也返回了写着 `string` 的新译文，退出码却仍是0。不开 `incremental`，同样的状态会报 TS2322。把映射器的 `version` 升到 1.0.1，开着 `incremental` 也会报错。

手册里有说明：不从外部读取配置的映射器，就算改了实现，也会被视为同一个。所以用 `--incremental` 或 `--build` 测试时，要么升版本号，要么加 `--force` 或 `--clean`。不过在 7.1.2 上执行 `tsc -p app --incremental --force`，会被 `error TS5093: Compiler option '--force' may only be used with '--build'.` 拒绝，`--clean` 也一样。如果用 `-p` 运行，升版本号最可靠。知道了就不算什么。不知道的话，会一直怀疑那个已经改好的映射器。

## 我的看法

Colin McDonnell 把这个功能称为 "a true, first-party plugin system built directly into the TypeScript compiler"。我觉得别看得那么大，反而更好用。单就类型而言，我亲手试下来的感受是，与其说是插件，不如说是**把声明文件的自动生成搬进了编译器**。错误能指到原文件的位置，这是单靠生成声明文件很难得到的好处。即便如此，类型的局限和生成方式是一样的。生成器对，类型就对。生成器错，类型就会信心十足地错。

那怎么防？McDonnell 的文章给了一半答案：把类型用的部分和运行用的部分放在同一个包里发布，建立在同一个解析器之上，让类型和运行时不会走偏。拿 `.flags` 来说，就是只写一个判定"`off` 为假"的函数，映射器和加载器都调用它。我的例子会坏，就是因为这条规则在两处各写了一遍。

另一半在使用者这边。就算共用解析器，如果类型检查和运行时用的版本不同，解释还是会分叉。而是否共用，从使用者的角度很难看出来。所以我不想停在"应该是共用的吧"，而是想有办法确认。

具体做法是放一个测试：让样本文件分别经过映射器和加载器，比较译文里写的值和运行时得到的值是否相同。升级映射器版本时，它也能站岗。`tsc` 的退出码里不包含这项比较。

还有一点，把 `--runExternalCode` 固定写进 scripts 之前，我想先考虑一下。这个博客是用 Astro 做的，公告的列表（也包含试作和预发布版本）里就有 Astro 的映射器。如果要用，我会把它单独放进只做类型检查的 CI 任务，并且不给那个任务发布用的密钥。看起来只是检查类型，实际上会运行依赖包里的程序。即使已经禁用了安装脚本，这个标志也是另一个入口。

## 没有确认的事

- 编辑器中的表现。据公告，VS Code 里既需要信任工作区，也需要允许 content mapper
- 映射器崩溃时的整体行为。让它崩溃一次，得到的是 `error TS18069: The content mapper 'flags-mapper' failed to transform this file.`，退出码2。手册说，该文件会被当作空的 TypeScript 文件，同一个项目失败5次后就不再调用，这部分我没有试
- 大型项目中的速度

## 出处

- [Announcing TypeScript 7.1](https://devblogs.microsoft.com/typescript/announcing-typescript-7-1/)（Microsoft，2026-12-17）
- [Content mappers](https://www.typescriptlang.org/docs/handbook/content-mappers/introduction.html) / [Implementing content mappers](https://www.typescriptlang.org/docs/handbook/content-mappers/implementation.html)（TypeScript Handbook）
- [TypeScript's new Content Mapper API is a big deal](https://colinhacks.com/essays/typescript-content-mappers)（Colin McDonnell，2026-12-20）
- [实现的 PR #4712](https://github.com/microsoft/typescript-go/pull/4712)（Andrew Branch，2026-08-19 合并）
- [content-mapper-sample](https://github.com/DanielRosenwasser/content-mapper-sample)（Daniel Rosenwasser）
