---
title: "The 20-ad odds in Isenberg's marketing textbook"
emoji: "🎯"
topics: ["ai", "エージェント", "自動化", "データ分析", "考察"]
published_at: "2026-12-25"
---

On December 23, Greg Isenberg posted "how to become a marketing engineer in 2027" with 12 page images from a textbook attached. It is a free textbook for people who want to build customer acquisition systems with AI agents. Chapter 9 has a chart saying that five ad ideas will probably find nothing, while twenty give you a good chance. I read the original study behind that math to see what "find" refers to.

> The textbook's "64% with 20 ideas" is calculated correctly. But what you find is **an ad that had far more money spent on it than others in the account**. The underlying study does not set out to evaluate whether ads made a profit. If you test 20 ideas, you need to check profitability separately, with the payback table in chapter 3 of the same textbook.

---

## In plain words

People who run ads try many versions with different pictures and wording. Most go nowhere, and now and then one grows large. Isenberg's textbook calculates that if you try about 20 ideas, there is a 64% chance that at least one is a "winner."

The math comes from a study by Motion, an ad analytics company, that counted about 580,000 ads. A "winner" there is an ad that had at least 10 times as much money spent on it as a typical ad in the same account, and at least $500. The money went there because Meta's ad delivery system kept choosing that ad, which does not necessarily mean the business made money.

So finding a winner among 20 ideas is not the end of the job. You still have to check in your own books whether the customers from that ad left you more profit than the ad cost. The textbook includes a table for exactly that. My advice on the order is to build that table before you make 20 ads.

## About this article

This is what I read, all retrieved on December 25, 2026.

- Isenberg's X post and its 12 attached images. The table of contents lists 13 chapters over 14 pages, but the images stop at page 12 (chapter 11). Chapter 12, "Measure it, then let it run," and chapter 13, "Your first 90 days," are not in the post
- Motion's benchmark report (PDF), the source of the chapter 9 numbers
- The sources for numbers in other chapters. A table near the end shows how far I could verify them

The textbook follows a made-up company that answers the phone for plumbers. The dollar amounts and counts in that example are not real results, so I do not use them as evidence. I have not run ads the way this textbook describes. What follows comes from reading the documents and redoing the math.

## The backbone is "read from the same place"

First, a short overview. The textbook describes the marketing engineer's job this way.

> They build the system that finds customers and keeps them, and then they run it.

The system has five layers: data, brain (what the company knows), agents, channels (where customers meet you, such as ads and email), and measurement. The knowledge given to agents lives in six text files. Agents may suggest changes to them, but only a person can save.

The part engineers will find easiest to agree with is probably this note in chapter 2.

> Telling an agent "always ask me first" is a request. A key that can't spend money is a limit.

In other words, stop things with permissions, not with instructions. The way chapter 9 runs ads looks like the same idea to me: agents upload ads switched off, and a person turns them on and sets the budget.

## The "64% with 20 ideas" math checks out

Chapter 9 deals with how many ad ideas to test.

> Motion studied 578,750 Meta ads, and about 5% became winners. If you test five ideas, you will probably find nothing. If you test twenty, you have a good chance.

![sumi cranks a machine that shoots 20 sheets of paper into a field. One has grown huge, with 64% written beside it](/images/isenberg-marketing-engineer-ad-odds/en/01-twenty-tries.webp)

The odds on the chart are 23% for 5 ideas, 40% for 10, 64% for 20 and 87% for 40. The method takes a 5% chance per idea and subtracts the chance that none of them win. I redid the calculation and got the same values.

The textbook does not hide its assumptions either. A side note says this.

> The math assumes each idea has a separate 5% chance. Motion's "winner" spent 10 times the account's median, and at least $500.

Motion's report has the same 578,750 ads, the same roughly 5%, and the same definition of at least 10 times the median and at least $500. Nothing was copied incorrectly.

## "Winner" does not mean "made money"

The word that is easy to skip in that note is "spent." An ad is called a winner because a lot of money was spent on it. Motion's report is explicit about what it does not measure.

> The objective is not to evaluate outcomes like ROAS or revenue

ROAS is the revenue earned per dollar of ad spend. The report goes on to say that spend does not perfectly capture business value. It is a stand-in, chosen so that many different accounts can be compared with one yardstick.

![sumi measures the height of a giant signboard with a tape measure. Coins pour into it, but the bucket below holds only one](/images/isenberg-marketing-engineer-ad-odds/en/02-spend-is-not-payback.webp)

So "64% with 20 ideas" really means "if every idea has a 5% chance and none affects another, then with 20 ideas there is a 64% chance that at least one ad gets delivered far more than the rest of the account." The study does not tell you the chance that this ad leaves a profit.

The textbook knows this. Chapter 9 says "A cheap signup that never pays isn't a win." and sends readers to chapter 12 to check. But chapter 12 is not among the images in the post. Anyone who saved only the images has the 64% chart and is missing chapter 12, on how to check it (the payback table is in chapter 3).

![sumi holds a lantern past the cut end of a long folded paper strip. The strip says 1-11, and a dashed outline says 12](/images/isenberg-marketing-engineer-ad-odds/en/03-missing-page.webp)

## For small accounts, assume less than 5%

There is one more thing: 5% is an average of each account's own rate. The report also gives hit rates by monthly ad spend. I ran the textbook's calculation on the smallest and largest tiers.

| Monthly ad spend | Hit rate (Motion) | 5 ideas | 10 ideas | 20 ideas | 40 ideas |
| --- | --- | --- | --- | --- | --- |
| Textbook's assumption | 5% | 23% | 40% | 64% | 87% |
| Under $10,000 | 4.0% | 18% | 34% | 56% | 80% |
| $1 million and up | 8.8% | 37% | 60% | 84% | 97% |

The four right-hand columns are my calculation. They keep the textbook's assumption that every idea has the same chance and that ideas do not affect each other. For an account under $10,000 to reach 64%, it takes about 26 ideas, not 20.

The report does not let me say for certain why small accounts have a lower rate. But the $500 minimum should be harder to clear in a smaller account, so it is too early to read this as "small companies make worse ads."

The median account in this tier launches 2.8 ads a week. At that pace, 20 ads take about seven weeks.

## My view: build one payback table before the 20 ideas

From here on, this is my own reading.

**The 64% figure works as a guide for how many ideas to make. It does not work as a forecast of results.** If you tell a boss or client "test 20 ideas and we have about a 60% chance of a winner," they will hear "a 60% chance of making money." The most you can say is "there is about a 60% chance that one ad takes off in delivery. Whether it makes money is measured separately."

There is also a mismatch in what gets counted. The same chapter explains that Meta groups similar ads, so 50 versions of one headline give you about one real chance. It defines a new idea as a new person, a new reason to buy, or a new format; a new button color doesn't count. Motion's 5%, however, is a rate per individual ad, and its count presumably includes similar ads separately. Neither document says whether that rate can be used per idea. If your ideas are truly different, the rate may be higher than 5%. If they are alike, 20 ideas will not give you 20 chances.

You should also work out the budget first. Under the textbook's stopping rule, a script pauses an ad once it has spent three times the target cost per signup with no signups. Taking all 20 ideas to that line costs 60 times the target. If the target is $50, that is $3,000. For a company that cannot spend that much in a month, "20 ideas" is a plan lasting several months.

That line also drops some good ads. Even an ad that truly gets signups at the target cost will show zero signups after three times the spend about 5% of the time, assuming signups arrive independently. The textbook's table also has a row that pauses any ad whose cost is above twice the target. Apply that at the same point and an ad with one signup, at three times the target cost, is paused too, which raises the chance of pausing an on-target ad to about 20%. It is a simple line for preventing overspending, but it does not follow that every paused ad was a bad idea.

So what comes first? I would go back to chapter 3. The textbook asks you to give each idea one ID and carry it through the ad name, the link and the customer record. Then it names payback as the first table to build.

> Payback. Profit from new customers in their first 60 days, divided by what you spent to get them. Above 1.0, you have your money back.

With this table, you can line up winners in Motion's sense and ads that made money under the same IDs. Without it, after 20 ideas you know what you spent, how many signups you got and what each one cost. You do not know whether those signups left a profit.

Right below the table, the textbook itself says "If you only finish one thing this month, finish this." I agree with that order. The 64% chart can wait until afterward.

## How the other numbers checked out

| Number in the textbook | What I found |
| --- | --- |
| Of 709 job ads, 85% ask for AI agents and workflows. Median pay is $160K across the 177 US ads that listed a salary | Matches [CXL's page](https://cxl.com/blog/what-is-a-marketing-engineer/). The count includes related roles such as GTM engineers, and CXL sells courses for this role |
| 173 people started the job in a year, up 77% | The WSJ article is paywalled and I could read only the opening. I confirmed the numbers in secondary coverage |
| Among the 50 sites Google's AI Overviews cite most, YouTube gets 22.9% of citations and Reddit 18.5% | [Ahrefs' page](https://ahrefs.com/blog/most-cited-domains-ai-overviews/) is updated monthly and now shows November (24.5% and 18.1%). I could confirm the textbook's September values only in a third-party copy |
| 75% of the pages AI tools cited had been updated in the past year | It is in [Seer's study](https://www.seerinteractive.com/insights/study-content-recencys-impact-on-ai-visibility-in-2026), as a share of pages cited three or more times, counting only the roughly two-thirds where a date could be found |
| Trial to paid went from 6% to about 22% | The textbook credits a Customer.io case study, "reported by the vendor." I could not find that page |

## What I did not verify

- That Meta groups similar ads is the textbook's statement. I did not check it against Meta's own documentation
- I have not read chapters 12 and 13. They may explain in detail how to check profitability
- I did not look for research that measures the hit rate per idea directly

## Sources

- [Greg Isenberg's X post](https://x.com/gregisenberg/status/2135741839420596348) (December 23, 2026)
- [Motion's benchmark report (PDF)](https://content.motionapp.com/hubfs/Benchmarks-Report-2026.pdf) (covers ads launched between September 1, 2025 and January 1, 2026)
- [CXL: What is a marketing engineer?](https://cxl.com/blog/what-is-a-marketing-engineer/)
- [WSJ: Marketers are rebranding as engineers](https://www.wsj.com/cmo-today/marketers-are-rebranding-as-engineers-to-survive-the-ai-era-2938574b) (opening only)
