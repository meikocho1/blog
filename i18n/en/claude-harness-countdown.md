---
title: "Claude Saw the Budget Countdown and Handed Off Unfinished Tickets"
emoji: "🎫"
topics: ["claude", "ai", "エージェント", "評価"]
published_at: "2026-12-11"
---

## In plain words

An AI handling support requests was shown a small budget and how much of it remained. Although it could still keep working, it wrote handoff notes and stopped. There was no next agent waiting to take over.

This is behavior that Anthropic's Lance Martin observed in a simulated support desk. The system around an agent—its instructions, available tools, and even a display of time remaining—is often called a harness. What makes this experiment interesting is that changing only a number shown on screen changed what “finish the job” appeared to mean to the agent. [Lance Martin, “Unhobbling agent harnesses,” Figure 8, December 8, 2026](https://claude.dev/blog/unhobbling-agent-harnesses/)

## What the final five tickets reveal

Each shift in the experiment contained 12 support requests. Whenever the model used a tool, the response also told it how much of its token budget remained. One condition counted down from 6,000 tokens; the other started at 40,000. In neither condition was the displayed number connected to a mechanism that forcibly terminated the run at zero.

The difference appeared near the end of a shift. Looking only at the final five tickets in each of 18 shifts—90 tickets in total—the condition starting at 6,000 resolved 37. The condition starting at 40,000 resolved all 90. As the smaller displayed budget ran down, Claude wrote handoff notes, but nobody was there to pick them up. The “41%” in the original post is the resolution rate for this late-shift subset, not for all tickets in every shift. [The conditions and counts come from Figure 8 of the original post.](https://claude.dev/blog/unhobbling-agent-harnesses/)

![Tickets resolved among the final five of each of 18 shifts, 90 tickets total: 37 with a displayed budget of 6,000 and 90 with a displayed budget of 40,000](/images/claude-harness-countdown/en/01-final-five-resolved.webp)

Both conditions displayed a remaining balance. These numbers therefore do not show that hiding the balance would improve performance. What they do show is that, with the same countdown mechanism, the initial budget shown to the model changed how it handled the end of a shift. If this happened in my own support operation, I would start with the termination logs. A run stopped by the execution environment and a model stopping because it believes it has handed the work to someone else require fixes in different places.

## When more review was added, what actually increased?

The same post includes an experiment in which another model reviewed the work after every tool call. Average cost per ticket rose from 1.81 cents to 3.42 cents, with no observed improvement in accuracy. The placement of the review matters: this was not a final inspection of completed work. Martin instead recommends stating the completion criteria up front and checking after the work whether those criteria were met. [See Figure 3 and “Adding and removing structure” in the original post.](https://claude.dev/blog/unhobbling-agent-harnesses/)

If I operated this support desk, the completion criteria would include one of two outcomes: either the request has been resolved, or a handoff queue has accepted it. Some requests genuinely need an answer from someone else, so handing them off is a valid option. But if the ticket closes as soon as the agent writes a note, cases that were only “handed off in the model's mind” get mixed into the resolved count.

I would then vary the displayed budget and compare not only total cost, but also how many tickets remained at the end of each shift. The experiment's 37 and 90 do not tell us the correct budget to display. They tell us which tickets to open and inspect in the next operational test.
