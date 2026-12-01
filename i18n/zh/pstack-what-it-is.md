---
title: "把 pstack 的手册和 README 对照着读了一遍"
emoji: "🥔"
topics: ["ai", "claudecode", "エージェント", "考察"]
published_at: "2026-12-01"
---

有一个中文网站叫「pstack 原理与实践手册」。它把 pstack v0.15.48 汇总成了 1 页手册。开头是这样写的。

> pstack 的核心目标不是让 AI 一次写出更多代码，而是先把单个代理的思考深度、隔离边界和验证门禁做扎实，再把工作拆成可并行的安全单元。

pstack 本身不是这个网站的作者做的，而是 poteto 在 Cursor 的插件集里公开的。这篇文章把手册网站和原仓库的 README 对照起来，梳理 pstack 到底是什么，再拿它和我自己的规则作比较。

先说结论。

> pstack 的原则和我让 Claude Code 读的规则有不少重合，而在模型的用法上方向相反。所以我想模仿的，与其说是原则的文字，不如说是两种结构：用一个默认入口把工作分派到相应的作业类型，以及给原则起名字，让它可以按名字调用。

---

## 用大白话说

让 AI 写程序时，人往往每次都要在给 AI 的指示文字（提示词）里把"怎么推进"写得很细。pstack 就是把这套推进方式事先打包好的工具箱。做它的是 poteto，一位在 Cursor 公司工作的工程师，这家公司做的是用 AI 写程序的工具。

使用的人先设置一次要用哪个 AI。之后每逢需要细致处理的工作，就在 `/poteto-mode` 这个调用的一句话后面，写上想做的事和"做到什么算合格"。于是 AI 会从修复程序的故障（修 bug）、新功能、提速等 22 种作业类型里挑出合适的，按那套步骤推进。说明书里写着，工作开始时它会读一份 24 条规则的清单，并用上适合当下场景的那些（我没有运行过）。这个中文网站，是另一个人（qiwihui）整理的这个工具箱的使用手册。

这篇文章把那 24 条规则，和我让自己的 AI 读的规则做了对照。结论是：重合的规则不要再加，只模仿把工作分派到作业类型的这套结构，看起来比较合适。

## 关于这篇文章

我读的是 qiwihui 的手册网站（包括嵌在页面里的 playbook 和原则清单）、原仓库 `cursor/plugins` 里 pstack 的 README，以及 qiwihui 的 `pstack-all` 仓库的 README。各个技能的 SKILL.md，以及 README 里指引的 pstack 指南，我没有读。

我没有安装 pstack。以下只是读文档范围内的内容。

## pstack 是 poteto 为 Cursor 做的插件

原 README 从自我介绍开始。说 poteto 在 Meta、Netflix、Cursor 参与过数百万行代码，并在 React 核心团队帮忙开发和维护 React Compiler。接着写道：

> throughput without quality is not a goal i aspire to. if you want to go fast, go deep first.
>
> （没有质量的产出量，不是我追求的目标。想走得快，就先走得深。）

手册网站的标题上方，也原样放着这句"if you want to go fast, go deep first"。

用法分两步。先用 `/setup-pstack`，按角色选择要用的模型和推理预算。之后每逢需要严谨的工作，就在请求时加上 `/poteto-mode`。README 把 `/poteto-mode` 称为默认入口，另外还列出了 `/how`、`/why`、`/interrogate` 这类可以直接调用的 30 多个技能。`/poteto-mode` 会把请求套进 22 个 playbook 中的一个，把该 playbook 的步骤原样抄到 ToDo 列表的开头，然后才开始行动。包括调查、修 bug、性能、新功能、重构、原型、照看 PR、合并、通宵自主运行等。如果没有合适的 playbook，`/figure-it-out` 会为这项工作拼出一套步骤。

原则有 24 条，每条原则就是一个小技能。`/poteto-mode` 在工作开始时读原则的索引，其他技能可以按名字引用原则。许多原则带有条件，比如 Attack the Premise 用于"基于同一前提的修复失败了 2 次以上时"。手册网站为每条原则准备了"apply Attack the Premise: ..."这样可以直接粘贴的一句话。

模型的默认设置也写在 README 里。委派出去的代码工作（新功能、重构、修 bug、性能、hillclimb），以及写作和判断，都用 Opus 5.5 以 xhigh 运行，任何角色都不会在 xhigh 之上运行。接着写道：

> outside a review panel, fable 5.2 runs only when you name it or after two opus 5.5 runs of the same brief fail.
>
> （除了评审小组之外，Fable 5.2 只有在你点名指定，或者同一个任务书让 Opus 5.5 失败了 2 次之后，才会运行。）

在 Claude Code 里，把原仓库作为 marketplace 添加进去也能装。这时命令会带上 `/pstack:poteto-mode` 这样的前缀，用到只有 Cursor 才有的功能的步骤，会留下 1 行注记然后跳过，README 是这么写的。

![小黑（sumi）把写着「目标与合格条件」的便条投进标着 /poteto-mode 的邮筒口。墙后面，便条顺着滑槽落下，一个小土豆分拣员把它放进「22种模板」的某个抽屉](/images/pstack-what-it-is/zh/01-one-door.webp)

## 手册是摘要，镜像的新增是面向 Antigravity 的

手册网站的作者是 qiwihui，不是原 pstack 的作者。网站末尾写着"pstack v0.15.48 · cursor/plugins/pstack & qiwihui/pstack-all"。

`pstack-all` 是这样一个仓库：把 `cursor/plugins` 里的 pstack 原样复制成镜像，再加上面向 Claude Code 和 Google Antigravity 生成的分发物。按 GitHub 上的信息，它创建于 2026 年 11 月 25 日，还有一个文件记录了所复制的原提交和版本（0.15.48）。Claude Code 可以直接从原仓库安装，所以就对比 README 的范围而言，我认为这个镜像最主要的新增是面向 Antigravity 的转换（手册网站本身，即便对 Claude Code 也介绍了从这个镜像安装的步骤）。

网站的内容，是在原 README 的摘要之上，加了作为手册的补充。有 8 个高频请求方式的例子、6 组常见错误与正确做法的对照，以及 L1 到 L4 的 12 项练习清单。常见错误的第 1 条，是在提示词里手写顺序，比如"先 /architect，再 /arena，再 /interrogate"；正确做法是"只把目标和合格条件交给 `/poteto-mode`，让 playbook 去编排步骤"。

## 我的看法

读完这 24 条原则，我最先想到的是"我知道这个"。至少有 4 条，和我让 Claude Code 读的规则很接近。

- Laziness Protocol（优先删除，以及解决问题的最小改动）和我的"变更只动必要的地方"。不过 pstack 这条，还包含了偏向删除方向的倾向。
- Migrate Callers Then Delete Legacy APIs（调用方迁移完之后，在同一波里删掉旧 API）和"不保留向后兼容——已废弃的路径要删掉。不要加兼容层或 fallback。"
- Boundary Discipline（把检查集中在系统边界）和"输入在边界处校验"。
- Prove It Works（说完成之前，用真的东西而不是替代品来验证）和"先定成功条件，验证之后才算完成"。这条 pstack 更进一步，说到了"用真的东西"。

![小黑左右手各举一张纸，分别写着「pstack 的原则」和「我自己的规则」，用橙色线把对应的行连起来，中间红字写着「几乎一样」](/images/pstack-what-it-is/zh/02-same-rules.webp)

另一方面，也有方向相反的地方。就是模型的用法。我的规则是：想把 Opus 5.5 的 effort 提到 high 以上时，先试 Fable 5.2 的 high，再考虑 xhigh。pstack 则是把委派出去的工作一开始就用 Opus 5.5 的 xhigh 运行，Fable 5.2 只在点名指定，或者 Opus 失败 2 次之后才运行。哪个对，我没有测过，所以不知道。不过，如果把 pstack 整个装进来，这两套方针就会并排出现在同一个环境里。重合的原则，只是措辞不同的同一条规则各摆了两份，而方向相反的方针，会让 AI 不知道该听哪个。换作是我，不会把原则的文字装进来。

我想模仿的是结构。一是定下默认入口，把工作分派到作业类型。手册网站列出的"常见错误"第 1 条是"手写顺序"，我认为这是为了让人不必每次都自己拼步骤。其实我写这个博客文章的流程，也是同样的形状。一请求写文章，每次都走同样的步骤（读一手信息、写、核对、送去评审、翻译、做插图），这些步骤在 SKILL.md 的工作流章节里是带编号写好的。只是我没有像 pstack 那样，规定开始之前先把这些步骤抄进 ToDo 列表。

二是给原则起名字，让它可以按名字调用。规则埋在文章里的时候，想说"请遵守刚才那条"，就只能去找那句话再贴出来。有了名字，一句"apply Attack the Premise"就够了，其他技能也可以用同一个名字指向它。在上一篇文章里，我写过 Uber 把"要保留的要求"和"面向当下模型的措辞"分开的事。我认为带名字的简短原则，是容易放到"要保留的要求"那一侧的形式。

## 如果只带走一件事

在装 pstack 之前，先把 24 条原则和模型的默认设置，与自己的规则文件并排看一遍。重合的原则不装，方向相反的方针在两者之间定下一个，只带走自己手头没有的原则，以及把工作分派到作业类型的结构。

![小黑给一张张简短的规则卡贴上名牌，其中一张写着「Attack the Premise」，旁边的机器人在对话框里说「apply Attack the Premise」，点名这张卡。下方蓝字「起个名字，再点名调用」](/images/pstack-what-it-is/zh/03-name-tags.webp)

出处：qiwihui「[pstack 原理与实践手册](https://pstack.qiwihui.com/)」（v0.15.48）。poteto「[pstack](https://github.com/cursor/plugins/tree/main/pstack)」的 README（cursor/plugins）。qiwihui「[pstack-all](https://github.com/qiwihui/pstack-all)」的 README。各个技能的 SKILL.md 和 pstack 的指南我没有读。pstack 我没有试过。
