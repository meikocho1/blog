---
title: "Reading Spotify's shunt Benchmark"
emoji: "🚰"
topics: ["ai", "llm", "claudecode", "エージェント", "コンテキストエンジニアリング"]
published_at: "2026-09-10"
---

Here's the conclusion first.

> The headline 90% is the average of three scenarios that read large files in an internal Java monorepo. The breakdown is in a table in the README. The scenarios committed for reproduction are a different, much smaller set, and one of them is only **92 lines**. The plugin closes its gate at **350 lines**, so running that set yourself does not check the 90%.

**Correction (December 25, 2026):** This article originally said the 92-line scenario was included in the 90% average. That was wrong. I missed the table of measured results in the README and mistook the reproduction file `benchmarks.json` for the source of the 90%. I have rewritten the sections affected.

## In plain words

Claude Code, an AI that helps with programming, uses much more of the unit that measures the text an AI handles (tokens) when it reads large files. Spotify's engineering blog ran a product manager's post saying that an add-on (plugin), which has a cheaper AI do the reading and hand back only a summary, cut this amount by about 90%.

In the table in the published description, the 90% was the average saving across three reads of more than a thousand lines each. The set released for trying it yourself is different and much smaller, and one of its cases is 92 lines. The add-on only blocks a read and steps in for files over 350 lines by default, so running that set doesn't confirm the 90%. I didn't run the add-on; I read the published post and files.

When you see a percentage saved, checking what was read, and how many lines of it, keeps you from mixing up different measurements.

## About this article

The original is Spotify Engineering's [Portal by Spotify cut my Claude Code token usage by 90%](https://engineering.atspotify.com/2026/9/portal-by-spotify-cut-my-claude-code-token-usage-by-90) (September 3, 2026). It got [277 points and 176 comments on Hacker News](https://news.ycombinator.com/item?id=49571465).

First, let me correct three things about how it's been relayed.

**It wasn't written by an engineer.** The author is Dimitri Mazmanov, whose title is Principal Product Manager. Both of the English write-ups I read said "a Spotify engineer," but the article's byline doesn't say that. The original title is also in the first person: "cut **my** Claude Code token usage." This isn't a company architecture announcement. It's **a PM's record of fixing his own usage**, published on an engineering blog.

**It isn't "Spotify's agent architecture" either.** This is about one Claude Code plugin (`shunt`) that sits on an internal platform called Portal. It belongs to a different article series from Honk and Fleet Management.

**An honest disclosure.** I don't have Portal, so I haven't run the plugin. Everything below comes from reading the original and the files **committed** to the public repository [spotify/portal-ai-plugins](https://github.com/spotify/portal-ai-plugins). I did not rerun the benchmark.

## What it does, in three layers

The structure is straightforward.

| Layer | Contents | Nature |
| --- | --- | --- |
| Hooks | Watches `Read` via `PreToolUse`. **Blocks** above 350 lines by default | Enforcement |
| Scripts | `bulk-read` / `code-write`. Calls a cheaper model through the Portal CLI | Plumbing |
| Skills | Teaches Claude when and how to call them | Advice |

The cheaper model side is Gemini 2.5 Flash at temperature 0.2, with two roles: `bulk-reader` (reads) and `code-writer` (writes). A worker reads large files, and Claude gets back **only a summary**. To borrow the original's phrasing, the bulk goes to the worker and **never enters Claude's context**.

The author lists three places where it doesn't work. Edits can't be delegated (line numbers don't make it into the summary), reasoning can't be delegated (the worker missed a thread-safety bug), and latency is 10 to 30 seconds per call, with Portal's cap at 30 seconds. This is honest.

## The breakdown of the 90% is in the README

The original has no benchmark table. It has only this one sentence.

> Tested against a Java monorepo across four scenarios ... Mean bulk-read savings were around a whopping 90%.

The table is in the repository, in `plugins/shunt/README.md`. It was measured on a 162K-line Java monorepo.

| Scenario | Lines | Without shunt | With shunt | Savings |
| --- | --- | --- | --- | --- |
| Single large file | 4,014 | 33,684 tokens | 5,737 tokens | 82% |
| Source + test pair | 7,408 | 75,990 tokens | 4,148 tokens | 94% |
| Multi-file cross-service | 1,281 | 16,221 tokens | 821 tokens | 94% |
| Code-write | 3,667 | 40,614 tokens + generation | 833 lines to disk | - |

Only the first three have a savings rate. So it isn't "an average of 90% over four scenarios." It's **the average of three reading jobs**. Add 82, 94 and 94, divide by three, and you get 90.

An average of rates gives small and large cases the same weight. So I summed the tokens of the three and recalculated: 125,895 becomes 10,706, a cut of about 91.5%. **The averaging did not inflate the number.**

Still, all three are reads of more than a thousand lines. The 90% describes large reads. It does not mean everyday work as a whole gets 90% cheaper.

## What you can reproduce is a different, smaller set

The repository also has `plugins/shunt/evals/benchmarks.json`, which you can run with `evals/run.sh --benchmark` (it needs portal-cli authentication). The names are similar, but the contents differ from the README table.

| # | Name | Type | Files read | Lines |
| --- | --- | --- | --- | --- |
| 1 | single-large-file | bulk-read | websocket-handler.ts | 603 |
| 2 | multi-file-cross-read | bulk-read | the above + 2 more | 695 |
| 3 | source-plus-test | bulk-read | user-service.ts + order-service.test.ts | **92** |
| 4 | code-generation | code-write | — | — |

All three files are TypeScript, and there is not a single `.java` file in the whole repository. Spotify could hardly publish its internal monorepo, so it's natural to take this as a set rebuilt for publication. There's nothing malicious in it.

The one to watch is number 3. The README's "Source + test pair" is 7,408 lines. This one is 36 plus 56, or 92 lines. The plugin starts blocking `Read` at 350 lines by default, so **if you read 92 lines, the hook does nothing.** The author gives the reason.

> The line threshold exists for this reason, below it the overhead of delegation exceeds the savings.

By that rule, number 3 is a case you wouldn't normally delegate. The first of the 17 cases in `hook-evals.json` is also named `small-file`, and it tests that small files pass through.

![A bundle of 92 lines of paper passing under a gate marked 350 lines. The gate stays open, its bar fully raised](/images/one-scenario-below-its-own-gate/en/01-under-its-own-gate.webp)

So if you run `--benchmark` and get something other than 90%, that doesn't refute the original. If you get something close, that doesn't confirm it either. **The two measure different things.** To check the 90% in your own environment, I think the quickest way is to measure on your own files of more than a thousand lines.

## v1 was a router too. What changed was enforcement

This is the part of the article I find most interesting. According to the original, **the first version was a set of routing rules written in CLAUDE.md**.

> It sort of worked: Claude would read the instructions and self-route to Portal. But it had problems. The rules were advisory, not enforced. Claude could ignore them.

"It sort of worked." So the router already existed at v1. What changed in v2 was **not how clever the routing was, but whether it could be ignored**. The request became a latch.

This points to the same place as an official Anthropic piece I read a little earlier ([my article](https://meikocho1.github.io/blog/claude-official-cost-down)). That one was about old instructions no longer fitting once the model generation moves up. This one answers the problem that instructions can be ignored: **stop instructing and make it a hook**. The causes differ, but both say that an instruction you wrote won't necessarily keep working.

![Next to a paper notice labeled CLAUDE.md, a gate that actually comes down. The paper is curling up](/images/one-scenario-below-its-own-gate/en/03-a-note-and-a-latch.webp)

## The answer to "isn't this just subagents?" is in a July issue

The HN comments included reactions like these.

> This does seem to just be a subagents implementation.

> Pretty sure claude code already delegates reading a large codebase to haiku subagents.

I thought so at first too. But the same thread had a verifiable counterexample. The title of `anthropics/claude-code` [issue #72940](https://github.com/anthropics/claude-code/issues/72940) (July 1, 2026, closed) is:

> [DOCS] Sub-agents page still says the built-in Explore agent uses Haiku; v2.1.198 has it inherit the main model

**The built-in Explore subagent is no longer Haiku.** From v2.1.198 it inherits the parent model (capped at Opus). The report says only the documentation still said Haiku.

In other words, "Claude Code already delegates to a cheaper model" **stopped holding true as of July**. If you run on Opus, Explore also runs on Opus. You pay frontier-model prices for read-only work. shunt fills that hole.

And as another HN comment wrote, that hole can also be filled just by pinning the Explore agent to a cheaper model. There must be plenty of people who should look there before installing a plugin.

## My take

I think the value of this article is not the 90% but that it **put "reading" and "deciding" on separate budgets**.

So far, talk about context reduction has mostly been about "reducing how much goes in." Uber pushing 1,000 MCP tools out of context is that, and so is `/compact`. This one is different: **it didn't reduce the amount**. In the README's example, a file worth 33,684 tokens is still read somewhere. Only where they're read changed. They moved from the expensive desk to a cheap desk.

So I think the effect should be measured not by "how much was cut" but by **what was left on the expensive desk**. The original draws the line early with "edits can't be delegated, reasoning can't be delegated," probably because the author was thinking the same thing. Those three limits aren't a confession of failure. They are **a definition of what stays on the expensive desk**.

![A big bundle of paper pushed through a window, and only one small card comes back](/images/one-scenario-below-its-own-gate/en/04-a-bale-in-a-card-out.webp)

One more thing. It reminded me of momo5502's audit ([my article](https://meikocho1.github.io/blog/subagent-isolation-costs-duplication)). That was an analysis of a 2GB log showing that, because subagents are isolated, they reread the same file over and over and ended up costing tokens. This original's "edits can't be delegated; if you need to edit, reread the relevant part yourself" is **precisely the bill for that duplicate reading**. The author acknowledges it and cuts a hole in the hook that lets targeted reads through. On the same problem, one side "cut" and the other "cut a hole."

## If you take away just one thing

**When you see savings reported in percent, check what was read, and how many lines of it.** This 90% was the average of three reads of more than a thousand lines each. The published reproduction set differs in both size and language. I mixed the two up at first. Sitting in the same repository doesn't make them the same measurement.

## Sources

- Dimitri Mazmanov (Principal Product Manager), [Portal by Spotify cut my Claude Code token usage by 90%](https://engineering.atspotify.com/2026/9/portal-by-spotify-cut-my-claude-code-token-usage-by-90), Spotify Engineering, September 3, 2026
- [spotify/portal-ai-plugins](https://github.com/spotify/portal-ai-plugins): the `plugins/shunt/` README, `evals/benchmarks.json`, `evals/hook-evals.json`, `evals/run.sh`, `evals/fixtures/`
- [Hacker News thread](https://news.ycombinator.com/item?id=49571465) (277 points / 176 comments, September 4, 2026)
- [anthropics/claude-code issue #72940](https://github.com/anthropics/claude-code/issues/72940) (July 1, 2026)

Line counts for the reproduction set come from fetching the files on the repository's `main` branch on September 10, 2026 and counting them. I checked the README table on December 25, 2026. The original also says that a quarter of engineering leaders spend $200 to $500 per developer per month on tokens, and that AI coding costs are expected to exceed the average developer's salary by 2028. I haven't verified either, so I didn't use them.
