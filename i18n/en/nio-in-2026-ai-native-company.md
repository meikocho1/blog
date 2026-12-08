---
title: "Where does an AI-native company start? Reading NIO IN 2026 from a single battery"
description: "How did NIO rebuild its company around AI? Wang Ziru's breakdown of NIO IN 2026, organized around three points (the unit of management, reassigning responsibility, writing results back), with cases on batteries, stations and charging plans and a guide to the 50-minute video."
emoji: "🏢"
topics: ["ai", "データ分析", "電気自動車", "経営"]
published_at: "2026-12-08"
---

Does adding AI tools department by department make a company AI-native? NIO's answer is no. What was presented at NIO IN, the technology event held on November 25, 2026, was a change to how the company itself is put together, with AI as the premise. **Decide what to run the business by as a single unit, stack an organization on top that holds data, models, agents and accountability for each unit, and write decisions and results back to that same unit.** In this article, a company that has all three in place is what I call an AI-native company.

Abstract talk is hard to follow, so the video moves on to concrete cases. One is about pulling a single battery out of a car that still drives fine. Another asks whether it is worth building a swap station at Sayram Lake in Xinjiang, where only 7 users live within 3 km. Both treat one battery, or one point on a map, as a unit you can make a decision about and then track the outcome. That is the shortest route to understanding what NIO calls a CBU.

The video is a commentary on NIO IN, held in Guangzhou. Founder and CEO William Li explains the organizational design, and Stanley Qu, CFO and head of NIO Power, walks through real cases from the energy business. The commentator, Wang Ziru, pauses the footage and relates it to an air-conditioner sales business Wang once worked on, and to Wang's own experience with battery swaps. The questions below are edited so the three speakers are easier to follow. Timestamps are approximate playback positions taken from the Japanese translation. [Wang Ziru's original video (Douyin)](https://www.douyin.com/video/7715107800757619987) / [NIO's announcement](https://www.nio.com/news/20261125001)

## In plain words

A company that uses AI keeps its way of working and makes each person's tasks faster with AI. An AI-native company rebuilds how the work is divided in the first place. At NIO, that means collecting records for each small unit, such as one battery or one store, making clear who decides about that unit, and sending the result of each decision back to the same unit.

For example, when a single battery shows a small fault, NIO can pull just that battery at the next swap and send it for inspection. For where to build a swap station, NIO compares not only how many people live nearby but also whether more people will be able to take long trips, and turns that into numbers.

But as the commentator Wang Ziru points out, it counts for a great deal that NIO has its own stores and swap stations and can collect field records itself. Before copying it, check what your own company can record, and what it can actually move after a decision is made.

## What separates a company that uses AI from an AI-native company? (00:00–06:00)

A product planner uses AI to write a product requirements document. Getting the first draft out sooner really does cut the planner's own working time. But what if the documents waiting for review in the next team start piling up? The planner's metric improves and the reviewer's overtime grows. Which number will the manager look at when deciding who improved?

![A planner finishes specs faster but the review queue grows. Measure draft time and time-to-done separately](/images/nio-in-2026-ai-native-company/en/05-handoff.webp)

Wang calls individual work a "point," a chain of steps a "line," and the whole organization where many chains cross a "plane." A team of three or five can rearrange plans by talking across the desk; building a company-wide system may cost more than it saves. But in a carmaker that runs R&D, production, sales and energy, one department's speed can become another department's waiting time. **The bigger the organization, the more you have to look past task time to what happens after the hand-off.** If making an individual's "point" faster is what a company that uses AI does, then redesigning even the hand-off across the "plane" is what an AI-native company does. That is this article's reading.

Note that the "15%" and "over $1.2 trillion" William Li cites at the start are an estimate for the whole auto industry if AI adds value. NIO's own operating results only appear from around minute 17. [NIO's announcement](https://www.nio.com/news/20261125001)

![Sumi turns a hand crank so that only his own conveyor belt runs fast. The boxes pile up where the belts cross, with a black cat sitting on top. Beyond the pile, the worker on the next belt sits drinking tea and waits. "Faster" in blue, "Waiting" in red, and "Hand-off" on an orange arrow](/images/nio-in-2026-ai-native-company/en/09-point-and-plane.webp)

## The first decision: what to run the business by as a single unit (06:00–17:00)

Think of a single food delivery. If all you record is "delivery took 40 minutes," you cannot tell what to fix. Link the time the food was ready, the time the rider picked it up and the time it reached the customer to the same order, and you can separate waiting at the restaurant from time on the road. Representing real things and their relationships as data: that mapping is why Wang brings up the word "ontology."

NIO's **CBU (Cell Business Unit)** is something managed individually: one battery, one store, one R&D project. A **BU** is the organization responsible for how it is managed and what it should achieve. Say NIO Power decides a maintenance policy for one battery. What it needs is the battery's ID, its past swaps and repairs, its current condition, and who owns the decision.

![NIO's six layers: infrastructure, per-object data, large models, capability models for judgment, business agents, and the accountable BU](/images/nio-in-2026-ai-native-company/en/01-cbu.webp)

*Read from the bottom up to see where field records become decision inputs and who they reach. Diagram based on the presentation and commentary.*

The order has a reason. A general model can explain what "inventory turnover" means, but it does not know when NIO records raw material arrival and line input, or which waits incur cost. Write every circumstance into the prompt each time and the prompt bloats. Fix everything as procedures and you rewrite them for every exception. So, in Wang's reading, NIO teaches models the meaning of its own data and makes individual decision criteria reusable.

According to the announcement, NIO has been reorganizing since 2023 around 12 types of CBU, including users, vehicles and batteries. **Because it had already decided "what to manage as one unit,"** it could later define concretely what work to hand to agents. [NIO's announcement](https://www.nio.com/news/20261125001)

![A long row of identical batteries. Sumi walks along it with a huge label gun, fixing a small notebook to each battery one at a time. The battery in front of him has a red tag "0036". At the end of the row are an empty chair and desk, with "Who decides" in red. "One by one" in orange and "History" in blue next to a notebook](/images/nio-in-2026-ai-native-company/en/10-one-battery-one-notebook.webp)

## Harder than 7,500 agents: rearranging responsibility and budget (17:00–25:00)

What Wang sees as hardest is the second layer from the bottom of the diagram: dividing work into CBUs. The example is air conditioners. Orders flood in on a heatwave day, but if nobody can install the units, customers are still hot the next day. If another region heats up tomorrow, you could move installers there. But as long as the sending region pays the labor cost and only the receiving region books the revenue, even a great demand forecast will not get people to move.

![Moving installers to where a heatwave concentrates AC installs: regional demand forecasts, authority to move people, and who books cost and revenue](/images/nio-in-2026-ai-native-company/en/06-installation.webp)

NIO's headline numbers read differently once you note what each one counts.

| Area | Reported figure | What it tells you |
| --- | --- | --- |
| Company-wide usage | 7,500+ agents, 2.9M+ cumulative runs | How far adoption spread. Savings per run need other data |
| R&D | Per-person efficiency +13%, overall efficiency +35% | Separate metrics for the same R&D work. They do not add up |
| Production and supply | On-time delivery 99%, inventory turnover +23% | 99% is a level; 23% is a change |
| User service | Efficiency per service staff +44.5% YoY, value created +8.1% | How much faster work got differs from how much the outcome the company values grew |

Sources: NIO's announcement and its transcripts. William Li also credits customer acceptance of products and services for the change in results. How much is AI's contribution alone cannot be isolated from this comparison. [NIO's announcement](https://www.nio.com/news/20261125001) / [Sina Auto's event report](https://auto.sina.com.cn/news/2026-11-25/detail-inizykqc4146115.shtml)

How did it spread to so many departments so quickly? Wang points to NIO's own stores. From a visitor walking in to a purchase, NIO sees the process at its own point of sale. A maker whose order data sits on a third-party e-commerce site can build the same dashboard and still be missing the steps in between. Wang's own approach was to test in one region and one business before expanding. Following the video, it turns out NIO's energy division was an early adopter too. Looking only at the result, "it spread company-wide," you miss that order.

That covers the organizational side. Next, in the energy business, which was one of the early adopters, three cases show how decisions built on the CBU actually run.

## Case 1: Pulling just one battery from a car that drives fine (25:00–35:00)

In a swappable car, the pairing of body and battery changes. Track only the car and the history of a removed battery ends there. In Stanley Qu's account, NIO Power tracks the roughly 1.45 million batteries it manages by unique ID, linking cell and battery-management-system records to installation, swap, maintenance and repair history. Two examples show the difference in decisions best: the batteries ending in **0036** and **0108**.

![Battery 0036: a staff member confirmed a lost cell reading and it was pulled at the next swap. Battery 0108: a tailored maintenance plan and an estimated lifespan](/images/nio-in-2026-ai-native-company/en/02-battery.webp)

*Two batteries from around minutes 32–35. One is a response to a fault that already happened; the other is an estimate of future lifespan.*

**What dropped out on 0036 was the voltage reading of one cell.** The car still drove. A staff member checked the records and judged it an early sign of a defect. At the next station the user received a healthy battery as usual, and only 0036 left circulation for inspection. Being able to reliably retrieve that exact unit after detection is what the swap network adds to AI.

**0108 had already been in use for 6 years and 4 months.** Here NIO switched between resting, slow charging and liquid cooling according to its condition and swap demand. The estimated lifespan Stanley Qu showed went from 12.5 to 14.2 years, a 1.7-year difference. That is a model's estimate for a single unit, not a record that all 1.45 million batteries actually lasted 1.7 years longer. [Sina Auto's case report](https://auto.sina.com.cn/news/2026-11-25/detail-inizykqc4146115.shtml)

Here Wang turns to the packaged chicken feet and duck necks sold as snacks in food aisles. Not every bag has a sensor, and not every sale in a small shop reports its time back to the maker. Before building a per-unit model, check two things together: what you can observe in-house, and what you can actually move once you decide.

## Case 2: Evaluating a station with 7 people within 3 km using a decision model (35:00–39:00)

Sayram Lake, in the Xinjiang Uyghur Autonomous Region. When NIO evaluated a site here, only 7 users lived within a 3 km radius. The forecast was 15 swaps a day, and on swap revenue alone the site falls short of the company's internal threshold for building. Still, a top-up point here extends how far an electric car can travel along the Silk Road. Once the long-distance route is linked, distant users can choose that road too. According to Stanley Qu, NIO evaluated contributions to vehicle sales and the brand on top of usage demand, and estimated a combined ROI of **2.30**.

The other candidate site, Qimen in Huangshan, Anhui, is a different case. The forecast is 11 swaps a day, but about 90% of nearby users have no home charger. What matters here is less extending a tourist route than making the car usable day to day for locals. Its combined ROI was put at **1.96**.

![Evaluating the Sayram Lake station on both nearby demand and the value of linking a long-distance route](/images/nio-in-2026-ai-native-company/en/03-station.webp)

*The site case at minute 36. The number of people living nearby differs from the number who benefit from one more top-up point.*

Both ROIs are model outputs shown by the speaker. Which period of benefits was counted, and how brand contribution was converted into money, cannot be recomputed from the Japanese translation. Still, it is progress over ending a meeting with "it's good for the brand." **If usage after opening falls short of the forecast, you can ask separately whether local demand was misjudged or long-distance use was overvalued.** That is the practical gain of turning a decision into a model.

## Case 3: Looking at waiting time and electricity cost as separate metrics (39:00–44:00)

You may lease a 100 kWh battery, but if the station you reach has no fully charged pack of that size, you either wait or take a partly charged one. Wang has also been handed a battery that was not full. The hours when power is cheap and the hours when the right pack must be ready do not always line up.

So NIO combines arrival forecasts, orders, battery condition and hourly power prices to schedule when and where to charge. According to Stanley Qu, the share of swaps that did not have to wait for a charge to finish rose from 94.3% to 95.1%. The share of off-peak power rose from 30% to nearly 50% over two years. The first measures user waiting, the second power procurement. **Only side by side can you ask whether customers are made to wait so cheap power can be used.**

![Having the needed pack ready before arrival while charging in cheap hours. User waiting and power procurement are checked with different metrics](/images/nio-in-2026-ai-native-company/en/07-charging.webp)

The fifth-generation swap station widens the range of supported cars and batteries through the swap robot's arm, automatic tool changes and a reconfigured battery rack. What Wang focuses on is the inventory behind the equipment. A battery stores power at the station, travels in a car and returns to a different site. Where which batteries come back, and how many, shapes the next day's service. More cars and stations sharing a standard widen the operating options, but the network's construction cost has to be paid first.

## At scale, 0.1 yuan per kWh becomes 1 billion yuan a year (44:00–46:00)

After laying out the business scale for 2030, Stanley Qu comes back to the unit price of power. NIO's official outlook is battery assets under management of over 350 billion yuan, over 10,000 swap stations, and over 10 billion kWh a year supplied through charging and swapping. The 9,896 sites mentioned around minute 25 are **charging and swap sites combined**, so they cannot be compared directly with a swap-only target. For the calculation here, annual supply is set at exactly 10 billion kWh. [NIO's 2030 outlook](https://www.nio.com/news/20261125001)

![If all 10 billion kWh a year saved 0.1 yuan per kWh, annual savings would be 1 billion yuan: a conditional calculation](/images/nio-in-2026-ai-native-company/en/04-economics.webp)

*The estimate at minute 45. Both volume and per-unit improvement drive the result.*

The formula is **10 billion kWh/year × 0.1 yuan/kWh = 1 billion yuan/year**. If the same unit improvement applied to only half the volume, the effect would be 500 million yuan. And this is a savings figure; profit after station construction and maintenance and battery investment has to be worked out separately. What Stanley Qu showed here is that the larger the business, the more even a tiny difference per charge matters to the business.

## Three questions to check before going AI-native (46:00–50:14)

Wang ends with three questions. Does the person at the top understand what is changing and how? Is there someone who can solve the problem, and if not, can you hire and point them at the same job? And have you built a data foundation that the field's results flow back into? There is also talk that NIO might one day offer this management method to other companies, but that is Wang's outlook.

![Wang Ziru's three questions for executives: does the top understand the change, is there talent to carry it, is there a data foundation that tracks results](/images/nio-in-2026-ai-native-company/en/08-questions.webp)

The third question gets concrete if you go back to battery 0036. Say your team finds one anomaly. **Who checks the physical item, how does the next step handle it, and where is the result written back?** If you can follow one case that far, the work you want to give agents, and how to measure whether it worked, come into view. The same logic holds at Sayram Lake. Whether the model's "2.30" is worth anything can only be confirmed once the station opens and people actually drive that road. An AI-native company is less one where AI produces the decisions than one that can check the results of each decision, unit by unit, and feed them back into the next decision.

![Sumi stands on a stepladder and slips a note into one of many small drawers. An orange dotted line runs from the drawer to a swap station on a distant hill (a flag reading "2.30", with "Decision" in blue) and back to the drawer. On the way back, a black cat carries an envelope marked "Result". "Write it back" in orange along the dotted line](/images/nio-in-2026-ai-native-company/en/11-write-it-back.webp)

## My view

Watching this video, I came away feeling that what "AI-native" means leans more toward organizational design than model performance. In the six-layer diagram, the general-purpose large model is only one layer. The rest is about what to use as the unit, how to collect records for that unit, and who takes on the judgment and holds the costs and revenue. As the air-conditioner installation example shows, even good demand forecasts won't move people if the way budgets are held doesn't change.

On the other hand, most of the numbers NIO shows as results are counts of agents and executions, or efficiency gains by department, and AI's contribution alone cannot be isolated. What I found more convincing was that battery 0036 was actually pulled, and that the station's "2.30" is set up so it can be checked against reality after opening. I think whether a company is AI-native is better judged not by company-wide deployment counts but by whether it can follow a single decision unit by unit and say where it went wrong when it missed.

There is also a precondition behind NIO. Its own stores let it see sales progress midway, and its swap network lets it reliably pull a specific battery. It owns both observation and execution. As in the chicken feet and duck neck snack example, many companies lack one or both. So if you take this home, rather than copying NIO's six layers as they are, I think it is more realistic to pick one unit where you can record data and act after a decision, run it in a single business the way NIO's energy division did, and only then expand. Also, the lifespan extension and ROI figures are all model estimates the speakers presented, not results confirmed in practice, so read them with that discounted.

## Walking the original video minute by minute

An index for finding scenes to rewatch: one line per minute with the main question and what to listen for. [Open the original video](https://www.douyin.com/video/7715107800757619987)

| Time | Question or focus for that minute |
| --- | --- |
| 00:00 | Why rewatch it? Wang's interest is the management design behind the product. |
| 01:00 | Why is the auto industry an AI application area? William Li's scope runs from vehicles to finance. |
| 02:00 | Beyond one person using AI, how far does the organization change? The entry to "point, line, plane." |
| 03:00 | What happens if specs get written faster but the next step can't absorb them? |
| 04:00 | How does a manager rate the team that improved and the team that got more work? |
| 05:00 | Does a three-person team need company-wide reform? Coordination changes with scale. |
| 06:00 | What do executives miss in the field? The gap between keeping records and knowing results. |
| 07:00 | How do you translate real work into data? Linking CBU and ontology. |
| 08:00 | What records make up "the food was delivered"? Tying order and hand-off times together. |
| 09:00 | Can you work back from the ROI executives want to the data you need? |
| 10:00 | What is the base of the six layers? Connecting cars, people, stores and equipment, and collecting records per object. |
| 11:00 | Can the models above work while data stays split across business systems? |
| 12:00 | Does a chatbot know your company's decision criteria? Inventory and siting are different questions. |
| 13:00 | What bloats if you write all business knowledge into prompts and skills? |
| 14:00 | How do you decide what to fix as procedure and what to leave to reasoning for exceptions? |
| 15:00 | At what scale is fine-tuning your own model worth considering? |
| 16:00 | What came first at NIO? The idea of managing units individually supported later AI adoption. |
| 17:00 | 7,500+ is the number of agents, 2.9M+ the cumulative runs. R&D results are shown too. |
| 18:00 | What happened to delivery and inventory? Wang sees the hard part of the six layers in how work is divided. |
| 19:00 | Is summer AC sales limited by manufacturing, or by installers available the next day? |
| 20:00 | When installers chase the heatwave, which region books the cost and the revenue? |
| 21:00 | How differently did service staff efficiency and value created move? |
| 22:00 | Compared with testing in one region first, why could NIO roll out across all processes so quickly? |
| 23:00 | With its own stores, which numbers from visit to sale stay with the company? |
| 24:00 | For companies that outsource sales, which data disappear along the way? |
| 25:00 | What two assets does NIO Power manage individually? Counting batteries and stations separately. |
| 26:00 | How does convenience for the person ordering food differ from efficiency across the food delivery industry? |
| 27:00 | How do small improvements in farming, logistics, cooking and delivery add up? |
| 28:00 | What does it take to follow the same battery across cars? Linking unit ID and internal data. |
| 29:00 | How are safety and lifespan assessed? Results of maintenance flow back into the history. |
| 30:00 | Once data is in place, how do you confirm the decision criteria actually help? |
| 31:00 | How do you keep veterans' intuition? Testing evaluation-model hypotheses in simulation. |
| 32:00 | After 0036's cell readings dropped out, who checked it and when was it pulled? |
| 33:00 | When choosing rest or slow charging for 0108, how are unit condition and swap demand balanced? |
| 34:00 | What changes for food without sensors, or goods whose shops don't report sales back? |
| 35:00 | Which battery is the 1.7-year lifespan gap about? The second half moves to stations. |
| 36:00 | Sayram Lake and Qimen both have few users. How do the reasons for building differ? |
| 37:00 | When opinions on brand value split, how do you turn them into comparable evidence? |
| 38:00 | What does building "extra" in Shenzhen mean? Choosing between 50 and 200 sites. |
| 39:00 | Before a car arrives, in which hours do you charge the pack size it needs? |
| 40:00 | How does the fifth-generation station handle cars with different sizes and mounting? |
| 41:00 | When batteries move between sites, how does the view of each site's power inventory change? |
| 42:00 | How do you cut waiting for a full charge? The limit is that destinations can't be fully predicted. |
| 43:00 | Can the upfront investment in sites hold out until enough cars use them? |
| 44:00 | More supported brands, and the 2030 outlook for battery assets, swap stations and annual supply. |
| 45:00 | Under what conditions does saving 0.1 yuan per kWh equal 1 billion yuan a year? |
| 46:00 | The decade-plus of digital investment that made the recent transformation possible. |
| 47:00 | An organization that accepts new methods, and the role of a leader who can decide across departments. |
| 48:00 | Wang's three questions for executives: the top's understanding, securing talent, the data foundation. |
| 49:00 | Could the management method itself be offered outside? Wang's outlook, citing IBM. |
| 50:00 | This commentary stops at management. The video closes with a mention of the smart cockpit. |

Note: the number of managed batteries is given as about 1.45 million, following the explanations around minutes 25 and 28 and event reports. The Japanese translation notes that only around 32:55 it can be heard as "a little over 450,000." The difference in scope could not be identified, so this figure is not used as the number of units under fault detection. [36Kr's event report](https://www.36kr.com/newsflashes/4085014474336641)
