---
title: "按场景整理并翻译 pstack 的命令"
emoji: "🗂️"
topics: ["ai", "claudecode", "エージェント", "スキル"]
published_at: "2026-12-07"
---

12月1日写「[把 pstack 的手册和 README 对照着读了一遍](/articles/pstack-what-it-is)」的时候，我没有读各个技能的 SKILL.md。这次读了。目的是让 pstack 的命令能用日语查到。

README 里有一张36个命令的表。就在那张表的上方，它这样写入口命令 `/poteto-mode`。

> runs most of these for you when a step needs them (`why`, `architect`, `arena`, `swarm`, `interrogate`, `unslop`, `no-comments`, `technical-writing`, `tdd`, and the principles). the table below is for when you want one directly
>
> （当步骤需要时，它替你运行其中的大部分（why、architect、arena、swarm、interrogate、unslop、no-comments、technical-writing、tdd，以及那些原则）。下面的表，是给你想直接用某一个的时候准备的。）

先把结论写在前面。

> 36个里有13个，是 `/poteto-mode` 在工作途中直接调用的命令。要记住名字自己输入的，主要是剩下的23个，这些按场景排好就能查。README 的表里没有区分这两类的列，所以我在翻译的时候加上了。AI 仅凭用户说的话就自己加载的命令，只有 `/setup-pstack` 这1个。

---

## 用大白话说

pstack 是一个工具箱，把让 AI 写程序时的做事方式打包在一起。它是 Cursor 这家公司的工程师 poteto 做的。工具通过以 `/` 开头的简短调用词（命令）来使用。数下来有36个，说明全是英文。

不需要把36个从头背到尾。其中13个，是入口命令 `/poteto-mode`（放在希望认真做的任务开头的一句话）在工作途中需要时自己去用的。剩下的23个，主要是要人记住名字去输入的。说明书里的一览表把这两类不加区分地排在一起。

这篇文章把36个说明翻译了过来，分成「`/poteto-mode` 用的」和「人输入的」，再按使用场景重新排列。按 pstack 文档的说法，AI 看到人提要求的话，就自己打开命令的步骤说明来用的，只有最初做设置用的那1个。其余的，是在人输入名字的时候，或者 `/poteto-mode` 在途中打开它的时候才被用到。所以需要一张能查到名字和用处的表。

## 关于这篇文章

我读的是 `cursor/plugins` 仓库里的 pstack。版本是 v0.15.51，2026年12月7日获取的 main 的最新提交（dc596cc）。技能有60个，其中24个是以 `principle-` 开头的原则，剩下的36个就是 README 表里的命令。

README、`/poteto-mode` 和 `/poteto-help` 的 SKILL.md、指南的第2页和第10页、面向 Claude Code 的对应表（仓库里把这份文档叫做 adapter），这些我读了全文。60个 SKILL.md，每一个都读了开头的设置栏（frontmatter），正文只做了词语搜索。22个 playbook（按工作类型写的步骤说明）也只挑出了出现技能名的行，没有通读。指南剩下的8页没有读。

pstack 现在装在我手边的 Claude Code 里（12月1日的文章里写的是「没有装」）。不过装的是哪个版本，我没有确认。为了这篇文章，我也没有运行任何命令。下面说的，是读文档和文件、数出来的范围内的事。数字是我自己数的，数法每次都会写明。

命令名按 Cursor 里的写法（`/how`）来写。在 Claude Code 里前面要加 `pstack:`，变成 `/pstack:how`。

## 36个里有13个由 /poteto-mode 调用

README 括号里出现的命令是9个。读 `/poteto-mode` 的 SKILL.md，里面列着「这种时候用这个技能」的对应。

> Code → name the data shape first. Across a function boundary → **architect**. Fan-out → **swarm**. Bakeoff → **arena**. Contested design → **interrogate**.
>
> （写代码，先给数据的形状起名字。跨函数边界，用 architect。要分头做，用 swarm。要比较着选，用 arena。设计有争议，用 interrogate。）

同一个列表里，还有 README 括号里没有的名字。测出了数字就用 `benchmark-checklist`，长时间的工作或无人看管的工作就用 `show-me-your-work`。还写着，没有合适 playbook 的工作交给 `figure-it-out`。22个 playbook 当中，Bug fix 调用 `why` 和 `tdd`，Autopilot-full 在汇报的地方调用 `ketchup`。

从 SKILL.md 和 playbook 两边把名字拣出来，一共13个。也就是 README 括号里的9个，加上 `benchmark-checklist`、`show-me-your-work`、`figure-it-out`、`ketchup` 这4个。

| 命令 | README 说明的翻译 | `/poteto-mode` 调用它的场合 |
| --- | --- | --- |
| `/architect` | 要写跨函数边界的代码之前，想先把调用方的用法、类型和模块形状定下来。 | 写跨函数边界的代码时 |
| `/arena` | 想对同一件事并行做 N 次尝试，再把每次最好的部分拿过来。 | 要比较候选并选一个时 |
| `/swarm` | 想让 N 个并行的 worker 分头处理不同的切片或竞速，然后拿到一份汇总报告。 | 要分头并行时 |
| `/interrogate` | 手上有一份 diff，想让不同的模型来设法把它弄坏，只留下被一次运行证实的发现。 | 设计有争议时 |
| `/unslop` | 在整理文字。去掉 AI 的痕迹。 | 写文字时（包括回复） |
| `/technical-writing` | 分层的文档标准（Diátaxis + Google developer style + STE + Global English），用于文档、RFC、README、PR 说明、提交信息。 | 写文档、PR 说明、提交信息时 |
| `/no-comments` | 评审前剥掉注释；启动 Comment Sicko，修掉被接受的发现，并为注释所声称的约束提供编码方式。 | 提交评审之前 |
| `/benchmark-checklist` | 跑了基准测试，或测到了提速或退化。在报告或据此行动之前审查这个数字（限制因素、调优、错误、重复运行、端到端的相关性）。 | 出现自己测出来的数字时 |
| `/show-me-your-work` | 想要一条可供评审的决策记录。把决策记到一个可以提交的 TSV 里。 | 长时间的工作、无人看管的工作 |
| `/figure-it-out` | 自带的 playbook 都不合适。为这项任务设计一份严谨、可审计的 playbook。 | 大型的、横跨多处的、无人看管的工作，或没有合适 playbook 的任务 |
| `/why` | 想知道某样东西为什么这样做。从记录而不是代码回答：引入它的提交和 PR 讨论，以及之后的每次改动；线索太少时再用其他来源。引用作者写下的话，标出自己的推断，并说明记录回答不了什么。 | Bug fix 里缩小原因时（回归历史）、Investigation 里被问到动机时 |
| `/tdd` | 在修 bug，而且有一条便宜的本地测试路径。先写失败的测试，再修。 | Bug fix 里有便宜的本地测试时 |
| `/ketchup` | 想知道这个对话自你上一条消息以来变了什么，用平白的话和小图说明，并列出每一项在等你的事，仅凭这条回复就能做决定，即使回复因此变长。 | Autopilot-full 的汇报 |

第3列是我从 `/poteto-mode` 的 SKILL.md 和 playbook 里拣出来的。README 的表里没有这一列。

这13个也可以直接输入。README 也给了 `/interrogate review this pr.` 这样的例子。不过，指南的第10页把「向 `/poteto-mode` 提要求时罗列技能名」列为第一个坑。

> "use /architect then /arena then /interrogate" reorders steps the playbook already sequences. State the goal and constraints. Name a skill only to override a default.
>
> （写「用 /architect，然后 /arena，然后 /interrogate」，会打乱 playbook 已经排好的步骤顺序。说明目标和约束就好。只有想覆盖某个默认选择时，才点技能的名字。）

例子里出现的3个，都在这13个那一边。

![桌上有一叠用红字写着「36」的卡片。一条橙色箭头从这叠卡片指向写着「13」的箱子，一条蓝色箭头指向小黑手边的「23」。一个土豆形的小机器人自己从箱子里取卡片。小黑把卡片像扇子一样拿在手里，用自己的手抽出一张](/images/pstack-commands-in-japanese/zh/01-two-trays.webp)

## 自己输入的23个按场景查

剩下的23个，在 `/poteto-mode` 的 SKILL.md 和 playbook 里都没有作为调用对象出现（只有 `/setup-pstack` 作为写设置的命令被提到了名字）。想用的话，基本上要自己输入。

不过，我数的只是 `/poteto-mode` 的 SKILL.md 和 playbook 直接点名的那些。被调用的技能还可能再去用别的技能。`/interrogate` 用 `in-your-own-words` 来复述意图，`/teach` 会运行 how 和 why。原则 type-system-discipline 则指引说，TypeScript 的语法请看 `typescript-best-practices`。再往下我没有追。

README 的表把36个排成一列，所以我按场景重新分了组。分法是我自己的。说明是 README 的「use it when」一列，没有删减地翻译过来。

### 入口和设置

| 命令 | README 说明的翻译 |
| --- | --- |
| `/poteto-mode` | 任何非琐碎任务的默认入口。 |
| `/poteto-help` | 你刚接触 pstack，或不确定哪个技能、playbook 或原则合适。它弄清你想做什么，回答那一部分，并给你一条可以直接输入的提示词。只在你输入 `/poteto-help` 时运行。 |
| `/setup-pstack` | 想为每个角色挑选 pstack 使用的模型。它检测你可用的模型，并写一条配置规则。 |

### 开口之前，先把要说的话理清

| 命令 | README 说明的翻译 |
| --- | --- |
| `/in-your-own-words` | 想让智能体在开始之前，把你的目标和问题复述一遍。只在你输入 `/in-your-own-words` 时运行。 |
| `/sharpen` | 想在发送之前把一条提示词改得更深，而不是更大：顶尖的专业人士会做而你没有要求的事、他们会从哪些原始材料入手、他们的方法和工具，以及一个证明结果正确的外部检验。它交还改写后的提示词，这条提示词要求智能体把凡是实验能定夺的选择都做成原型，把产品和偏好上的选择留给你。它不做任务本身。只在你输入 `/sharpen` 时运行。 |
| `/reframe` | 你说不出自己在做的东西叫什么，所以没法向智能体说清楚。它从你的文件和你自己的话出发。如果这些话可能指向不止一个问题，它列出可能的两三个，附上区分它们的迹象，并选出最可能的一个。然后给出 8 到 12 个专业术语，按它们会在多大程度上改变你要做的东西排序，每个都对应到你描述中它所命名的部分，以及一个它核对过链接的真实项目。它还从两三个用别的名字解决过同一问题的相邻领域借用术语，说明每个类比在哪里失效，然后用这些新词重写你的描述。只在你输入 `/reframe` 时运行。 |

### 理解代码

| 命令 | README 说明的翻译 |
| --- | --- |
| `/how` | 想要一份关于某个子系统如何运作的讲解。 |
| `/teach` | 想真正理解一处改动或一个子系统，而不只是看个摘要。它运行 how + why，并织成一份平白的解释，一张图一张图地搭起来。 |

问原因的 `/why` 在13个那一边，不过 README 里也有单独输入它的例子（`/why is this feature flag not on yet?`）。

### 追上离开期间的工作

| 命令 | README 说明的翻译 |
| --- | --- |
| `/recall` | 你正要开始或恢复工作，想把自己最近在某个话题上的上下文，从自己的聊天记录和共享记录中重建出来，以一份简短的现状简报交还给你。 |
| `/ketchup-video` | 想把 `/ketchup` 的汇报做成一段带字幕的幻灯片短视频，等你定夺的事项以文字列在视频下方。 |
| `/bro` | 想把上一条消息用平白的人话、不带术语地复述一遍。 |

### 检查改动

| 命令 | README 说明的翻译 |
| --- | --- |
| `/blast-radius` | 手上有一处看起来很小的改动，想知道它还可能弄坏什么；让它安全的那一个事实要靠运行代码来证明，而不是靠断言。 |
| `/typescript-best-practices` | 你在读或改 TypeScript。它把 type-system-discipline 原则落到语法上。 |

### 建立和维护验证的机制

| 命令 | README 说明的翻译 |
| --- | --- |
| `/create-verification-skill` | 你的项目没有脚本化的方式来证明应用的行为。它生成一个带功能地图的项目本地验证技能，适用于任何语言或平台。 |
| `/maintain-verification-skill` | 验证技能的功能地图已经和应用对不上了。一轮读源码加一次实机通跑，最多提一个 PR，只含被证实的修正。 |
| `/create-formal-verification-skill` | 会让竞态、重试、状态机、解析器或 unsafe 代码出错的那种情况，测试够不着。它用合适的工具验证一条性质，并生成一个项目本地技能，在每次改动时重新检查。 |
| `/maintain-formal-verification-skill` | 形式化验证所覆盖的代码，在上次检查之后变了。它更新模型、测试支架或性质以匹配代码，重新运行，并说明每个失败是验证本身的漂移还是代码里的 bug。 |
| `/statechart` | 行为或证明的负责人需要亲眼看到它，而不是去读规格。它检查一个 TLA+ 模型或一份 Lean 4 证明，画成 Mermaid 图，标出每一处违反规则或未证明的缺口，并给出到达每一处的最短路径。 |

按 `/poteto-help` 的 SKILL.md 的说法，create 的这两个，如果项目里还没有，`/setup-pstack` 会在最后各问一次「要不要生成」。

### 养成自己的一套

| 命令 | README 说明的翻译 |
| --- | --- |
| `/automate-me` | 想要一个属于你自己的 `-mode` 技能，根据你实际的工作方式起草。 |
| `/reflect` | 一项长任务落地了，想把这套做法记成一次技能修改。 |
| `/correct` | 你总在为同样的错误纠正智能体。它从历史中挖出错误的类别，在能奏效的最高层级修掉每一类（先架构，再类型、lint 和 CI，再测试，文档放最后），并维护一张表，把每条规则和强制执行它的东西配成对。 |
| `/no-prose` | 想砍掉面向智能体的 markdown 的臃肿。它清点文档、规则和技能，把可强制执行的主张换成代码、类型、lint 或测试，删掉死掉的文字，并丢弃留下来的文字中没通过盲测消融（译注：把这段文字拿掉的版本和原版放在一起，隐去哪个是哪个来比较的测试）的部分。 |

### 其他

| 命令 | README 说明的翻译 |
| --- | --- |
| `/make-bot-ui` | 想要一个页面或仪表盘，上面的按钮通过 webhook 唤醒 Grok Bot，包括发送方密钥的交接和 Tailscale。 |

## 容易混的6组

名字相近的、职责相邻的，`/poteto-help` 的 SKILL.md 以「Close calls」（难以区分的几组）为题整理了6组。翻译如下。

- `/how` 解释代码做什么。`/why` 解释原因。`/teach` 运行其中一个或两个，并把结果讲得平白。
- `/arena` 给每个 worker 同一份任务说明，再把最好的部分合并。`/swarm` 把工作拆成切片或一场竞速，返回一份报告。
- `/interrogate` 评审 diff。`/blast-radius` 找 diff 之外会坏的地方，并证明让这处改动安全的那一个事实。
- `/recall` 跨最近的多个对话重建上下文。`/ketchup` 只覆盖这个对话里自用户上一条消息以来的部分。恢复某一个特定的对话或分支，是 Session pickup 这个 playbook。
- `/figure-it-out` 设计一次严谨的运行。Autonomous run 这个 playbook 把一项任务推到结束条件。
- `/correct` 从反复出现的智能体错误出发，把修正编码进去。`/no-prose` 自上而下审计现有的文档、规则和技能，删掉没通过盲测消融的文字。

![小黑背对着我们站在两扇形状相同的门之间，握着左边的门把手，另一只手又伸向右边的门。左边的门上方有蓝字「/how」，里面是齿轮和传送带的机关。右边的门上方有橙字「/why」，里面是日历和堆起来的文件。脚边的黑猫看着右边的门](/images/pstack-commands-in-japanese/zh/02-how-or-why.webp)

## playbook 没有命令

22个 playbook 不是技能。`/poteto-help` 的 SKILL.md 是这样说明的。

> Playbooks are step lists inside `/poteto-mode`, not skills, so they have no slash command.
>
> （playbook 是 `/poteto-mode` 里面的步骤列表，不是技能，所以没有斜杠命令。）

在 `/poteto-mode` 后面说明要做的事，合适的那个就会被选中。直接点名的说法，同一份文档里也有。它们是英文的固定说法，这里照原文列出。

| 说法 | 被选中的 playbook |
| --- | --- |
| "babysit this pr"、"check on pr 123" | Babysit |
| "land the stack" | Shipping |
| "take over this branch" | Session pickup |
| "pause safely" | Pause safely |
| "full autopilot on this queue" | Autopilot-full |
| "autopilot, don't merge" | Autopilot-stack |
| "run the eval playbook" | Eval |

Babysit 把 PR 推到可合并的状态，然后停在那里。除非你要求 merge、land 或 ship，否则它不会合并。同一份文档还提醒，不加 `/poteto-mode` 就说 "babysit this pr"，可能启动的是 Cursor 自己做同一件事的技能。用日语或中文说同样意思的话，会不会选中同一个 playbook，我没有试过，所以不知道。

22个的一览表是 README 那张表的翻译。

| playbook | README 说明的翻译 |
| --- | --- |
| investigation | 一个只读的问题。x 是怎么工作的，y 为什么这样做，我们确定吗。 |
| bug fix | 复现缺陷，找到根因，并带着运行时证据修掉。 |
| perf | 追踪一处测量到的慢，并对照基线改进。 |
| hillclimb | 针对一个目标，持续而科学地改进某一个指标：循环提出假设，做前后测量，每个被接受的改进一次提交。 |
| runtime forensics | 根据埋点诊断一个正在发生的症状（泄漏、空闲时 CPU 空转、画面异常）。 |
| trace forensics | 诊断一份已采集的性能分析产物（cpuprofile、trace、spindump、堆快照）。 |
| feature | 新的或改动的行为，从一个有名字的数据形状开始构建。 |
| refactoring | 一次保持行为不变的结构或形状改动。 |
| prototype | 一个用完即弃的草图，用来低成本地做出设计或行为上的决定，或通过观察来了结一个经验性的分岔。 |
| visual parity | 两个实现之间像素级一致的 UI。 |
| authoring a skill | 编写或修改一个 SKILL.md。 |
| eval | 盲测一处技能或提示词的改动如何影响智能体的行为。 |
| babysit | 把一个 PR 或一个栈推到可合并的状态：冲突、评审讨论、CI。 |
| shipping | 独立验证一个全绿的栈，然后自下而上地合入其中连续的已验证部分，默认通过 github，可用时通过 origin。 |
| autonomous run | 把一项长任务不停顿地推到完成。 |
| autopilot-full | 把相互独立的 PR 推到合并，每个 PR 一个负责者。一个 swarm 验证每个代码就绪的 head，此后补丁的每次改动都要重新检查。 |
| autopilot-stack | 不含合并的 autopilot-full。构建并验证 PR，留给操作者评审和合入；只有当一个 PR 建立在另一个 PR 之上时，才把它叠上去。 |
| session pickup | 恢复或接手之前某个智能体进行到一半的工作。 |
| pause safely | 干净地挂起进行中的工作，以便之后恢复。 |
| multi-phase plan | 跨多个阶段或多个堆叠 PR 的工作。 |
| worktree cleanup | 清理已合并或被放弃的 worktree 和过期的 iOS 模拟器来腾出磁盘，带安全闸门。 |
| opening a pr | 用小而有序的提交开一个就绪的 PR，标题用 conventional commits 格式，正文用简报的写法。在其他每个 playbook 的末尾被调用。 |

## 原则不用输入，用名字来叫

24条原则也各有一个 SKILL.md，输入 `/principle-prove-it-works` 这样的命令就能加载。不过 `/poteto-help` 的 SKILL.md 写道，用户很少直接调用原则，而是用名字来掌舵。它举的例子是 "apply prove it works. show me the real output."。

要说出名字，先得知道名字。下面把24条从 README 的表里翻译过来。分组也是 README 的。

| 原则 | 分组 | README 规则的翻译 |
| --- | --- | --- |
| laziness-protocol | core（核心） | 偏向删除，以及能解决问题的最小改动。 |
| foundational-thinking | core | 在写逻辑之前使用：选择核心类型和数据结构，安排搭架子与做功能的先后，追问并发的各方共享什么。把数据结构定对，下游的代码就变得显而易见。 |
| redesign-from-first-principles | core | 当作这条需求从第一天起就是基础假设那样重新设计，而不是把它硬接上去。 |
| attack-the-premise | core | 当两个或更多建立在同一前提上的修复都在同一道关卡失败时使用。把前提写下来并直接检验它，然后再写下一个以它为前提的修复。 |
| subtract-before-you-add | core | 先去掉死重、多余的校验和对桩的引用，再在更简单的基础上构建。 |
| minimize-reader-load | core | 数一数问题和答案之间隔了几层，以及读者脑中要记住多少隐藏状态；折叠只有一个调用者的包装，缩小可变的范围。 |
| outcome-oriented-execution | core | 在有明确阶段边界的、有计划的重写和迁移中使用。向目标架构收敛；不要用用完即弃的兼容代码去维持平滑的中间状态。 |
| experience-first | core | 选择让用户愉悦，而不是实现上的方便；宁可交付少而打磨过的功能，不要多而粗糙的。 |
| exhaust-the-design-space | core | 在定下来之前，做 2-3 个相互竞争的原型，并排比较。 |
| build-the-lever | core | 适用于任何非琐碎的工作，而不只是批量工作：编辑、迁移、分析、检查。去构建完成它或证明它的工具（codemod、脚本、生成器，或一个由你的子智能体遵循的技能），而不是手工去做。这个工具就是评审者可以重跑的产物。 |
| model-the-domain | architecture（架构） | 用一个结构来编码领域，而不是散落各处的条件判断。 |
| boundary-discipline | architecture | 把防护集中在系统边界（CLI、配置、网络、外部 API）；信任内部类型，把业务逻辑保持为纯函数。 |
| type-system-discipline | architecture | 让非法状态无法表示，给有语义的基本类型打上 brand，在边界解析外部数据，穷尽所有变体，从权威的 schema 派生。 |
| make-operations-idempotent | architecture | 不管之前的运行进行到哪一步，都收敛到同一个最终状态。 |
| migrate-callers-then-delete-legacy-apis | architecture | 在同一波里迁移调用方并删除旧 API，而不是保留兼容层。 |
| separate-before-serializing-shared-state | architecture | 先消除共享；只有当「只有一个共享写入者」是真实的不变量时，才在结构上做串行化。 |
| prove-it-works | verification（验证） | 在完成任务之后、宣布完成之前使用。对照真实的产物去验证（运行功能、读取实际的值、检查 diff），而不是替代品、自我报告或「能编译」。 |
| fix-root-causes | verification | 把每个症状追溯到系统最先出错的地方，并在那里修。只有当一个防护所处理的状态是正当的，它才算修复。 |
| sequence-verifiable-units | verification | 适用于多步骤的工作（批量扫改、迁移、一连串相似的编辑），以及你如何堆叠提交和 PR。把工作拆成小的单元，每个单元都以一个可验证的状态结束，做下一个之前先检查这一个，并安排交付的顺序，让这个序列本身向评审者证明自己。 |
| test-behavior-not-implementation | verification | 在你编写、修改或保留一个测试时使用。断言代码的使用者能观察到的东西，这样当该行为坏掉时测试会失败，而只有内部实现改变时测试继续通过。 |
| explain-the-number | verification | 在你相信、报告或依据一个自己测得的数字采取行动之前使用：提速、退化、吞吐、延迟，或 eval 的结果。找出是什么限制了它，并排除它测到的其实不是你以为的那项工作。 |
| guard-the-context-window | delegation（委派） | 把大块的内容交给子智能体；主线程里留摘要，不留原始内容。 |
| never-block-on-the-human | delegation | 继续做，呈现结果，让人在事后纠偏；只把确认留给不可逆的操作。 |
| encode-lessons-in-structure | meta（元） | 把规则编码成 lint、元数据标记、运行时检查或脚本，而不是更多的文字。 |

## 凭一句话就被加载的只有1个

数一数60个 SKILL.md 的设置栏，59个里有 `disable-model-invocation: true`（禁止 AI 自己启动这个技能的设定）。没有的只有 `setup-pstack`。`/poteto-help` 的 SKILL.md 也写了同样的事。

> Installing changes nothing until the user invokes a skill. Only `/setup-pstack` loads from the user's words.
>
> （安装之后，在用户调用某个技能之前，什么都不会变。只有 `/setup-pstack` 会根据用户说的话被加载。）

同一份文档的另一处还写着，其他技能是在用户输入它们的时候，或者 `/poteto-mode` 运行它们的时候被加载，而 `/poteto-mode` 也并不运行所有的技能。

这篇文章的草稿是让 Claude Code 帮忙写的。那个会话里交给 AI 的技能列表当中，属于 pstack 的只有 `pstack:setup-pstack` 这一行（这是 AI 自己的报告）。其余59个不在列表里。

有一件事我没能确认。`typescript-best-practices` 的设置栏里，除了 `disable-model-invocation: true`，还有 `paths`（指定对象文件：`.ts` 和 `.tsx`）。碰到 TypeScript 文件时它会怎么起作用，我不知道。

那么 `/poteto-mode` 是怎么调用那13个的呢。面向 Claude Code 的对应表把运行另一个 pstack 技能的步骤写成「Read 那个 SKILL.md 并照着做」，还附上了理由。

> The `Skill` tool refuses most pstack skills.
>
> （`Skill` 工具会拒绝 pstack 的大多数技能。）

顺序是这样的：人输入 `/pstack:poteto-mode`，入口的文档才被加载，然后按照那份文档的指示，其他技能的文件被一个个读进来。

装进 Claude Code 的，是仓库里 `harness/pstack/claude-code/` 下的生成物（marketplace 的定义指向那里）。把它和原来的 `pstack/skills/` 逐个文件比较，36个命令里有22个多了一行「先读对应表」，另外14个一个字符都没变。没变的14个是 `benchmark-checklist`、`blast-radius`、`bro`、`correct`、`in-your-own-words`、`ketchup`、`ketchup-video`、`reframe`、`sharpen`、`statechart`、`tdd`、`typescript-best-practices`、`unslop`、`why`。

生成脚本会给这样的技能加上这一行：包含 Cursor 的工具名、模型名、路径之类的词，或者点名了别的 pstack 技能。所以这14个，是不含脚本所追踪的任何 Cursor 专有词的技能。但不能因此就说它们在 Claude Code 里原样能用。比如 `/statechart` 是检查 TLA+ 模型或 Lean 4 证明的技能，那些工具应该要另外准备。

只有 Cursor 才有的功能怎么处理，对应表里也写了。用到 Cursor Automations 的步骤，在回复里留一行说明后跳过。Bugbot 的评论，当作普通的评审讨论来处理。启动子智能体时的 `environment: "cloud"` 这个指定，换成在 worktree（为这份工作另外切出来的工作目录）里隔离。需要云端智能体本身（它的管理页面上的状态，或它专用的机器）的步骤，则跳过。用和生成脚本相同的搜索词去查技能的目录，命中的是 `/make-bot-ui`（webhook 的目标是 Cursor Automations 的 URL）、3个 playbook（Babysit 里是 Bugbot，Shipping 和 Autopilot-full 里是 Cursor 的云端智能体）、`/poteto-mode` 里写 Bugbot 的发现该怎么处理的参考文档，以及作为说明提到它们的 `/poteto-help`。`/swarm` 的指示是用 `environment: "cloud"` 启动 worker，所以属于被换成 worktree 的那一类。

模型也会被替换。按 README 的说法，评审合议的默认配置是 Fable 5.2、Opus 5.5、Gemini 4 Neon 三个席位。对应表把 Gemini 的席位换成「不指定模型」，也就是用会话的模型来跑。我的 `~/.claude/rules/pstack-models.md` 里，`arena runners` 和 `interrogate reviewers` 的第3个席位也是 `inherit-parent`（沿用父级的模型）。README 把 `/interrogate` 说明为「让不同的模型来设法把它弄坏」，但只要会话的模型是 Anthropic 的，在 Claude Code 里3个席位就都是 Anthropic 的模型。

![一张排满按钮的台子上罩着透明的圆罩，上面用红字写着「59」。小黑把手臂从圆罩上的圆孔伸进去，按下里面的一个按钮。圆罩外面只有1个没有罩住的按钮，旁边有蓝字「1」。一个小机器人正指着那个按钮](/images/pstack-commands-in-japanese/zh/03-one-open-button.webp)

## 我的看法

README 的表不好查，我认为与其说是因为它是英文，不如说是因为少了一列。

表里36行的分量都一样。读了括号里的话，知道「大部分由 `/poteto-mode` 来运行」，但哪一行属于这一类，看行本身看不出来。括号里的9个也不是全部，读到 SKILL.md 是13个。括号也许只是举例。即便如此，只拿到这张表的译文的人，应该会把36个全都当成「自己来挑、自己来输入的东西」来读。这样一来，就有可能在 `/poteto-mode` 的提示词里罗列那13个的名字，掉进指南列在第一位的那个坑。

所以翻成日语的时候，我先加了「由谁来调用」这一列，再去翻译。那张13个的表，实际用起来就是「向 `/poteto-mode` 提要求时不用写的名字一览表」。

还有一点。读 pstack 说明文（description）的是人，不是 AI。

一般的技能，是 AI 读了说明文，自己决定用不用。pstack 在59个上把这一点关掉了。`architect` 的说明文里写着触发的说法和用处「Use for /architect, 'architect this', 'design this', or non-trivial work where jumping to code would lock in the wrong shape.」，但至少在我的 Claude Code 会话里，AI 并没有在列表里拿到这段说明文。只说一句「design this」，architect 应该不会因此被加载（在 `/poteto-mode` 里面，它会在跨函数边界的地方被调用）。读说明文的，是打开 `/` 菜单的人，和负责指路的 `/poteto-help`。

这对用日语的人有影响。如果是 AI 读说明文来替你挑的做法，那么用日语提要求，AI 也会拿它去和英文的说明文对照。在 pstack 里，不知道名字的命令很容易一直用不上。用日语去问 `/poteto-help`，它也许会把合适的名字告诉你。这一点我没有试过。即便如此，`/poteto-help` 这个名字本身，不知道就输入不了。我认为翻译好的一览表，比在一般的插件里更有价值。写这篇文章的理由就在这里。

我支持这种做法。「光是装上什么都不会变」，等于承诺36个技能不会自己插进来。相应地，地图要由用户自己拿着。

最后是上一篇文章的后续。唯一可能凭用户的话就被加载的命令 `/setup-pstack`，在 Claude Code 里会写 `~/.claude/rules/pstack-models.md`。按对应表的说法，Claude Code 会把这个目录里的 `.md` 加载到每一个新会话。我的环境里有这个文件，里面有 `feature, refactoring: opus xhigh` 这一行。而我自己的规则是「想把 Opus 调到 high 以上时，在用 xhigh 之前先试 Fable 5.2 的 high」。12月1日的文章里我写过，把 pstack 整个装进来，这两种方针就会并排出现在同一个环境里。现在正是这样，帮忙写这篇文章的那个会话里，两边都被加载了。我现在的规则里写明了「pstack 的角色是例外，按 `pstack-models.md` 的指定」，所以哪一个优先已经定下来了。

## 如果只带走一件事

向 `/poteto-mode` 提要求时，不罗列那13个的名字。只有想覆盖默认选择时才点名。那23个，从按场景排的表里查到名字，自己输入。想不起名字，就问 `/poteto-help`。

出处：poteto「[pstack](https://github.com/cursor/plugins/tree/main/pstack)」（cursor/plugins，v0.15.51，提交 dc596cc，MIT 许可）的 README、`skills/poteto-mode/SKILL.md`、`skills/poteto-help/SKILL.md`、`docs/guide/` 的02和10、`docs/harness/claude-code.md`，以及仓库根目录下的 `scripts/generate-pstack-harness-trees.mjs`。表里的翻译是我自己的。其他 SKILL.md 的正文和 playbook 没有通读。命令没有运行过。
