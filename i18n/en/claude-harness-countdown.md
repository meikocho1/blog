---
title: "Claude's Budget Countdown Experiment"
emoji: "🎫"
topics: ["claude", "ai", "エージェント", "評価"]
published_at: "2026-12-11"
---

When the budget ran low, who picked up the tickets Claude handed off? The researchers found handoff notes that went unread.

> I would keep the original ticket open until the next queue acknowledges receipt. Closing it when someone writes a note can leave the customer waiting indefinitely.

---

## In plain words

Researchers gave Claude a budget countdown while it handled requests at a simulated support desk. When the countdown began from a small number, Claude wrote handoff notes for late tickets and wrapped up, even though nothing had forcibly stopped it. No one picked up the notes.

Both groups saw a countdown. With the larger starting budget, Claude resolved every late-shift ticket. If I were running that desk, I would open a ticket marked complete and check who took it over.

## The countdown was not decoration

I read the full text of Anthropic researcher Lance Martin's [“Unhobbling agent harnesses,”](https://claude.dev/blog/unhobbling-agent-harnesses/) published on December 8, 2026. I did not inspect the support-desk implementation or the logs of individual runs. The ticket and cost figures here are the aggregates in the published post.

In the experiment, Claude Opus 5.5 received 12 requests per shift. Each tool result also displayed the remaining token budget. One condition counted down from 6,000; the other from 40,000. Neither display was connected to machinery that terminated the run at zero.

Martin describes what happened under the smaller budget this way:

> Nothing enforced the limit, but as the countdown ran low, Claude stopped and wrote hand-off notes that nothing picked up.

The execution environment did not stop the run; Claude did. Even without enforcing a hard ceiling, the display became evidence that it was time to wind down.

![Sumi turns a large countdown dial while moving the requests left at the end of a line into a handoff box](/images/claude-harness-countdown/en/01-countdown-handoff.webp)

## The 41% is not the resolution rate for every ticket

The difference appeared in the final five tickets of a shift. Across 18 shifts, that makes 90 tickets. The condition starting at 6,000 resolved 37; the condition starting at 40,000 resolved all 90. Multiplying 37/90 by 100 gives about 41.1%, which rounds to the reported 41%.

That denominator matters. The 41% is not the resolution rate across all 12 tickets in every shift; it covers only the late-shift subset. Both conditions also showed a remaining balance, so the comparison does not tell us that hiding the balance would help. It shows that, with the same display mechanism, the initial budget changed how Claude handled the end of a shift.

![Sumi counts bundles of five late-shift tickets. Two trays show 37 of 90 and 90 of 90 resolved across 18 shifts](/images/claude-harness-countdown/en/02-late-shift-tickets.webp)

## Reviewing every step increased only the cost

The post also reports an experiment in which another model reviewed every tool call. Average cost rose from 1.81 cents to 3.42 cents per ticket, with no observed improvement in accuracy.

That result does not mean review is useless. The experiment reviewed every intermediate tool call, not the completed job at the end. The post instead recommends giving clear completion criteria up front and checking the finished work against them. The figure gives no cost or accuracy result for moving the review to the end.

## My view: a handoff needs an acknowledgment

If I brought this experiment into my own support operation, I would first split termination logs into two groups. Did the runtime stop the agent, or did the model decide to stop? This failure belongs to the second group, so merely raising the cap leaves the failure mode intact.

My completion rule would require one of two states: the request is resolved, or the receiving queue has acknowledged the handoff. Writing a note is not a handoff. It is only putting paper into an unattended box. Until an acknowledgment—something like a receipt number—comes back, the ticket should remain with the original owner. Then a small budget may still cause a handoff, but it cannot make an unresolved ticket look resolved.

![Sumi pushes a handoff slip into a long tube, but nobody waits at the other end and the slip returns without an acknowledgment stamp](/images/claude-harness-countdown/en/03-accepted-handoff.webp)

The 37 and 90 do not identify the correct budget. They identify the logs to open next. For tickets left late in a shift, put the stop reason beside the receiving queue's acknowledgment. That is where I would start the repair.
