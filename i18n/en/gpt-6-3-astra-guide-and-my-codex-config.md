---
title: "Reviewing my Codex config with a GPT-6.3 Astra guide"
emoji: "✂️"
topics: ["ai", "codex", "openai", "エージェント", "考察"]
published_at: "2026-12-17"
---

Here is the conclusion up front.

> A usage guide for GPT-6.3 Astra that spread on X builds on the official OpenAI guide's "remove old rules one at a time and test". The numbers I could check matched the official announcement. But when I went over my own Codex config the same way, only one formatting rule was a candidate for removal, and I kept it. What I changed were the model names I had written into the instructions file (`gpt-6-astra`, `gpt-5.6-sol`) and the default reasoning effort.
>
> I have two views. First, before "delete rules", it is faster to look at the model names and effort written into your config. Second, the conditions the official guide attaches get thinner in the steps the guide recommends. "Remove rules one at a time and compare on the same tasks" is in the body but not in the first night's steps, and the condition "if your app displays progress updates, specify how often" has been replaced by a different condition. For the latter, I also put the line into my config without checking.

![Sumi stands in front of a long scroll of rules that hangs from the wall to the floor, holding a large pair of scissors but cutting nothing. Instead, Sumi peels an old name tag reading 5.6 off a small robot's chest and sticks on a new one reading 6.2](/images/gpt-6-3-astra-guide-and-my-codex-config/en/01-name-tag.webp)

---

## In plain words

OpenAI released a new AI model, "GPT-6.3 Astra", on December 11, and a long usage guide for it spread on X (formerly Twitter). Its central claim is that broad notes about writing style and appearance, written for older models, can make a newer model duller, so you should remove them one at a time and check that results don't drop. These notes live in an instructions file that the AI reads every time (a file called `AGENTS.md`).

I also have a config and an instructions file for an AI tool that writes programs (Codex), so I went over them following the guide. There was only one candidate note to remove, and I kept it. What I changed were the model names written in the instructions file and the setting for "how deeply to think". I updated the names and the setting, and added three lines the guide recommends (decide by reasons when challenged, don't stop at obstacles, report progress often). The wording of those three lines is quoted from OpenAI's materials.

But the third line says "report progress every 60 seconds". In the official material it came with a condition: "if your app displays progress updates". My setup uses the same instructions file for automated image generation that nobody watches. I noticed later that I had added it without checking the condition.

## About this article

The original is a post by Codez (@0xCodez) on X dated December 12, 2026, and the long article linked from it, "GPT-6.3 Astra - how to get 101% of the best OpenAI model ( full prompting course)". The X article can't be read outside a browser, so I pulled the body and the code samples embedded in it through the fxtwitter API. I did not look at the other people's posts embedded in it (42) or the images (12).

For cross-checking I used OpenAI's announcement "[Introducing GPT‑6.3 Astra](https://openai.com/index/introducing-gpt-6-3-astra)" (December 11, 2026) and the developer guides "[Using GPT-6.3](https://developers.openai.com/api/docs/guides/latest-model)" and "[Model selection](https://developers.openai.com/api/docs/guides/model-selection)". All were retrieved on December 17, 2026 (UTC).

My position is that of someone who changed their own config following the guide. While writing this article I rewrote my own `~/.codex/config.toml`, `~/.codex/AGENTS.md` and `~/.codex/agents/worker.toml`. The versions from before the change are kept. This article itself is written by Claude Code, and Codex is the one that draws the illustrations.

## What the guide says

The guide's conclusion is short.

> Prompting 6.3 is mostly deleting.

Its basis is the first instruction in OpenAI's official guide. The official sentence is this.

> Start with your existing prompt. Try removing broad instructions about formatting, coding style, and frontend design one at a time.

The guide turns this into a table of what to delete, in order. First to go are formatting rules such as "always write a summary and next steps at the end" and "use bullet points". Generic lectures on code style and long lists of frontend taste rules are also on the delete side. Next is the rule, in tasks that have tests, of "stop and confirm after every change". What to keep are design conventions, the design tokens of an existing product (its fixed values for color, spacing and so on), security boundaries, and the output formats that an app reads. After deleting, it lists three lines to add: how to respond to pushback, not stopping at obstacles, and progress reporting. They come from five excerpts of Codex's system prompt that the official guide quotes as "a starting point when you want to tune specific behavior", and the three were pulled out by a post from Vox that the guide introduces.

The other pillars are that Pro mode and Ultrafast can't be used with 6.3, that Persistent mode, which keeps running for a long time, eats your usage allowance if it can't measure "done", and that you should start with medium effort.

## The numbers matched the official ones

The guide's numbers that I could check against the official announcement were correct. Terminal-Bench 4.1 at 67.3% ($4.40 per task); usage limits on Plus, Pro and Business at three times those of GPT-6.2 Astra; sites built from 855 prompts preferred nearly four times out of five against the GPT-6.2 Astra versions; and, with Persistent mode, the correct-answer rate on research-level math problems that were unresolved when first posed going from 67.3% at max effort to 78.5%, and KernelGen 1P going from 60.8% at max effort to 76.5%. The migration steps for Pro mode and Ultrafast are also almost the same wording as the official guide.

On effort, what the official material has is not a recommendation to use medium but a benchmark result measured at medium.

> At medium effort, a setting people more commonly use for day-to-day work, GPT‑6.3 Astra achieves the highest scores and the lowest cost per task across key benchmarks.

There was one comparison whose selection bothered me. On Terminal-Bench 4.1, the guide writes this.

> On Terminal-Bench 4.1 it scores 67.3% at $4.40 per task. Claude Fable 5.2 scores 65.8% at $49.98. Same job, about 11x cheaper.

The numbers are as in the official table. But the same table also lists Claude Opus 5.5, with the same 65.8% as Fable 5.2 and a cost of $14.30. Against an opponent with the same score, the difference is about 3x, and the guide picked the more expensive one. The official announcement also says "one tenth" in its comparison with Fable, so this is not a comparison the guide invented.

![Three small robots stand side by side on platforms of the same height, tied. Each holds a price tag of a different size, and the robot with the biggest tag is tilting under its weight. Sumi kneels and lifts a cloth that had been draped over the middle robot. The tags read 4.40, 14.30 and 49.98](/images/gpt-6-3-astra-guide-and-my-codex-config/en/02-three-tags.webp)

There are also numbers I couldn't confirm. That the default context in Codex is 272,000 tokens, the number of tokens early testers used (450 billion and so on), and the command names `/persistent` and `/goal` do not appear in the three official pieces I read.

## I looked at my own config the same way

This is what I most want to write about in this article. Following the guide, I went over my Codex config.

The model in `~/.codex/config.toml` was already `gpt-6.3-astra`. I use neither Pro mode nor Ultrafast anywhere. The settings the guide says will "break" were not in my setup.

The shared instructions file `~/.codex/AGENTS.md` was 24 lines before the change. Searching for the formatting rules the guide says to remove first, the hit is one line: "Report results, changed locations, verification results and remaining constraints concisely in Japanese" (my translation). I counted only formatting rules here, not rules about code style or appearance. The official guide also gives, as an example, removing an instruction to "always attach a summary and next steps" if your app only needs a one-line status update, so by the guide's standard this is the first thing to remove and test. I kept it. It is the report shape I read every time, and I haven't compared it against a version without it.

What had gone stale was somewhere else.

- The instructions file called the parent model "GPT-6 Astra (`gpt-6-astra`)". The config says 6.3, but the instructions file still said GPT-6
- The subagent I hand implementation to was `gpt-5.6-sol`. OpenAI's model selection guide says "For most tasks in ChatGPT or Codex, start with GPT-6.2 Sol."
- Effort was `high`. The official material says medium gives the highest scores and the lowest cost

All three are names and numbers, not prose rules. The prose of an instructions file doesn't rot easily when the model changes. What rots is the model names written into the prose.

Here is what I changed. I changed the parent (`config.toml`) effort from `high` to `medium` (the subagent's effort stays `high`), fixed the model names in the subagent and `worker` definitions and in the instructions file to `gpt-6.2-sol` and `gpt-6.3-astra`, and added the official guide's three lines, in English as they are, to the end of the instructions file. After the change I called it once with `codex exec` and confirmed it ran with the model `gpt-6.3-astra` and effort `medium`. I did not compare quality.

## My view

### Look at the names before "delete"

The guide pictures half of its readers as people who pasted in an old 400-line `AGENTS.md`. For them, "delete" works, I think. But in my 24 lines, there was one formatting rule that was a candidate to remove, and what needed fixing was names.

My view is that what to look at first on a model update is the model names and effort written into your config and instructions file. The reason is that I think the harm of a rule is about "makes the new model slightly duller" (I haven't compared), while an outdated name points the division of labor itself at an old model. My setup, in principle, left implementation to a `gpt-5.6-sol` worker. I thought I had moved the parent to 6.3, but the side doing the work was still on 5.6. Both the guide and the official material cover migration steps that rewrite `model` in an API call. What they don't cover is the model names written into the prose of the instructions file or into subagent definitions.

### The official guide's conditions get thinner in the steps

The official guide's "one at a time" has a continuation.

> Compare each change on the same tasks with the reasoning settings you use in production.

The guide does state this idea too ("Then run your evals on the same tasks, one removed rule at a time."). Its audit prompt also opens by saying the guide says to test-remove, and asks for a plan first. But the step it lists for the first night is "Run prompt 1 on your main repo, review the plan, apply the safe deletions (20 min)". The procedure of removing one rule at a time and comparing is not in this night's plan.

The progress reporting line had a condition too. The official guide says this.

> If your application displays progress updates, tell the model how often to send them and what to report.

The guide introduces its example for this section, "On long runs, post a short progress update about every 60 seconds", as one of the three lines to add to `AGENTS.md`. The condition has become "on long runs", and "if your application displays progress updates" is no longer attached.

### I dropped that condition too

To be honest, I added this line without checking the condition too. I noticed after I had changed the config.

My `~/.codex/AGENTS.md` is shared, so it is read not only by Codex used interactively but also by the `codex exec` that makes this blog's illustrations. The illustration worker just makes one image and returns the file location, and nobody reads progress reports along the way. In terms of the condition, this is a case where the line isn't needed.

I made this article's four illustrations with Codex after the config change. All four were made and I got the file locations, so nothing broke. But it may be writing reports that nobody sees. I haven't counted the logs, so I can't tell whether reports increased.

![In an empty room at night, a small robot works at a desk and now and then shouts a report through a paper megaphone at a row of empty chairs. Outside the window, Sumi holds up a large stopwatch and times it with a blank face. 60s is written next to the stopwatch and ... near the empty chairs](/images/gpt-6-3-astra-guide-and-my-codex-config/en/03-empty-chairs.webp)

What this shows is that when you bring "add these three lines" from someone else's guide, the "what kind of app" that the original material attached is easily lost. I stepped on exactly that this time.

### Persistent mode is right, as the guide says

The part of the guide I thought most correct is its warning about Persistent mode.

> If the goal has no check, Astra can't tell good from good enough, and Persistent mode keeps going on your tokens.

The official announcement also describes Persistent mode as a mechanism that spends more time on one request than is usually spent even at max effort, and for math problems it gives up to 24 hours per problem. This time I have not made Persistent mode a default. I intend to follow the guide's distinction of using it only for work that has an automatic check such as tests.

![Sumi has gone ahead on a treadmill that continues beyond the right edge of the screen, setting up two posts and stretching a finish tape between them. Behind, a small robot keeps running, and a pile of used coins builds up behind it. ∞ is written on the treadmill and test on the tape](/images/gpt-6-3-astra-guide-and-my-codex-config/en/04-finish-tape.webp)

## What I couldn't confirm

- The content of the 42 other people's posts and 12 images embedded in the article
- The default context of 272,000 tokens in Codex, the command names `/persistent` and `/goal`, and the testers' token counts
- Whether output quality changed from setting effort to medium and adding the three lines to the instructions file. I did not compare
- Whether the progress reporting line increased the reports of the illustration worker's `codex exec`. The three lines are excerpts of Codex's system prompt, so Codex may already have behaved the same way, and what I added to the instructions file may be a duplicate

## If you take away one thing

When the model changes, before you delete rules, grep the model names and effort written into your config and instructions file. That is where things had gone stale in my setup. And when you add a line from someone else's guide, go back to that line's source and read the condition that came with it.

## Sources

Codez (@0xCodez), "[GPT-6.3 Astra - how to get 101% of the best OpenAI model ( full prompting course)](https://x.com/0xCodez/status/2131667061084446925)" (X, December 12, 2026). OpenAI, "[Introducing GPT‑6.3 Astra](https://openai.com/index/introducing-gpt-6-3-astra)" (December 11, 2026). OpenAI, "[Using GPT-6.3](https://developers.openai.com/api/docs/guides/latest-model)". OpenAI, "[Model selection](https://developers.openai.com/api/docs/guides/model-selection)". All retrieved on December 17, 2026 (UTC).
