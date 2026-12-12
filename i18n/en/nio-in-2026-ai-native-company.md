---
title: "NIO's AI operations, seen through one battery"
description: "How did NIO retrieve one specific battery from a car that could still run? Battery 0036 and the Sayram Lake swap station reveal how AI decisions are carried through in the field."
emoji: "🏢"
topics: ["ai", "データ分析", "電気自動車", "経営"]
published_at: "2026-12-08"
---

The car could still be driven normally. Even so, at its next battery swap, NIO took the battery whose number ended in “0036” out of circulation. The reported anomaly was that a voltage reading had stopped arriving from one cell inside the battery. [Sina Auto’s report on the event](https://auto.sina.com.cn/news/2026-11-25/detail-inizykqc4146115.shtml)

> What I most want to know about NIO’s AI management is who can stop a battery after an alert appears. Following 0036 shows that NIO collects data at the same level of detail at which its people can act in the field.

---

## In plain words

At the swap stations run by Chinese electric vehicle maker NIO, a battery is removed from a car and replaced with a charged one. The same battery may later go into a different car, so remembering only the car’s number will not help you find today the battery that showed an anomaly yesterday.

NIO therefore assigns a number to each battery and records which car it was in and which swap station it returned to. After the anomaly in 0036 was noticed, its records were rechecked and the battery was set aside the next time it came back. The driver simply left with another battery.

## A battery keeps the same history after leaving a car

This article began with Wang Ziru’s commentary on the “NIO IN 2026” event. I checked the presentation against NIO’s official material from November 25, 2026 and reporting published that day. In the presentation, NIO calls an individually managed unit such as a battery a CBU (Cell Business Unit). [Wang Ziru’s commentary video](https://www.douyin.com/video/7715107800757619987) · [NIO’s official announcement](https://www.nio.com/news/20261125001)

The event report says this about the battery records:

> 每一块都有专属的电池ID
>
> “Every battery has its own dedicated battery ID.” (Author’s translation) [Sina Auto](https://auto.sina.com.cn/news/2026-11-25/detail-inizykqc4146115.shtml)

That number is linked not only to cell readings, but also to records of which cars the battery was installed in, along with its swap, maintenance, and repair history. What NIO knew about 0036 was that the voltage from one cell could no longer be read. That alone did not identify the fault itself. The records were rechecked, the issue was judged to be an early anomaly, and 0036 was taken out of service when the user arrived at a swap station. That is as far as the presentation lets us follow the incident. [Sina Auto’s account of the battery case](https://auto.sina.com.cn/news/2026-11-25/detail-inizykqc4146115.shtml)

![Sumi attaches a history notebook to each battery; the one in front carries a 0036 tag](/images/nio-in-2026-ai-native-company/en/10-one-battery-one-notebook.webp)

What matters here is that the swap station can read the battery’s number and choose which battery to put into the next car. A vendor could supply another company with a dashboard that monitors battery condition. But if that vendor cannot change the swap operation, the chain ends wherever the alert is sent.

Suppose a product planner at my workplace starts using artificial intelligence to finish specifications faster. If the next department continues reviewing them with the same number of people, work that disappeared from one desk may simply pile up on the desk next door. If I were measuring it, I would count not just completed first drafts, but also the specifications that passed review and were ready for implementation.

![Sumi speeds up the conveyor in front of him while boxes pile up at the handoff to the next belt](/images/nio-in-2026-ai-native-company/en/09-point-and-plane.webp)

## How NIO evaluated a swap station with only seven nearby users

Even within NIO Power, deciding where to build a swap station is different: the result takes time to appear. At Sayram Lake in Xinjiang, only seven users lived within three kilometers of the proposed site. The forecast was an average of 15 swaps a day, which fell short of NIO’s internal construction threshold on swap revenue alone. For long-distance drivers, however, one station there closes a gap in the route. The combined ROI—a measure of the return on an investment—presented by NIO’s Stanley Qu was 2.30 after including the station’s contribution to the brand. [Sina Finance’s report quoting Qu’s explanation](https://finance.sina.com.cn/roll/2026-11-26/doc-inkaapnv8854568.shtml)

The station is already open. That does not mean the estimated return of 2.30 has been realized. Opening the station is an event; 2.30 was an estimate made when the site was chosen. The presentation explains how NIO evaluated local swap demand and the station’s contribution to a long-distance route, but it does not show how much has been recouped since operations began. [Report on the station’s opening](https://news.sina.com.cn/o/2026-09-27/doc-inithkfx9421755.shtml) · [Report on the site evaluation](https://finance.sina.com.cn/roll/2026-11-26/doc-inkaapnv8854568.shtml)

![Sumi puts a decision note into the drawer for one swap station while a black cat brings back the result](/images/nio-in-2026-ai-native-company/en/11-write-it-back.webp)

## I would ask whether the next case can be followed through

NIO says it has deployed more than 7,500 AI agents in its internal operations. That figure shows the breadth of adoption. But if I were deciding where to introduce one in my own workplace next, I would choose the single case of 0036 as my guide. [NIO’s official announcement](https://www.nio.com/news/20261125001)

With 0036, we can follow the sequence: a reading stopped, the records were rechecked, and the swap station stopped that specific unit. At Sayram Lake, the first thing I would want to know after opening is how many swaps occurred against the forecast of 15 a day, and how many came from long-distance drivers. With that information, NIO could change how it estimates demand for the next candidate site.

There is one question I would take back to my own workplace: for the alert raised yesterday, can we say who did what today, and to which specific case? NIO had a system that could give one concrete answer: “We stopped 0036 at the swap station.”
