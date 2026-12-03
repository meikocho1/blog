---
title: "Measuring Addy Osmani's ambition essay on my own blog"
emoji: "🪜"
topics: ["ai", "claudecode", "エージェント", "考察"]
published_at: "2026-12-04"
---

On December 2, 2026 (UTC), Addy Osmani published an article on X called "Your Ambition is your Agent's Bottleneck." Its message is that the work we hand to agents is too small, and that we should ask for more ambitious things. Osmani says at the very start, though, that most of the piece is about what stops you once you raise your ambition: checking, deciding and stopping.

> 10x production is easy these days, but I'd say 10x validated production is the goal now.

That "validation comes first" line is the same as in Felix Rieseberg's "How to be more ambitious," which I read in October, and Osmani cites that piece too. This time I skip that part and take the instrument that appears near the end of the article and hold it up against this blog's git history.

Here is the conclusion up front.

> Osmani says to look at the share of changes that were reverted (the revert rate) first, as a "slop meter." When I counted in this blog's git history, the number of articles I can confirm were pulled after publication was 0. But the biggest correction I made to a factual error was a rewrite triggered by figures a reader sent me, and a rewrite does not count as a revert. The revert rate only measures what "someone noticed and decided to roll back." At my scale, I think putting two things side by side comes closer to the amount of slop: how many things the checks before publication stopped, and what led to finding each error after publication.

---

## In plain words

People who ask AI to do work tend to ask for small jobs only, and then come to believe that "AI is only good for small things." Addy Osmani writes that you should ask for bigger jobs, but that the bigger the job, the more you need a mechanism to check whether the result is any good. As one gauge of whether things are going well, Osmani recommends looking first at "the share of things we released and then took back."

I counted this gauge in my own blog's records. There is no article that I can confirm I took down after publishing. But my biggest mistake was fixed by rewriting the article, not by taking it down (what prompted the fix was material a reader sent me). A rewrite does not count as "taking back," so looking only at the share taken back would make me underestimate how many mistakes there were.

So for a small blog like mine, my view is that it is better to look at two things together: how many items the checks before publication stopped, and what led to each mistake being found after publication.

## About this article

What I read is the body text of the X article. It has 18 images of tables and figures embedded in it, and because they are images, I could not read them. The table of "bottlenecks" for each of the 2x, 5x, 10x and 100x rungs is also written here only as far as the running text lets me tell. I have not read the papers and books it cites.

I will also state where I stand. This blog is a personal repository. I have Claude Code write the article drafts, and before publication another agent reviews them. Osmani's material on the backlog and A/B tests is aimed at product teams, so I do not cover it in this article.

## You can skip rungs, but you cannot skip the checks

The article opens with electric motors. Around 1900, American factories replaced steam engines with electric motors but left the building layouts as they were, so productivity barely changed. One-story factories with a motor at each machine spread in the 1920s. Teams bringing in agents today are the same, the article says: they just make the same plan faster, "90 days of work in 30 days."

On asking for small things, it says this.

> Your agent is only 'good for small stuff' because that's all you've asked it to do.

Both people's estimates and the model's own estimates come from memories of an era when people typed everything by hand, so you should go beyond both. As tools for that, the article offers a "ladder" for thinking about goals as multiples of 2x, 5x, 10x and 100x, and an exercise of dividing an estimate by 30 and writing down "what would it take to do this by tomorrow." In the example of an SSO rollout estimated at one quarter, dividing by 30 shows that the development itself is one day, and that the real constraints are the security review and coordination with the customer's IT administrators. It might still be two weeks rather than three days, but it is not a quarter.

Its caution about the ladder is this.

> You can skip rungs, but you can't skip the checks.

The second half has four product topics in a row: clearing 50 backlog items in a month, narrowing from 10 prototypes step by step instead of picking one idea in a meeting, attaching an exit date to what you build in advance, and building for yourself a startup that would put your own company out of business. All of them share one shape: because building has become cheap, the three things that get stuck are checking, deciding and stopping. Osmani puts it briefly.

> Code is cheap. Promises aren't.

![Sumi looks up at a ladder with four rungs. The rungs are labelled "2x", "5x", "10x" and "100x", and a small checkpoint sits beside each rung. In Sumi's hand is a sign reading "checks". On a signboard beside the ladder, in red: "You can skip rungs / not the checks"](/images/addy-ambition-revert-rate/en/01-ladder-checks.webp)

## The revert rate as the first instrument

Near the end of the article, Osmani assigns one instrument to each of the three jams.

> Track one signal for each constraint: revert rate for verification, time from evidence to decision for deciding, and the share of missed-threshold experiments you actually kill on time for killing.

Then Osmani says the revert rate is the one to look at first. The running text does not define revert rate, so here I read it as "the share of changes that were reverted after release."

> Revert rate is your slop meter, so watch it first.

> If you're adding a zero and the revert rate is climbing, go back a level and build the checks you skipped.

## My take

I applied this instrument to this blog. It is not product code, but it is the same in that I publish things an AI wrote. I treated returning a published article to unpublished as a "revert" and counted over the git history (July 17 to December 1, 2026).

There was exactly one commit that returned an article to unpublished. On September 11, 2026, five minutes after I added an article on running agents with `published: true`, I set it back to unpublished. Its publication date was the next day's date, and I have not confirmed whether any reader saw it. The number of articles I can confirm were pulled after publication is 0, and I currently have 63 published articles. By the revert rate, no slop has come out.

But when I look at the commits that fixed content after publication, the biggest was the correction on September 9. For an article about Claude's official cost-reduction material, a reader gave me four figures from the original article, and based on them I retracted two claims and added a passage about confidence intervals. I fixed this by rewriting, not by reverting. The revert rate does not count it even once. There were others too: swapping an analogy, a wrong character in the illustrations of the Chinese version, and fixing four titles that repeated a pattern. All of those were also rewrites. I counted only commit messages, so anything I fixed inside the publishing commit itself is not picked up.

What this makes me think is that the revert rate does not measure the amount of slop but the amount of "what someone noticed and also decided to roll back." Errors nobody noticed, and errors that were cheaper to fix than to revert, do not show up on the instrument. I have not measured how many people read my articles after publication and tell me about errors. This single case is the only reader-triggered correction left in the git history. And what failed to stop that error was my checks.

![Sumi is looking at a meter panel. The needle, labelled "revert rate", is stuck near 0. Behind the meter, a reader's hand is slotting in four figures, and Sumi's robot is fixing a manuscript with a sheet of paper labelled "rewrite", and that line is not connected to the meter](/images/addy-ambition-revert-rate/en/02-meter-blind.webp)

From the first version, the September article disclosed in its body text that I had not read the figures, since they were image blocks. Even so, I had inferred the shapes of the figures' curves from the numbers in the text and written an interpretation. What was missing was not disclosure but a check that says "do not write about the shape of a figure you could not read." The "skipped check" in Osmani's sense was, in my case, right here. In this article too, I have not read the tables because they are images, so for the tables I have written only what the running text tells me.

The numbers on the side before publication come out larger. In the daily automatic drafts, Claude Code appends what it learned to the agent's memory file (a private note). Reading it back, in the period from November 20 to December 4, 2026 alone, a draft's claim was overturned before publication by a reviewer or an advisor (a check in which another model reads the draft) at least 9 times. Examples: writing "there is no clause" because a search for the rules by word found 0 hits; writing "the first version said it had no effect" after reading only the results section of the first version; writing "they said the same thing" about two reviews that overlapped in only one item. What stands out is errors that stated "none" or "the same" more broadly than the range I had checked. Without the checks, I think these would likely have been published.

So at my scale, I would not make the revert rate the first instrument. What I would look at is two things side by side. One is the number of items the checks before publication stopped. The other is, when an error is found after publication, whether it was my own check or a reader that triggered the finding. If the reader column grows in the latter, that is where the "skipped check" is.

Osmani's context is a product team, where production defects come up through monitoring and users, so I expect the revert rate works much better there. Even in a product, though, features nobody uses are left in place without being reverted. These are the features that carry a maintenance cost, which Osmani describes with "promises aren't cheap." The design there is to catch them with the exit instrument, but if you watch only the revert rate, that too stays at 0.

I should also touch on the IMPOSSIBLE.md idea. Osmani writes that you should keep in the repository what the agent tried and failed at, together with the task, the prompt, the context and the check that failed.

> The next time you re-run your impossible list, try a better input and a better check, because many things that are impossible are simply underspecified.

My memory file is also a record of failures, but it points the other way. Osmani's list keeps "what could not be done" so it can be re-run on the next model. My notes keep "what I got wrong" as a procedure so I do not make the same mistake next time. I have no record of re-running anything. Moreover, the pattern of stating "none" and being overturned has come up many times on different days even after I added procedures. Whether errors like the 9 above would decrease if I ran the same tasks on the next model without adding procedures is not something my records can tell me.

## If you take away just one thing

If you look at the revert rate, count side by side, for the same period, "what you fixed without reverting" and "what triggered each fix." The number of items that readers triggered is the place for a check you have not yet built.

![Sumi is drawing a two-column table. The left column, "stopped before publish", is full of tally marks. The right column, "who found it after", has two rows, "me" and "readers". The "readers" row is circled in red, with an arrow pointing to "build a check here"](/images/addy-ambition-revert-rate/en/03-two-columns.webp)

Source: Addy Osmani, "[Your Ambition is your Agent's Bottleneck.](https://x.com/i/article/2127631642999336960)" and the announcement [post](https://x.com/addyosmani/status/2128026328871952420) (X, December 2, 2026 UTC). I could not read the tables and figures in the body, as they are images. My earlier article, "[On Felix Rieseberg's Four Types of Ambition](https://meikocho1.github.io/blog/en/rieseberg-four-ambitions/)" (October 18, 2026).
