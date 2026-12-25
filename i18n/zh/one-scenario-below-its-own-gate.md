---
title: "读 Spotify 的 shunt 基准测试"
emoji: "🚰"
topics: ["ai", "llm", "claudecode", "エージェント", "コンテキストエンジニアリング"]
published_at: "2026-09-10"
---

先说结论。

> 标题里的 90%，是在公司内部的 Java monorepo 里读取大文件的三个场景的平均值，明细以表格形式写在 README 里。而仓库里用于复现的场景是另一套，规模小得多，其中一个只有 **92 行**。插件要到 **350 行** 才会关上闸门，所以自己跑一遍复现，并不等于验证了 90%。

**更正（2026年12月25日）：** 本文发布时写的是"92 行的场景被算进了 90% 的平均值"。这是错的。我漏看了 README 里的实测表格，把用于复现的 `benchmarks.json` 误当成了 90% 的出处。相关小节已经重写。

## 用大白话说

帮人写程序的人工智能（AI）Claude Code，读大文件时按 AI 处理文字量的单位（token）算，用量会大得多。Spotify 的技术博客登了一位产品经理的文章，说装上一个插件（附加功能），让另一个更便宜的 AI 去读、只交回摘要，这个用量减少了约90%。

公开说明里的表格显示，90%是三次超过一千行的读取所节省比例的平均值。而公开出来供人自己试验的那一套是另一回事，规模小得多，其中一个只有92行。这个插件默认要到文件超过350行才会拦下读取、代为处理，所以跑那一套并不能证实90%。我没有运行这个插件，读的是公开的文章和文件。

看到节省的百分比时，查一下它是读了什么、多少行得出的，就不容易把两种测量混为一谈。

## 关于这篇文章

原文是 Spotify Engineering 的 [Portal by Spotify cut my Claude Code token usage by 90%](https://engineering.atspotify.com/2026/9/portal-by-spotify-cut-my-claude-code-token-usage-by-90)（2026 年 9 月 3 日）。在 [Hacker News 上拿到 277 分、176 条评论](https://news.ycombinator.com/item?id=49571465)。

先把三处传播中走样的地方纠正一下。

**写的人不是工程师。** 作者是 Dimitri Mazmanov，头衔是 Principal Product Manager。我读过的两篇英文解读都写成了"a Spotify engineer"，但文章的署名并不是这样。原标题也是第一人称："cut **my** Claude Code token usage"。这不是公司的架构发布，而是登在工程博客上的、**一位 PM 修正自己用法的记录**。

**它也不是"Spotify 的智能体架构"。** 这讲的是搭在名为 Portal 的内部平台之上的一个 Claude Code 插件（`shunt`）。它和 Honk、Fleet Management 属于不同的文章系列。

**坦率的声明。** 我没有 Portal，所以没有运行过这个插件。以下全部是读了原文，以及公开仓库 [spotify/portal-ai-plugins](https://github.com/spotify/portal-ai-plugins) 中**已提交的文件**之后得出的内容。我没有重新运行基准测试。

## 它做什么，先看三层

结构很直白。

| 层 | 内容 | 性质 |
| --- | --- | --- |
| Hooks | 用 `PreToolUse` 监视 `Read`。默认超过 350 行就**拦截** | 强制 |
| Scripts | `bulk-read` / `code-write`。通过 Portal CLI 调用便宜的模型 | 管道 |
| Skills | 教 Claude 什么时候、怎么调用 | 建议 |

便宜模型一侧是 Gemini 2.5 Flash，temperature 0.2，分 `bulk-reader`（读）和 `code-writer`（写）两个角色。大文件由 worker 来读，返回给 Claude 的**只有摘要**。借用原文的说法，正文交给了 worker，**一次也没有进入 Claude 的上下文**。

作者自己也列出了不管用的三个地方。编辑不能委托（摘要里没有行号）、推理不能委托（worker 漏掉了一个线程安全的 bug）、延迟每次 10 到 30 秒，而 Portal 一侧的上限是 30 秒。这一点很坦诚。

## 90% 的明细在 README 里

原文里没有基准测试的表格。只有这一句话。

> Tested against a Java monorepo across four scenarios ... Mean bulk-read savings were around a whopping 90%.

表格在仓库的 `plugins/shunt/README.md` 里，是在 16.2 万行的 Java monorepo 上测的。

| 场景 | 行数 | 不用 shunt | 用 shunt | 节省 |
| --- | --- | --- | --- | --- |
| Single large file | 4,014 | 33,684 token | 5,737 token | 82% |
| Source + test pair | 7,408 | 75,990 token | 4,148 token | 94% |
| Multi-file cross-service | 1,281 | 16,221 token | 821 token | 94% |
| Code-write | 3,667 | 40,614 token＋生成部分 | 833 行写入磁盘 | - |

给出节省比例的只有前三个。所以这不是"四个场景平均 90%"，而是**三个读取任务的平均**。82、94、94 相加再除以 3，就是 90。

对比例取平均，会让小场景和大场景权重相同。于是我把三个场景的 token 数加起来重新算了一遍：125,895 变成 10,706，节省约 91.5%。**这个数字并没有因为平均的算法而变得好看。**

不过，三个场景都是超过一千行的读取。90% 说的是"大量读取时"的数字，并不表示平时的全部工作都便宜了九成。

## 自己能复现的，是另一套更小的场景

仓库里还有 `plugins/shunt/evals/benchmarks.json`，可以用 `evals/run.sh --benchmark` 来跑（需要 portal-cli 的认证）。名字相似，内容却和 README 的表格不同。

| # | 名称 | 类型 | 读取的文件 | 行数 |
| --- | --- | --- | --- | --- |
| 1 | single-large-file | bulk-read | websocket-handler.ts | 603 |
| 2 | multi-file-cross-read | bulk-read | 上述文件＋另外 2 个 | 695 |
| 3 | source-plus-test | bulk-read | user-service.ts + order-service.test.ts | **92** |
| 4 | code-generation | code-write | — | — |

三个文件全是 TypeScript，搜遍整个仓库也没有一个 `.java`。Spotify 不可能公开内部的 monorepo，所以很自然地可以认为，这是为公开而重新做的一套。并没有恶意。

需要留意的是第 3 个。README 里的"Source + test pair"是 7,408 行，这里是 36 行加 56 行，共 92 行。这个插件默认从 350 行才开始拦截 `Read`，所以**读 92 行，hook 什么都不会做。** 作者自己写明了原因。

> The line threshold exists for this reason, below it the overhead of delegation exceeds the savings.

阈值以下，委托的开销超过节省。按这条规则，第 3 个是平时不会委托的情形。`hook-evals.json` 的 17 个用例里，第 1 个也叫 `small-file`，测的就是小文件会放行。

![一叠 92 行的纸从写着 350 行的闸门下面穿过。闸门敞开着，门闩完全抬起](/images/one-scenario-below-its-own-gate/zh/01-under-its-own-gate.webp)

所以，自己跑 `--benchmark` 得到的数字和 90% 不同，也不能反驳原文；得到接近的数字，也不能证实原文。**因为测的对象不同。** 想在自己的环境里验证 90%，我觉得最快的办法是拿自己超过一千行的文件来测。

## v1 也是 router。变的是执行力

我认为这是文章里最有意思的部分。据原文，**最初的版本是写在 CLAUDE.md 里的路由规则**。

> It sort of worked: Claude would read the instructions and self-route to Portal. But it had problems. The rules were advisory, not enforced. Claude could ignore them.

"还算管用"。也就是说，v1 的时候 router 就已经存在了。v2 变的不是**路由有多聪明，而是能不能被无视**。请求变成了门闩。

这指向的，和我不久前读的 Anthropic 官方的那篇是同一个地方（[我的文章](https://meikocho1.github.io/blog/claude-official-cost-down)）。那边讲的是，模型换代之后，旧指令会变得不合适。这边面对的是指令可能被无视的问题，给出的回答是**不再下指令，改用 hook**。原因不同，但两边都在说：写下的指令不一定会一直有效。

![在写着 CLAUDE.md 的纸质告示旁边，一道真正落下来的闸门。纸那边已经卷边了](/images/one-scenario-below-its-own-gate/zh/03-a-note-and-a-latch.webp)

## "这不就是 subagent 吗"的答案，就在 7 月的 issue 里

HN 评论里有这样的反应。

> This does seem to just be a subagents implementation.

> Pretty sure claude code already delegates reading a large codebase to haiku subagents.

我一开始也是这么想的。不过同一个帖子里，有可以核实的反证。`anthropics/claude-code` 的 [issue #72940](https://github.com/anthropics/claude-code/issues/72940)（2026 年 7 月 1 日，已关闭）的标题是这样的。

> [DOCS] Sub-agents page still says the built-in Explore agent uses Haiku; v2.1.198 has it inherit the main model

**内置的 Explore 子智能体已经不是 Haiku 了。** 从 v2.1.198 起，它继承父模型（上限为 Opus）。报告的内容是，只有文档还停留在 Haiku。

也就是说，"Claude Code 已经在往便宜的模型委托了"这句话，**在 7 月就已经不成立了**。用 Opus 跑的话，Explore 也是用 Opus 跑。只是读个东西，却付着前沿模型的价钱。shunt 填的就是这个坑。

而且正如 HN 的另一条评论所写，这个坑只要把 Explore 智能体固定到便宜的模型上也能填上。在装一个插件之前，应该先看看这里的人想必不少。

## 我的看法

我认为这篇文章的价值不在于 90%，而在于**把"读"和"决定"放进了不同的预算**。

此前关于上下文削减的话题，大多是"减少放进去的量"。Uber 把 1,000 个 MCP 工具赶出上下文的事如此，`/compact` 也是如此。这次不同，**量并没有减少**。以 README 的例子来说，那个 33,684 token 的文件，仍然在某个地方被读了。变的只是读的地方。从贵的桌子上，挪到了便宜的桌子上。

所以我认为效果不该用"削减了多少"来衡量，而应该看**在贵的桌子上留下了什么**。原文早早就划出"编辑不能委托、推理不能委托"这条线，大概是因为作者想到了同样的事。那三条限制不是失败的故事，而是**对留在贵桌子上的东西的定义**。

![把一大叠纸塞进窗口的另一侧，回来的只有一张小卡片](/images/one-scenario-below-its-own-gate/zh/04-a-bale-in-a-card-out.webp)

还有一点。我想起了 momo5502 的审计（[我的文章](https://meikocho1.github.io/blog/subagent-isolation-costs-duplication)）。那是一份对 2GB 日志的分析，说的是因为子智能体是隔离的，它们一遍遍重读同一个文件，结果反而亏了 token。这篇原文里的"编辑不能委托。需要编辑的话，要自己重新读相关部分"，**正是那种重复读取的账单**。作者承认了这一点，并在 hook 里开了个口子，放行有针对性的读取。面对同一个问题，一个是"切掉"，一个是"开个口子"。

## 只带走一件事的话

**看到以百分比报告的节省时，请确认那是读了什么、读了多少行时的数字。** 这次的 90%，是三次超过一千行的读取的平均值。公开的复现用场景，规模和语言都与它不同。我一开始就把两者弄混了。放在同一个仓库里，不代表是同一次测量。

## 出处

- Dimitri Mazmanov（Principal Product Manager），[Portal by Spotify cut my Claude Code token usage by 90%](https://engineering.atspotify.com/2026/9/portal-by-spotify-cut-my-claude-code-token-usage-by-90)，Spotify Engineering，2026 年 9 月 3 日
- [spotify/portal-ai-plugins](https://github.com/spotify/portal-ai-plugins)：`plugins/shunt/` 的 README、`evals/benchmarks.json`、`evals/hook-evals.json`、`evals/run.sh`、`evals/fixtures/`
- [Hacker News 的帖子](https://news.ycombinator.com/item?id=49571465)（277 分 / 176 条评论，2026 年 9 月 4 日）
- [anthropics/claude-code issue #72940](https://github.com/anthropics/claude-code/issues/72940)（2026 年 7 月 1 日）

复现用场景的行数，是在 2026 年 9 月 10 日获取上述仓库 `main` 分支的文件后数出来的。README 的表格于 2026 年 12 月 25 日确认。原文还提到"四分之一的工程负责人每月在每位开发者身上花 200 到 500 美元的 token 费用"和"预计到 2028 年 AI 编程费用将超过开发者的平均年薪"，我没有核实，所以没有使用。
