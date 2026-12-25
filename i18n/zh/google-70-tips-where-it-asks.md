---
title: "按是否先确认，整理 Google 的70条技巧"
emoji: "🚧"
topics: ["google", "gemini", "ai", "エージェント", "考察"]
published_at: "2026-12-25"
---

12月23日，Google 官方账号发了一篇 X 文章，汇总了2026年的70条使用技巧。从修改简历到识别诈骗广告都有，其中也混着一些由 AI 代替用户删除邮件、操作网站的条目。我把这些条目单独挑出来，连同链接里的说明页面一起打开，比较它们怎样描述人的确认。

> 按我的数法，70条里有7条是 AI 代替用户动手的。其中4条写到了由人确认或判断的环节。操作浏览器的那一条，技巧里写的是"会请求确认"，帮助页面的安全措施一节写的却是"力求请求确认"。**就每一步的确认而言，更详细的文档给出的承诺反而更弱。** 我认为，决定放手到什么程度，应该看帮助页面的清单，而不是看技巧。

---

## 用大白话说

Google 介绍了自家 AI 的70个方便用法。大多数是让它回答问题，或者写文章、画图。但按我的数法，有7个性质不同：AI 会替你做事，比如删邮件、修改网上的定期订单、锁住孩子的手机。有些功能只在部分国家提供，你所在的地方不一定能用。

打个比方，你请人帮忙看家，最想知道的是：遇到大事，对方会不会先打电话问你再决定。7个里有4个写到了由人确认或中途接手的环节。可是翻开其中一个的详细说明书，写的是"力求"先问你，还提醒说它有可能未经许可就买了东西。

所以，不要只看到介绍里写着"会请求确认"，就把付款或重要的联络全交出去。说明书里也举了 AI 可能会请人接手的事情，可以看着那份清单决定交什么。

## 关于这篇文章

我读了以下内容。

- [News from Google 的 X 文章](https://x.com/newsfromgoogle/status/2135763894199050439)"70 of our most helpful tips and prompts of 2026"，全部70条
- 挑出的7条所链接的13个页面（列在出处里），获取时间为2026年12月24日（UTC）。auto browse 的帮助页面读了相关章节，其他页面读了对应功能的说明，并检索了与确认、批准、删除、提供国家有关的词

这些功能我都没有实际运行。以下比较的是文档怎么写，不是验证确认画面是否真的会出现。

## 70条里，动手的是7条

挑选标准只有一个：**是否写明 AI 代替用户，对已有的数据或设置、外部网站、其他人采取行动**。只是新做出文档、图片、应用等成果的条目，以及只是盯着降价之类的变化并发通知的条目，都不算。

![排满抽屉的柜子，只有7个打开着，伸出机械手臂。小黑（sumi）的手搭在其中一个上](/images/google-70-tips-where-it-asks/zh/01-seven-of-seventy.webp)

| 编号 | 功能 | AI 做什么 | 技巧里写到的人的环节 |
| --- | --- | --- | --- |
| 13 | Gemini Live | 按语音指令归档、删除邮件 | 没有写 |
| 15 | Chrome 的 auto browse | 预订停车位、修改定期订单等 | 敏感步骤之前确认 |
| 16 | Gemini agent | 写入日历、起草回复 | 重要操作用语音或点一下批准 |
| 27 | Google Antigravity | 修改代码、创建拉取请求（请求合并改动） | 由人审查 |
| 53 | Google 地图里的 Gemini | 把预计到达时间分享给别人 | 没有写 |
| 62 | Ask Family Link | 锁定孩子的设备、修改使用时长 | 没有写 |
| 67 | Pixel 11 的来电应对 | 和陌生来电者通话 | 中途接听或挂断 |

有些条目处在边界上。第4条一次请求最多填写3,000个表格单元格，我把它看作制作内容。第12条在挂断之后还会继续工作，但做出来的是新的文档或清单。第8条把待办事项发送到 Google Tasks，但那是用户自己点击的。第58条的照片编辑，我看作制作照片。换一个标准，7这个数就会变。

没有写的3条是整理邮件、分享到达时间、锁定设备，都是用户当场一次要求一个操作的用法。第62条的例句是"Lock Alex's phone for dinner"（晚饭时把 Alex 的手机锁上）。写了的一侧，第15、16、27条是把整件事交出去，中间的操作由 AI 决定。只有第67条不太一样，是人在旁边看着通话。我不知道 Google 是不是有意这样划分，但看起来，由 AI 来选择操作的时候，才会提到确认。如果用户的话本身就指定了操作，不再追问也很自然。

![上面的路上，机器人小车停在栏杆前，小黑（sumi）握着拉杆。下面的路上，3辆小车在没有栏杆的路上前进](/images/google-70-tips-where-it-asks/zh/02-gate-or-no-gate.webp)

不过，"没有写"不等于"不确认"。第62条链接的页面说，提出要求后会"apply changes right away"（立即应用更改）。第13条链接的页面也提到删除邮件，但检索正文后，没有找到删除之前是否会再问一次的说明。

## 同样的确认，文档越详细写得越弱

第15条的 auto browse，可以把三份文档对同一功能的确认描述放在一起看。首先是这次的技巧。

> It asks for your confirmation before completing sensitive steps so you stay in control.
>
> 在完成敏感步骤之前，它会请求你的确认，主导权在你手里。

其次是技巧里链接的8月18日[公告](https://blog.google/products-and-platforms/products/chrome/gemini-in-chrome-android-auto-browse)，讲的是 Android 版。

> auto browse is designed to ask for confirmation before completing some sensitive tasks.
>
> auto browse 的设计是，在完成部分敏感任务之前请求确认。

最后是介绍电脑版用法的[帮助页面](https://support.google.com/chrome/answer/16821166)。

> Gemini in Chrome aims to ask for your review and confirmation before certain actions, like:
>
> Gemini in Chrome 力求在某些操作之前，请你检查并确认，例如：

"请求"变成"设计为请求"，再变成"力求请求"。范围也从"敏感步骤"缩小到"部分"和"某些操作"。公告讲的是 Android 版，帮助页面讲的是电脑版，所以其中可能混有设备不同带来的差别。

![三道栅栏并排：左边是厚木板，中间是细杆，右边是松垮的绳子，小黑（sumi）用一根手指把它压下去](/images/google-70-tips-where-it-asks/zh/03-softer-gate.webp)

帮助页面并不是处处都写得弱。对于需要浏览网页的任务，它明确说每次都"will ask"（会请求）先行确认。对于必须由本人完成的某些任务，也有一处写着"will ask"用户接手。变弱的，是任务开始之后中间操作的确认。

帮助页面也列出了可能出错的情况。在因误解而可能发生的意外操作里，有这样一个例子。

> Completing a purchase or ordering something without your permission
>
> 未经你的许可完成购买或下单

安全措施的说明附有"do not guarantee protection against all risks"（不保证能防范所有风险）这句声明，还写着监看任务是防范风险最重要的方法。

我不认为技巧在说谎。列70条的文章如果把限制条件全写进去就没法读了，而且也附了详细页面的链接。问题在于读法：不打开链接，只凭第一行就决定放手到什么程度。

## 能用的国家，也写在链接里

这篇汇总并没有省掉所有条件。第26条的发音练习写了"美国和印度"，第46条的健康教练写了付费方案的名称。但在动手的7条里，下面4条的技巧没有写国家条件，链接的页面里却有。

- **第15条**：电脑版需要年满18岁、在美国或印度、设备语言为英语，并有付费 AI 方案（帮助页面）。Android 版面向美国的 AI Pro 和 AI Ultra 订阅者（8月的公告）
- **第16条**：从美国、加拿大、澳大利亚、韩国开始，计划明年年初扩大到更多国家
- **第62条**：从美国的英语版开始，计划扩大到更多市场和语言
- **第67条**：美国的 Pixel 11 及更新机型（机型条件在技巧里也有）

在我读过的公告和帮助页面里，面向个人用户的说明中，这4条的提供地区都没有出现日本。第27条只有移动版注明不包括欧洲经济区、英国和瑞士。这些是页面撰写时的情况，现在能不能用，请以自己的画面为准。

## 我的看法

对于自己开发智能体（接到一件事后自己决定步骤的 AI）的人，我认为这70条背后最有用的，是第15条帮助页面里的安全措施清单，因为它把人的参与方式分成了三种。

| 人的参与方式 | 帮助页面里的例子 |
| --- | --- |
| 可能会请人接手 | 敲定金钱交易、接受服务条款、创建账号 |
| 力求先请人确认，再由 AI 执行 | 发送消息、修改数据、提交表单、安排日程 |
| 人事先授予权限 | 用保存的密码登录 |

如果只规定"危险操作之前要确认"，付款和写日历就会用同一个确认按钮。确认出现得多了，应该会有人不看就点。帮助页面把敲定付款和接受条款与确认清单分开，列为可能会请人接手的例子。如果由我来设计，我会先定下第一行。

不过，照抄这张表还不够。在安全措施一节里，接手的措辞是"may ask"（可能会请求），确认的措辞是"aims to ask"（力求请求）。另一节虽然有一处把接手写成"will ask"，但没有指明哪些任务一定会交给人。我不清楚 Google 内部怎么实现，但如果是否确认由 AI 判断，那么 AI 弄错操作的时候，确认也可能不会出现。自己开发时，应该在调用发送或付款 API 的代码里拦住，不管 AI 怎么判断，没有批准就过不去。把拦截点放在 AI 外面，就可以写"一定会停"，而不是"力求"。

作为使用者，如果只记住一件事，那就是在交出去之前，先到帮助页面里找属于第一行的事情。如果付款或接受条款在里面，就从一开始打算好最后一步自己来做。

## 没有确认的事

- 7条都没有实际运行，没有试过确认是否会出现
- 第13、53、62条，只是在链接的页面里没有找到关于确认的描述。其他帮助页面或实际画面里可能有
- auto browse 的帮助页面写着"目前只能在电脑上使用"，读起来和8月的 Android 版公告对不上。也许只是指从 Gemini 应用连接电脑上的 Chrome，但我没能确认
- 技巧和帮助页面的撰写时间、对应设备都不一致。我的意思不是承诺随着时间变弱了
- 7条以外的链接页面没有读

## 出处

- News from Google"[70 of our most helpful tips and prompts of 2026](https://x.com/newsfromgoogle/status/2135763894199050439)"（X，2026-12-23）
- 第13条：Google [Gemini Live 公告](https://blog.google/innovation-and-ai/products/gemini-app/productivity-features-gemini-live/)（2026-08-26）
- 第15条：Google [Android 版 auto browse 公告](https://blog.google/products-and-platforms/products/chrome/gemini-in-chrome-android-auto-browse)（2026-08-18）、[Chrome 帮助](https://support.google.com/chrome/answer/16821166)
- 第16条：[Gemini agent 产品页面](https://gemini.google/overview/agent/)、[公告](https://blog.google/innovation-and-ai/products/gemini-app/new-gemini-agent/)
- 第27条：[Google Antigravity](https://antigravity.google/)、[介绍文章](https://blog.google/innovation-and-ai/technology/developers-tools/google-antigravity-varun-mohan/)、[移动版文章](https://antigravity.google/blog/antigravity-mobile/)
- 第53条：Google 地图公告 [其一](https://blog.google/products-and-platforms/products/maps/gemini-navigation-features-landmark-lens/)、[其二](https://blog.google/products-and-platforms/products/maps/gemini-navigation-biking-walking/)
- 第62条：[Family Link](https://families.google/familylink/)、[Ask Family Link 公告](https://blog.google/innovation-and-ai/technology/families/ask-family-link-parental-controls/)（2026-12-01）
- 第67条：[Android 新安全功能](https://blog.google/security/new-android-security-features-dec-2026/)
