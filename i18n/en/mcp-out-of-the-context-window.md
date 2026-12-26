---
title: "How Uber Trimmed Its MCP Tool Definitions"
emoji: "🏭"
topics: ["ai", "llm", "mcp", "エージェント", "コンテキストエンジニアリング"]
published_at: "2026-08-31"
---

Here's the conclusion up front.

> This post is circulating as "at Uber, 70% of PRs come from agents," but that's not what it's really about. **It's a story about driving the unit cost down while usage grew 7x, not about cutting the total**, and one of the big levers was **pushing MCP tool definitions out of the context window**. With 100 tools, 50K to 70K tokens of schema were being resent every turn. They eliminated that with CLI resolution and tool search, then cut further with code-mode: more than 50% in an internal test that ran the same five SQL queries both ways, and more than 90% when the calls were batched.

## In plain words

When AI is connected to tools through a shared standard (MCP) in the usual way, descriptions of even the tools it never calls are loaded and sent again on every turn. An article by Uber's engineers says that in an example with more than 100 tools, this comes to about 50K to 70K of the units that measure the text an AI handles (tokens).

So Uber changed things so the AI calls the tools it needs through commands typed to the computer. They also let it search for a tool before loading it, and pack many round trips into one small program. According to the company, cutting this kind of waste lowered unit costs while usage grew sevenfold.

When I published this, I had read the full text posted on X, but not the figures. Still, the step I'd take away is to count how much gets loaded before you even type an instruction.

## About this article

- Original: [Running a Software Factory Efficiently at Uber Scale](https://www.uber.com/us/en/blog/efficient-software-factory/), Uber Engineering, August 27, 2026
- Full text posted on X: [@UberEng](https://x.com/ubereng/status/2093444169037762840) (August 28, 2026, posted by @udaykiran)
- Related talk: [The Software Factory vision at AI Engineer 2026](https://youtu.be/17-YSUHo6Lk)

An honest disclosure first. **When I published this, I hadn't been able to read the figures in the original.** I read this piece from the full-text post on X, and the main figures in the body (the four layers, the six-term cost equation, the table of weekly and monthly metrics, the uReview Pareto chart, the code-mode measurement table) were inside images in the X post and weren't carried over as text. On December 25 and 26, 2026, I opened the original page and checked just two of them: the alt text of the equation figure and the code-mode measurement table. The other figures remain unchecked. I haven't watched the talk either. So for what's inside the remaining figures, as I'll explain below, I either **don't quote it** or I mark it clearly as secondhand.

## Let me get the numbers out of the way first

The scale, from the opening.

- Over **70%** of PRs are **attributed** to local or cloud agents
- Engineers have built over **3,600** agent skills, run over **30,000 times a day**
- From February to mid-August 2026, weekly active users are up **7x** and weekly agent requests are up **9.4x**
- Meanwhile, total AI spend has been **roughly flat since April**
- Holding the model fixed and isolating only their own optimizations (February to July), **cost per 1,000 model requests is down about 34% from its peak**, and **cost per session is down 52% from the June peak**

"70%" is the kind of number that tends to wander off on its own, but the original's word is "attributed." It says **attributed to agents**. It doesn't say the agents wrote them, and it doesn't say no humans were involved. The original itself goes on to list "code review, CI self-healing, E2E PRs, on-call triage, bug debugging" and says these **involve human review or escalation**.

As for the risk of using PR counts as a productivity metric, I covered that in another post (the one about someone who measured their own commit count and noted themselves that "using commit count as a productivity metric isn't necessarily accurate"). I won't repeat it here. **The value of this article lies not in the percentage but in how the unit cost is broken down.**

## The cost equation: grow the top two terms

The backbone of the original is breaking agent-session cost into six multiplied terms. And what matters is that **they're not trying to reduce all of them**.

> The first two terms represent adoption & engagement, which we want to keep growing across our overall user base, whether users use it interactively or agents handle tasks on their behalf. The three middle terms provide opportunities for optimization: **the work the agent does on its own behalf**, on top of the request an engineer actually made. That is where most of our effort goes.

This split is the design of the whole article.

- The top two terms (how many people use it, how often) = **grow**
- The middle three terms (what the agent adds for its own sake) = **cut**
- The last term (price per token) = **choose through routing**

So the conclusion reads the same way.

> By **eliminating wasted, zero-value token consumption** rather than relying solely on lower unit prices or downgrading tooling, we scaled usage 7x while simultaneously reducing unit costs across all metrics and improving/maintaining output quality.

What I liked was the phrase "the work the agent does on its own behalf." The tokens when an engineer says "fix this bug" and the tokens the agent spends on "where was that file again?" look the same on the invoice. Because they built the framework for counting them separately first, what to cut became clear.

## The figure for that equation has already been miscopied

Here's what looks like a digression but isn't.

**The body text never says what the six terms actually are.** It only says "it can be broken down into six terms"; the terms themselves are in the figure (Figure 4) and its alt text. I missed that at first.

So I looked at two secondary sources, and this is what I found.

- One write-up: users × sessions per user × turns per session × requests per turn × tokens per request × price per token
- Another write-up: users × requests per user × input tokens per request × output tokens per request × price per token × turns

**They disagree.** The number of terms matches, but the contents differ. One separates input and output tokens and the other doesn't. One has sessions per user and the other doesn't.

A day or two after publication, two different equations from the same single figure were already in circulation. The alt text of the original figure reads "users × sessions/user × turns/session × requests/turn × tokens/request × price/token", so **the first one is right** (checked and added on December 25, 2026).

This is the same structure as what I wrote earlier about the TokenOps article (headlines survive the summary, definitions get dropped). That time, a one-step summary had swapped the control group. This time, **information that lives in an image forks when it's converted back into text**. A figure is hard to quote, so the writer puts it into words based on their own understanding. That's the fork point.

The practical lesson, I think, is that **if you put an equation, a definition, or a schema in a figure, it breaks in the summary**. This isn't a criticism of the original (figures are indeed easier to read), but the person quoting has no choice but to go look at the figure.

![Sumi is copying a blackboard from a single figure, but beside them another Sumi looking at the same figure has written a different formula. The two boards are placed side by side so they can be compared.](/images/mcp-out-of-the-context-window/en/01-one-figure-two-transcriptions.webp)

## The main point: push MCP out of the context window

This is the center of what to take away.

Uber has consolidated MCP behind **a single gateway**. Internal and third-party SaaS together add up to **over 1,000 MCP servers**. The design is to do authentication and policy enforcement in one place.

The problem starts here.

> However, standard MCP loads **all tool schemas directly into every session**, regardless of whether an engineer will ever invoke them in that session or not. For example, with over 100 tools installed, this pre-loading added **approximately 50K-70K tokens of schema overhead** to the initial prompt, which was subsequently **re-sent on every context turn**.

50 to 70K for 100 tools. And every turn. The SaaS side is worse: in the original's examples, **a workspace suite is 49 tools at about 22K tokens**, a messaging one is 34 tools, and a project-management one is 46 tools. The original's phrasing is spot on.

> Loading two or three vendor servers makes **the agent carry more schema overhead than the file being edited before a user even enters a prompt**.

The fix comes in three layers.

**1. CLI tool resolution.** Stop connecting MCP directly and have the model run shell commands. The CLI resolves tools dynamically against the gateway at call time. As a result, **Uber's MCP schemas disappear from the session context**. All 1,000+ MCP tools on the internal gateway are projected as CLI commands.

**2. Tool search.** The model searches the tool catalog and loads only what it needs, on demand. The original also notes that selection accuracy doesn't drop as the number of tools grows.

**3. code-mode.** This was the most interesting one. If tools can be called directly as shell commands, the model can **bundle multiple actions into a single script**. The chattier the protocol, the better it works.

> For instance, executing a single SQL query requires submitting the request, polling status 2 to 5 times, and retrieving the output. Code-mode streamlines this entire flow into an automated Python loop, **keeping intermediate polling out of the model’s active context**.

And then the measurements.

> The initial three rows highlight the main finding: **even for minimal result sets far below response-size limits, code-mode reduces token usage by more than 50%.** Rather than bypassing large data payloads, these efficiencies stem from **eliminating unnecessary overhead**, including schema initialization, multi-turn polling, and redundant step-by-step reasoning.
>
> Bulk workflows compound the effect, because the loop that would have been N model turns becomes one script and the savings compound to **more than 90%**.

The measurement table on the original page lists the results of running five SQL queries both ways. The savings are 55%, 58%, 71%, 59%, and about 100%, in that order (checked and added on December 26, 2026).

And the final move is **making the cheaper path the default**. They've prepared **25+ code-mode skills in advance** for commonly used MCP servers, so that standard workflows automatically take the cheapest route.

### I think this is a story about design, not about how to use MCP

From here on it's my reading.

MCP's central design decision was "put tool definitions in the context." The model can only call what's in front of it, so it's the natural design. **And it's correct when you have 10 tools.**

The problem is that this design's cost scales with **number of tools × number of turns**. With 10 tools and 5 turns it's noise, but with 100 tools and 50 turns, **spend that's already fixed before you've typed a single character of prompt** can make up most of the total. Uber's numbers (50 to 70K × every turn) are exactly that.

Uber's answer wasn't "get rid of MCP." The gateway is still there. What they stopped was **putting MCP in the context**. They kept MCP as a protocol (unified authentication, policy, discovery) and **moved only the execution path to the shell**.

There's an obvious objection to this: "tool search is available on the MCP side too, and lazy loading of schemas is a solved problem." I think this objection is half right. The half is that **lazy loading doesn't produce the effect of code-mode**. What code-mode cuts isn't "schema size" but "**the number of turns**." When you fold five polls into one script, what disappears is all five round trips (and all the context that gets resent each time). However you tweak how tool definitions are loaded, that part doesn't shrink.

So the implication of this article, as I understand it, is this. **Between the agent and its tools, running scripts is structurally cheaper than calling functions.** MCP defines the former, and getting to the latter takes machinery on the outside.

![On one side, Sumi tries to work at a desk with a huge backpack still on their back. On the other, the same Sumi has put the backpack on a shelf and picked up just one tool they need.](/images/mcp-out-of-the-context-window/en/02-carry-it-all-or-fetch-one.webp)

## Four defaults you can copy today

The article is full of Uber-scale stories, but there were four things you can take home as settings, as they are.

**1. Auto-compaction at 400K. Even with a 1M-context model.** The original's reason is "balancing model performance against cache bursts and the repeated cost of input tokens." That's 40% of 1M.

This is where I stopped. This number points the same direction as Maurice Heumann's audit that I covered in another post (they had been compressing only after using 93 to 100% of the 1M window, and brought it down to 60%). **One comes from tens of thousands of hours of fleet operation, the other from one person's four-week experiment, and they independently arrive at "compress much earlier than the default."** I think that falls into the category you can trust. But one says 40% and the other says 60%, so the exact value depends on your own workload.

**2. Default reasoning effort to Medium.** The reason is clear: output tokens, including reasoning tokens, are billed at several times the rate of input tokens on the major models. It's a setting that **directly cuts the most expensive category**.

**3. Prompt-cache TTL of 1 hour (interactive only).** Cache reads cost 0.1x the normal input rate. The write premium differs, though: 1.25x for 5-minute entries and 2x for 1-hour entries. Anthropic offers 5 minutes and 1 hour; OpenAI offers 30 minutes.

> Because engineers often leave interactive sessions idle for more than 5 minutes, we transitioned from the default 5-minute TTL to a 1-hour window. These frequent idle gaps previously invalidated the prefix cache, forcing costly full-price context rebuilds.

Keeping **subagents at 5 minutes** is a nice detail. Their runs are short-lived, so there's no reason to pay the 2x write premium.

**4. Default subagent model to the weaker one.** The original calls this "the highest-impact lever, proven, and growing in importance." The reason: "subagents execute well-defined tasks with specified inputs, so they often don't need frontier-level reasoning." The main model does task decomposition and evaluation, and subagents do the execution.

## The choice not to set a hard cap

One more part that was interesting as a contrast.

Uber **doesn't stop agents with a spending cap**. The original's phrasing is "to avoid imposing strict caps," and what they put in place instead is the following.

- A real-time cost counter in the status line (always visible in the terminal)
- Shared spend tiers across harnesses (not per-tool budgets)
- **Slack notifications at 50/80/100% of expected spend** (to give time to plan)
- Tier increases need manager approval, with fast turnaround
- A dashboard skill that shows the cost breakdown

This is the opposite choice from Microsoft's TokenOps that I covered earlier (a mechanism that HALTs a run when it exceeds its budget). TokenOps aims to "stop runaway behavior," while Uber aims to "let engineers judge ROI on their own." In the original's words: "**enable engineers to independently evaluate the ROI of a task while mitigating runaway spend**."

It's not a matter of which is right; I think **what they're stopping is different**. What TokenOps is trying to protect is automated runs, where there's no human to make a call. What Uber is handling here is interactive sessions, with a person in front of the screen. If there's a person, showing beats stopping. In fact, Uber has set up **a separate tier** for managed agents.

**Visibility for paths with a human, a cutoff for paths without.** That's how I make sense of the two side by side.

## The session-analysis dashboard's 16 items

Finally, the part I most wanted to copy. The status line only shows the total, so to fill in what lies beyond it there's the "session-analysis dashboard." It's built into the runtime, with no setup or opt-in. Run the `cost dashboard` skill and it analyzes all of that user's session traces across local and remote sandboxes.

And rather than output aggregate numbers, it **detects 16 kinds of anti-patterns and shows each with its dollar impact and a concrete fix**. Examples given:

- **Model routing mistakes**: running a simple multi-turn session on Opus when Sonnet would do
- **Context-window bloat**: a large MCP payload (say, a 40KB response) stays in context and gets billed again on every later turn
- **Cache-expiry inefficiency**: resuming a session after a long break, where an expired prompt cache forces a full prefix rebuild
- **Prompt-initialization overhead**: preloading 100K tokens of system instructions and tool definitions before any user input

All four of these are things **you can count in your own logs**. The full list of 16 isn't public, but even these four work as a checklist. Or rather, the last one probably applies to me.

![Sumi has their session ledger spread open and is marking four places with a red pen. Next to each mark hangs a small tag showing a dollar amount.](/images/mcp-out-of-the-context-window/en/03-sixteen-antipatterns.webp)

## If you take away just one thing

**Count the spend that's already fixed before you type a prompt.**

I think Uber's biggest finding is that the room to cut wasn't inside the prompt but **before the prompt**. 50 to 70K of definitions for 100 tools, 100K tokens of system instructions and tool definitions preloaded, and the resend on every turn. "Write a good prompt" doesn't remove a single token from that.

Counting it in your own environment is easy. Open a session without doing anything and look at the input tokens of the first turn. That's the constant that's about to be multiplied across dozens of turns.

## Sources

- [Running a Software Factory Efficiently at Uber Scale](https://www.uber.com/us/en/blog/efficient-software-factory/), Uber Engineering, August 27, 2026
- [Full-text post by @UberEng](https://x.com/ubereng/status/2093444169037762840) (August 28, 2026). This is the text I read
- [Talk at AI Engineer 2026](https://youtu.be/17-YSUHo6Lk) (not watched)

Quotations are from the body text of the original. The exceptions are the alt text of the equation figure and the code-mode measurement table, which I checked later on the original page. **I haven't been able to read the other figures and tables (the four layers, the metrics list, the uReview Pareto chart), so I don't quote any numbers from them.** The two write-ups mentioned in the section "The figure for that equation has already been miscopied" deliberately aren't cited (when I published this, I couldn't judge which one was right). The analysis from the section "I think this is a story about design, not about how to use MCP" onward is my reading, not a claim made in the original.
