---
title: "Reading Warp's Guide to Fixing Verification Loops, and Measuring Exhaustive vs. Random Checking"
emoji: "🪴"
topics: ["ai", "エージェント", "typescript", "評価", "開発プロセス"]
published_at: "2027-01-01"
---

Ben Holmes of Warp wrote "It's time to fix your agent verification loop" (December 29, 2026). It lays out three steps for the checks an agent runs on its own work: make them lean, make them fast, make them robust.

Here is the conclusion first.

> I agree with what's in the three steps. But for step one, cutting tests from 340 to 122, the original gives only **the time saved**. It has no number for **the bugs the suite can no longer catch**. As the Sulat replication recommends, I think you should plant bugs and count how many get caught before you cut anything. For the formal verification in step three, I wrote a small model and measured it. To **find** a bug, random runs took a median of one try and ten at most. To **say there are none left**, even 100,000 runs sometimes fell short. That second job is the reason to use an exhaustive tool.

---

## In plain words

When you have an AI write a program, it runs automatic checks called "tests" after each change. If the checks are slow, the waiting adds up. If they are loose, mistakes slip through. Ben Holmes of Warp, a company that makes software for developers, says to throw out the tests you don't need, speed up the rest, and then add other kinds of checks.

The throwing-out part is what caught my attention. Fewer tests run faster, of course. What I want to know is whether any mistakes now get missed because of it, and the original article doesn't give that number. Another writer planted mistakes in a program on purpose and counted. A careful trim didn't miss more. A deep cut did.

I also built a small model of two devices editing the same note, and compared trying operations at random with checking every possible order. Random was plenty for finding one mistake. Saying "there are no more mistakes inside this model" took checking everything.

## About this article

- Original: Ben Holmes, [It's time to fix your agent verification loop](https://www.warp.dev/blog/fix-your-agent-verification-loop) (Warp blog, December 29, 2026). I came to it through the author's [post on X](https://x.com/bholmesdev/status/2138010573598032078)
- A replication: JP Caparas, [How to build a better agent verification loop](https://news.sulat.com/2026/12/31/agent-verification-loop/) (Sulat, December 31, 2026)

I couldn't open the X post, so what I read is the Warp blog version. I haven't watched the linked video or tried the demo. Warp sells products for running agents, and the article recommends them several times. Warp's numbers are self-reported and I haven't checked them. I haven't re-measured Sulat's numbers either. Sulat's writer discloses being an ambassador for OpenAI and others, and the replication uses OpenAI's Codex.

The only thing I measured myself is the small model in the second half.

## The three steps

**Lean.** Agents copy the way tests are written in your codebase, so bad examples multiply if you leave them in. On Warp's marketing site, three kinds were thrown out:

- Tests glued to the implementation, which only confirmed that a page rendered certain HTML and CSS
- Mocks that didn't reflect production. Instead of reaching for Playwright, the agent had invented its own integration tests
- Tests for surfaces nobody had agreed to test, such as an internal tool

It wasn't only deletion. The original also says the mock-heavy tests were rewritten in Playwright, and that critical flows such as pricing and signup were covered with E2E tests. The result took the suite from 340 tests to 122, and CI from 102 seconds to 17.5.

> For our design team, it made the difference for whether they'd use agents at all.

**Fast.** First, turn on ESLint caching. Next, parallelize tests in CI. Finally, move whatever rules you can to Rust-based linters such as Oxlint or Biome. On Warp's largest codebase, uncached lint went from 1 minute 14 seconds to 50 seconds, and a cached run takes 2 seconds.

**Robust.** Three things: QA agents that operate the screen, property tests, and model checking with tools like TLA+. Before merging, the QA agent runs in a mock environment and attaches recordings to the PR. After merging, it runs against staging and can open a revert PR if it finds a problem.

## What were the deleted tests catching?

Back to step one. Going from 340 to 122 is a net cut of 64%. Every reason the original gives for dropping them makes sense to me. But it doesn't say how the suite's ability to catch bugs changed.

Sulat's article measured that. Using Hubble.md, a Markdown editor Holmes builds, the writer had Codex cut the tests, planted 2,147 bugs with a tool called Stryker, and counted how many were caught.

| Suite | Bugs caught | Share |
| --- | --- | --- |
| Original (124 tests) | 1,391 | 64.8% |
| Careful trim, with reasons (112 tests) | 1,402 | 65.3% |
| Asked to cut to about a third (41 tests) | 1,280 | 59.6% |

The careful trim caught slightly more. The deep cut caught 111 fewer, and all 41 tests still passed when saving quote blocks was broken outright.

Both suites are green. **Looking at green can't tell them apart.** The original doesn't let us tell which one Warp's 122 tests resemble, and since the subject is different, Hubble's result can't be applied to Warp's site.

When I read about [the Claude Code team's verification gates](/articles/claude-code-team-verification-gates), what stayed with me most was the rule that changes can't modify their own checks. Having an agent cut tests lifts exactly that rule. So I think it should be kept apart from ordinary work and come with a yardstick from outside the tests: bugs caught before and after.

## Use ESLint's cache only in the local loop

Step two also has a caution the original doesn't mention. ESLint's cache skips files that haven't changed. According to Sulat, ESLint's documentation says it doesn't track dependencies between files, and the typescript-eslint team doesn't recommend `--cache`.

Sulat's example: make `save()` in `save.ts` async. The caller in `app.ts` now needs an `await`. But `app.ts` itself hasn't changed, so the cached lint passes and the full lint fails.

Sulat recommends splitting it: cache in the agent's loop, no cache on the build server before merging. If you use rules that read types, I'd do the same.

## Can random runs replace 46,826 states?

Step three contains this sentence. Holmes had modeled a homemade sync service in TLA+ and let the checker explore it.

> TLC explored 46,826 states to figure this out, and I would have needed 46,826 matching unit tests, or hundreds of thousands of property check runs, to reach that conclusion otherwise.

Sulat ported the model to JavaScript, fired random operations at it, and reports that each of the five broken rules turned up at a median of 20 to 140 tries (the slowest of 1,000 searches took 1,361). That's far fewer than hundreds of thousands. Sulat's way of sorting this out is that random testing finds a bug quickly, while checking every path shows there isn't another one inside the model. I wanted to see how big that difference gets, so I measured it on a small model.

I didn't use Holmes's model. I wrote a small one in Python. Two or three devices edit one note and sync it. A sync is two moves, "read from the server" and "write to the server," and other devices can cut in between. The bug I put in on purpose: when writing, it doesn't check whether the server has moved on since the read. If an edit that was on the server disappears, that counts as a violation.

For the random side, one "run" means picking one of the currently possible operations with equal probability, and repeating until nothing is left to do. "Runs to find" counts runs until a violation appears, measured 1,000 times.

| Model | Total states | Runs to find (median / max) | Share of states seen by 10,000 runs | Share of states seen by 100,000 runs |
| --- | --- | --- | --- | --- |
| 2 devices, 2 edits and 2 syncs each | 1,625 | 1 / 10 | 99.1% | 100% (reached at 40,892) |
| 3 devices, 1 edit and 2 syncs each | 14,165 | 1 / 5 | 76.2% | 97.9% |
| 2 devices, 3 edits and 3 syncs each | 25,974 | 1 / 6 | 64.6% | 94.2% |

Finding it is nearly instant. This bug takes only six moves, and you step on it as soon as devices act at the same time.

Seeing every state was hard. Even the smallest model took about 40,000 runs to cover 1,625 states with this random seed (the count varies severalfold by seed). The two larger ones weren't covered after 100,000. An exhaustive search that visits every state in order takes about 0.1 seconds even on the largest model.

I also ran the exhaustive search on a fixed version, which re-reads if the server has moved on before writing. It found zero violations in all three. **That zero means something because everything was looked at.** If 100,000 random runs had found zero, we still wouldn't know what sits in any states left unseen. And unless you count the total separately, you can't even tell whether any were left.

So, in line with how Sulat sorts it out, I also read the two articles' numbers as not contradicting each other. If "that conclusion" means having exhausted the states, an estimate of hundreds of thousands doesn't look exaggerated (I'm extrapolating from my small model; I didn't measure on Holmes's). If it means having found a bug, random is quick enough.

The limits: this is a toy model with a single bug that is easy to step on. A bug that only appears in a rare order would take more random runs to find. The exhaustive zero also holds only within the number of devices and operations I set. And if the model and the real code drift apart, it guarantees nothing, as the original also warns.

## The order I would use

The original goes lean, fast, robust. As an order of what's easiest to start, I get it. I'd add one yardstick before step one. Most of the items below are Sulat's steps and checklist, put in order by me.

1. **Measure.** Pick a few important files, plant bugs, and record how many today's tests catch
2. **Trim.** Don't give a target count. Ask for a reason for each deletion, then measure again
3. **Speed up.** Cache in the agent's loop; everything, uncached, before merging
4. **Write one property.** Start with a pair of operations that undo each other, such as save and reopen
5. **Go exhaustive only where order is scary.** Sync, queues, payments. Run random orders against the real code first, and use model checking when choosing a design or when you need to say there are none left

Property tests and exhaustive search share a weakness: they protect only the rules you wrote. The original says so too.

> Checkers only guard the rules you define

In Sulat's replication, after Codex made all eight given rules pass, seven rules it hadn't been shown were tried, and five still failed. An agent fixes what the rules cover. Sulat says to spend your review time on the rules, and I agree.

## If you take home one thing

**Before you cut tests, plant some bugs and count how many get caught today.**

A clock tells you when things got faster. Nobody notices what you've started to miss unless you measured it.

## Sources

- Ben Holmes, [It's time to fix your agent verification loop](https://www.warp.dev/blog/fix-your-agent-verification-loop), Warp, December 29, 2026 ([post on X](https://x.com/bholmesdev/status/2138010573598032078))
- JP Caparas, [How to build a better agent verification loop](https://news.sulat.com/2026/12/31/agent-verification-loop/), Sulat, December 31, 2026

Test counts, CI and lint times, and the 46,826 states are the original's numbers. The planted-bug counts, the ESLint cache example, the medians of 20 to 140, and the results for the eight and seven rules are Sulat's, and I know the ESLint and typescript-eslint documentation through Sulat. Only the table comparing exhaustive and random checking is my own measurement, on my own model, with a single fixed random seed.
