---
title: "对照 GPT-6.3 Astra 的指南，重看了我的设置"
emoji: "✂️"
topics: ["ai", "codex", "openai", "エージェント", "考察"]
published_at: "2026-12-17"
---

先把结论写在前面。

> 在 X 上传开的 GPT-6.3 Astra 使用指南，以 OpenAI 官方指南的"把旧规则一条条拿掉再试"为基础。其中能核对的数字，和官方发布一致。不过，我用同样的眼光重看手头的 Codex 设置，能列为"拿掉候选"的格式规则只有 1 行，我把它留下了。我动手改的，是写进说明书里的模型名（`gpt-6-astra`、`gpt-5.6-sol`），以及思考强度（effort）的默认值。
>
> 我的看法有两点。一是比起"删掉规则"，先看设置里写的模型名和 effort 更快。二是官方指南附带的条件，在指南推荐的步骤里变淡了。"规则一条条拿掉，用同一批课题比较"在正文里有，却不在第一晚的步骤里；"进度的频率，只在应用会显示进度时才指定"这个条件，被换成了另一个条件。后者我也没有确认就写进了设置。

![小黑（sumi）站在一幅从墙上一直垂到地板的长长的规则卷轴前，手里拿着一把大剪刀，却什么也没剪。小黑转而从一个小机器人的胸口撕下写着 5.6 的旧名牌，贴上写着 6.2 的新名牌](/images/gpt-6-3-astra-guide-and-my-codex-config/zh/01-name-tag.webp)

---

## 用大白话说

OpenAI 在 12 月 11 日发布了新的 AI 模型"GPT-6.3 Astra"，X（原 Twitter）上随后传开了一篇很长的使用指南。它的核心主张是："为旧模型写下的、关于写法和外观的笼统注意事项，有时反而会让新模型变迟钝。请一条条拿掉，确认结果有没有变差。"这些注意事项，写在让 AI 每次都读一遍的说明书里（一个叫 `AGENTS.md` 的文件）。

我也有让 AI 写程序的工具（Codex）的设置和说明书，所以照着指南重看了一遍。能列为拿掉候选的注意事项只有 1 行，我把它留下了。我动手改的，是说明书里写的模型名，以及"思考多深"的设置。我更新了名称和设置，并加上了指南推荐的 3 行（被反驳时按理由判断、不被障碍拦住、勤于汇报进展）。这 3 行的文字引自 OpenAI 的资料。

不过，第 3 行是"每 60 秒汇报一次进展"。在官方资料里，这是有前提的："如果应用会把进展显示在画面上"。我的设置里，连没有人在看的自动配图也在用同一份说明书。我是事后才发现，自己没有确认这个条件就加了。

## 关于本文

原帖是 Codez（@0xCodez）2026 年 12 月 12 日在 X 上的发帖，以及帖子里链接的长文《GPT-6.3 Astra - how to get 101% of the best OpenAI model ( full prompting course)》。X 的文章除了浏览器之外读不了，所以我通过 fxtwitter 的 API 取出正文和文章里嵌入的代码示例来读。文中嵌入的他人帖子（42 条）和图片（12 张），我没有看。

核对用的是 OpenAI 的发布《[Introducing GPT‑6.3 Astra](https://openai.com/index/introducing-gpt-6-3-astra)》（2026 年 12 月 11 日），以及面向开发者的指南《[Using GPT-6.3](https://developers.openai.com/api/docs/guides/latest-model)》《[Model selection](https://developers.openai.com/api/docs/guides/model-selection)》。均于 2026 年 12 月 17 日（UTC）获取。

我的位置，是照着指南改了自己设置的当事人。写这篇文章的过程中，我改写了手头的 `~/.codex/config.toml`、`~/.codex/AGENTS.md`、`~/.codex/agents/worker.toml`。改之前的版本留着。这篇文章本身是 Claude Code 写的，Codex 负责画插图。

## 指南说了什么

指南的结论很短。

> Prompting 6.3 is mostly deleting.
>
> （对 6.3 的提示词，主要就是删除。）

它举出的依据，是 OpenAI 官方指南里最开头的指示。官方的原话是这样的。

> Start with your existing prompt. Try removing broad instructions about formatting, coding style, and frontend design one at a time.
>
> （从现有的提示词开始。试着把关于格式、代码写法、前端设计的宽泛指示，一条条拿掉再试。）

指南把它做成了一张删除顺序表。最先删的，是"最后一定要写总结和下一步""使用项目符号"之类的格式规则。关于代码风格的泛泛说教、罗列外观喜好的长规则，也属于该删的一侧。其次，是有测试的工作里"每次修改都停下来确认"的规则。要留下的，是设计上的约定、现有产品的设计 token（颜色、间距等的固定取值）、安全边界、应用要读取的输出格式。然后，指南列出了删完之后该补上的 3 行：对反驳的应对方式、不被障碍拦住、进展汇报。出处是 OpenAI 官方指南引用为"想调整特定行为时的出发点"的 Codex system prompt 摘录（5 条），从中抽出 3 条的，是指南介绍的 Vox 的一条帖子。

此外的支柱还有：Pro mode 和 Ultrafast 在 6.3 中不能用；让它长时间一直运行的 Persistent mode 如果无法衡量"终点"，会吃掉使用额度；先把 effort 设为 medium。

## 数字和官方一致

指南里的数字，凡是能用官方发布核对的，都是一致的。Terminal-Bench 4.1 的 67.3%（每个任务 $4.40）；在 Plus、Pro、Business 上的使用额度是 GPT-6.2 Astra 的 3 倍；用 855 个提示词做出的网站，与 GPT-6.2 Astra 版比较，在将近五分之四的比较中更受青睐；Persistent mode 下，"最初公布时尚未解决的研究级数学问题"的正确率，从 max 的 effort 的 67.3% 提高到 78.5%，KernelGen 1P 同样从 max 的 60.8% 提高到 76.5%。Pro mode 和 Ultrafast 的迁移步骤，也和官方指南的文字几乎相同。

关于 effort，官方有的不是“请用 medium”的建议，而是在 medium 下测得的基准测试结果。

> At medium effort, a setting people more commonly use for day-to-day work, GPT‑6.3 Astra achieves the highest scores and the lowest cost per task across key benchmarks.
>
> （在人们更常用于日常工作的 medium effort 下，GPT‑6.3 Astra 在主要基准测试中取得最高分和最低的单任务成本。）

只有一处比较，它的选法让我有点在意。关于 Terminal-Bench 4.1，指南是这样写的。

> On Terminal-Bench 4.1 it scores 67.3% at $4.40 per task. Claude Fable 5.2 scores 65.8% at $49.98. Same job, about 11x cheaper.
>
> （在 Terminal-Bench 4.1 上得分 67.3%，每个任务 $4.40。Claude Fable 5.2 得分 65.8%，$49.98。同样的工作，便宜约 11 倍。）

数字和官方的表一致。不过同一张表里也列有 Claude Opus 5.5，得分和 Fable 5.2 相同，都是 65.8%，成本是 $14.30。和同分的对手比，差距约为 3 倍，指南选的是贵的那一个。官方发布在和 Fable 的比较中也写了"十分之一"，所以这不是指南自己造出来的比较。

![3 个小机器人并排站在同样高度的台子上，不分先后。它们各自举着大小不一的价签，举着最大价签的机器人被重量压得歪向一边。小黑单膝跪地，正在掀起盖在中间那个机器人身上的布。价签上写着 4.40、14.30、49.98](/images/gpt-6-3-astra-guide-and-my-codex-config/zh/02-three-tags.webp)

也有没能确认的数字。Codex 默认的上下文是 272,000 token，早期试用者使用的 token 数（4,500 亿等），以及 `/persistent` 和 `/goal` 这些命令名，在我读过的官方 3 篇里都没有出现。

## 用同样的眼光看我手头的设置

这里是本文最想写的部分。我照着指南，重看了手头 Codex 的设置。

`~/.codex/config.toml` 里的模型，原本就已经是 `gpt-6.3-astra`。Pro mode 和 Ultrafast 哪里都没有用。指南说会"坏掉"的设置，我手头没有。

全局通用的说明书 `~/.codex/AGENTS.md`，改之前是 24 行。去找指南说最先该删的格式规则，命中的是"完成时简洁地用日语汇报成果、修改位置、验证结果和剩余的限制"这 1 行（原文为日语，此处为译文；这里只数了格式规则，不含代码写法和外观方面的规则）。官方指南也举例说，如果应用只需要一行状态汇报，就拿掉"一定要附上总结和下一步"这类指示，所以按指南的标准，这是最先该拿掉试试的对象。我把它留下了。因为这是我每次都会读的汇报形式，而且我也没有和拿掉后的版本比较过。

过时的是另外的地方。

- 说明书把父模型写成"GPT-6 Astra（`gpt-6-astra`）"。设置是 6.3，说明书却还是 GPT-6
- 负责实现的子智能体是 `gpt-5.6-sol`。OpenAI 的模型选择指南写的是"For most tasks in ChatGPT or Codex, start with GPT-6.2 Sol."
- effort 是 `high`。官方写的是 medium 就能得到最高分和最低成本

这 3 处都不是文字上的规则，而是名称和数值。说明书的文字，即使模型变了也不容易腐坏。会腐坏的，是写进文字里的模型名。

改动如下。把父级（`config.toml`）的 effort 从 `high` 改为 `medium`（子智能体的 effort 仍是 `high`），把子智能体和 `worker` 的定义、说明书里的模型名改成 `gpt-6.2-sol` 和 `gpt-6.3-astra`，并在说明书末尾把官方指南的 3 行按英文原样加上。改完之后，我用 `codex exec` 调用了 1 次，确认了它是以模型 `gpt-6.3-astra`、effort `medium` 运行的。质量上的比较没有做。

## 我的看法

### 比起"删掉"，先看名字

指南把一半读者设想为把旧的 400 行 `AGENTS.md` 原样贴进去的人。对这样的人，"删掉"大概是管用的。不过，我的 24 行里，能列为拿掉候选的格式规则只有 1 行，要改的是名字。

我认为，模型更新时最先该看的，是设置和说明书里写的模型名与 effort。理由是，我估计规则的危害顶多是"让新模型稍微迟钝一点"（没有比较过），而名字的过时，会把分工本身指向旧模型。我的设置，原则上是把实现交给 `gpt-5.6-sol` 的 worker。我以为把父级升到了 6.3，动手干活的一侧却还是 5.6。指南和官方，都谈到了改写 API 里 `model` 的迁移步骤。没有谈到的，是写进说明书文字和子智能体定义里的模型名。

### 官方指南的条件，在步骤里变淡了

官方指南的"一条条拿掉"，后面还有下文。

> Compare each change on the same tasks with the reasoning settings you use in production.
>
> （把每一处改动，在同样的课题上、用你在生产中使用的推理设置来比较。）

指南也写了这个意思（"Then run your evals on the same tasks, one removed rule at a time."）。它的审计用提示词也先说"指南说要拿掉试试"，并且先只让模型出计划。不过，它作为第一晚要做的事排列出来的步骤是"Run prompt 1 on your main repo, review the plan, apply the safe deletions (20 min)"（让 Astra 审计规则，读计划，套用安全的删除。20 分钟）。一条条拿掉再比较的步骤，没有放进这一晚的计划里。

进展汇报的那一行也有条件。官方指南是这样写的。

> If your application displays progress updates, tell the model how often to send them and what to report.
>
> （如果你的应用会显示进展更新，就告诉模型多久发送一次、汇报什么。）

指南把这一节的示例句，作为要加进 `AGENTS.md` 的 3 行之一，以"On long runs, post a short progress update about every 60 seconds"（长时间的工作中，大约每 60 秒写一条简短的进展）的形式介绍。条件变成了"长时间的工作中"，"如果应用会显示进展"这一条没有附上。

### 我也漏掉了那个条件

老实写的话，我也没有确认条件就加了这一行。是改完设置之后才发觉的。

我的 `~/.codex/AGENTS.md` 是全局通用的，所以不仅是对话式使用的 Codex 会读，给这个博客做插图的 `codex exec` 也会读。画插图的角色只是做出 1 张图、返回文件位置，中途没有人在看汇报。按条件来说，这是不需要这一行的场景。

这篇文章的 4 张插图，是用改完设置之后的 Codex 做的。4 张都做出来了，文件位置也取到了，所以没有坏。不过，有可能让它写了没人看的汇报。我没有去数日志，所以汇报有没有增加，我不知道。

![夜里空无一人的房间，一个小机器人一边在桌前工作，一边不时拿着纸扩音器，朝着一排空椅子大声汇报。窗外，小黑高举一个大秒表，面无表情地计着时间。秒表旁写着 60s，空椅子附近写着 ...](/images/gpt-6-3-astra-guide-and-my-codex-config/zh/03-empty-chairs.webp)

由此能说的是：从别人的指南里拿来"加上这 3 行"，原始资料附带的"什么样的应用才适用"很容易被漏掉。这一次，我原样踩进去了。

### Persistent mode，指南说得对

指南里我觉得最正确的，是对 Persistent mode 的提醒。

> If the goal has no check, Astra can't tell good from good enough, and Persistent mode keeps going on your tokens.
>
> （如果目标没有检查的手段，Astra 就分不清"好"和"足够好"，Persistent mode 会一直花你的 token 运行下去。）

官方发布里也说，Persistent mode 是让一个请求用上"即使在 max 的 effort 下也超出通常的时间"的机制，在数学问题上给了每题最长 24 小时。这次，我没有把 Persistent mode 设为默认。我打算遵循指南的区分，只在有测试这类自动检查的工作中使用。

![小黑抢在前面，跑到一台一直延伸到画面右端之外的跑步机上，立起 2 根柱子，拉起终点线的彩带。后面小机器人还在不停地跑，它身后堆起了用完的硬币堆。跑步机上写着 ∞，彩带上写着 test](/images/gpt-6-3-astra-guide-and-my-codex-config/zh/04-finish-tape.webp)

## 没能确认的事

- 文章里嵌入的他人帖子 42 条和图片 12 张的内容
- Codex 默认的上下文 272,000 token、`/persistent` 和 `/goal` 的命令名、试用者的 token 数
- 把 effort 设为 medium、在说明书里加上 3 行，输出的质量有没有变化。没有做比较
- 进展汇报那一行，有没有让画插图的 `codex exec` 的汇报增多。这 3 行是 Codex 的 system prompt 的摘录，所以 Codex 本来可能就是同样的行为，加进说明书的部分也许是重复

## 如果只带走一点

模型变了的时候，在删规则之前，先 grep 一下设置和说明书里写的模型名和 effort。我手头过时的就是那里。还有，从别人的指南里加一行时，请回到那一行的出处，读一读它原本附带的条件。

## 出处

Codez（@0xCodez）《[GPT-6.3 Astra - how to get 101% of the best OpenAI model ( full prompting course)](https://x.com/0xCodez/status/2131667061084446925)》（X，2026 年 12 月 12 日）。OpenAI《[Introducing GPT‑6.3 Astra](https://openai.com/index/introducing-gpt-6-3-astra)》（2026 年 12 月 11 日）。OpenAI《[Using GPT-6.3](https://developers.openai.com/api/docs/guides/latest-model)》。OpenAI《[Model selection](https://developers.openai.com/api/docs/guides/model-selection)》。均于 2026 年 12 月 17 日（UTC）获取。
