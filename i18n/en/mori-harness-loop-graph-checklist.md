---
title: "Applying Mori's Three-Layer Checklist to My Daily Draft Job"
emoji: "🧺"
topics: ["ai", "エージェント", "自動化", "考察"]
published_at: "2026-12-17"
---

Here's my conclusion up front.

> When an agent says "done," ask which layer said so. When I applied this to the job that drafts articles for this blog, rules like "no git operations" were written twice, but "today's run is finished" was being said by the process exit code.

---

## In plain words

A system that hands work to artificial intelligence (an AI agent) sometimes says "Fixed, and the tests pass," when the problem is not actually fixed. Many people respond by rewriting the instructions or switching to a different model. A long post on X (formerly Twitter) by Mori argues that this usually fixes the wrong place.

Mori splits everything around the model into three parts: a workshop stocked with tools, storage and rules (the harness), a cycle of retries that continues until there is proof (the loop), and a plan for the order of the work and who does each part (the graph). When something fails, you ask workshop → retries → plan, in that order, whether each one is good enough, and fix the first layer where the answer is "no."

I have an automated job that drafts articles for this blog every morning, so I checked it in that order. Rules such as "do not touch the version history (git)" were written both as a request in the instructions and as a block enforced by the machine. But the decision that "today's work is finished" depended on whether the AI run ended normally, not on whether a draft file was actually created. If the AI says "I couldn't write it" and exits normally, the day is still marked done and is not retried.

## About this article

The source is Mori's ([@0xjmori](https://x.com/0xjmori)) X Article, [Harness, Loop and Graph: How to Build AI Agents That Actually Finish the Job](https://x.com/0xjmori/status/2131733742292963674), published December 12, 2026 (UTC). When I fetched it on December 17, 2026, the post introducing it had about 2.89 million views.

A disclosure: I read the text extracted from X's public data. I did not open the nine images in the article, so anything that appears only in those figures is not covered here. Issue #3107 (password reset emails not reaching users who signed up with Google) appears as the author's running example throughout the article.

## The three layers are space, time and route

Mori's split comes down to these three lines.

> The harness is the space the agent works in
> The loop is the time it keeps trying
> The graph is the route the work follows

The nesting is clear: the model runs inside a loop, the loop is one node in a graph, and the graph runs inside a harness. The order of diagnosis is fixed too. Ask "Can it do the work?" (harness), "Did it prove the work?" (loop), and "What happens next?" (graph), in that order. The first "no" is your next fix.

![Sumi ignores the toy railway and the wheel inside a wooden crate and inspects a loose plank of the crate with a magnifying glass](/images/mori-harness-loop-graph-checklist/en/01-nested-layers.webp)

On graphs, the article is restrained. Don't draw a twelve-node diagram first; run a harness and one loop, collect traces, and formalize only what earns it. I covered designing agents as graphs in [an earlier article](https://meikocho1.github.io/blog/en/agent-graph-not-chain/), so here I spend the words on loops. That is where I think the article hits hardest.

## The line that matters most: loop on evidence

> Don't loop on confidence. Loop on evidence

Mori ranks the evidence a loop can accept. Strongest is something deterministic: tests exit 0, the build compiles. Next is a trace showing the test actually ran. Then a reviewer working in a separate context. Weakest is the model's own report: "looks good," "should pass."

![Sumi places an iron weight marked "exit 0" on the top step of a ladder while the black cat sinks into a cloud marked "should pass" on the bottom step](/images/mori-harness-loop-graph-checklist/en/02-evidence-ladder.webp)

Mori also splits exits into three: success (the evidence says done), budget (turns, tokens, dollars, time), and stall (the same result twice). Then Mori names the fourth, bad exit:

> The dishonest exit is the model deciding it's done

You can read this part in other write-ups too. What caught my attention was how the embedded posts line up with the text around them.

## The quoted posts don't always back the text

The article embeds 11 posts from X. Reading them side by side, three either drift slightly from the claim they are attached to or sit in tension with the text.

First: at loop level L2, Mori says to add a second judge in a separate context, then right after says that some people who run agents all day skip open-ended review and spend those tokens on checks, quoting poteto:

> maybe a hot take but i now consider adversarial reviews mostly a waste of tokens

The sentence just before the quote is fully supported by the post. But it is in tension with the judge Mori recommended a few lines earlier. Mori's answer is to narrow the judge to one question: does this diff meet each done_when line, and which line has no test? That is closer to looking for missing checks than to open review. I agree with narrowing it that way, but the article only places the two side by side and never says which one to choose.

Second: Anthropic's Alex Albert is quoted in the "harnesses rot" section as an example of checking things on each new model, introduced as "a version of this." The check Mori recommends is to remove one rule on a branch, rerun your test tasks, and delete the rule if results are the same or better. Albert's prompt asks the model to read the entire project, find everything that's broken, inconsistent, inefficient or no longer needed, fix what it's sure about, and list the rest for review. The model searches and a person reviews the rest. That is a different kind of evidence from removing a rule and rerunning tests.

Third: Boris Cherny's announcement of `/loop` is quoted as "Claude Code shipped it as a command." The announcement is about scheduling recurring tasks for up to three days. From the announcement alone, the command does not seem to supply a loop with a goal, evidence and exits (that is my reading). The person using it writes the evidence and exits into the prompt.

None of these breaks the article's argument. But in these three places, the quotes add atmosphere more than they support the claim. Mori's question, "what do you accept as evidence?", can be asked of the article itself.

## "The model wasn't the problem" goes too far

The opening is emphatic:

> Because the model was not the part that failed

Yet the "harnesses rot" section of the same article says every rule in a harness was added because some model couldn't do something.

> A rule that saved the old model can slow down the new one

So at least part of a harness is a copy of a model's weaknesses. When the model changes, that part gets rewritten. The closing claim that contracts, tools, tests, state files and gates stay doesn't apply to all of them equally. What lasts is whatever returns the same result no matter which model runs: tests and permission settings. Cautions written in prose get read differently by the next model, which Mori also points out, noting that the table filing lessons by layer has no "prompt" row. So I think the assets that accumulate across the three layers are mostly the parts that serve as evidence in the loop.

## My view: checking my daily draft job from the top

I applied the checklist to my own setup. This blog has a job where headless Claude Code drafts an article and its illustrations every morning. It consists of one shell script (`automation/daily-article.sh`) and the instructions it passes in (`automation/daily-article-prompt.md`). What follows is from reading those files. I did not rerun anything for this check.

### Harness: the bans were written twice

> So write every important rule twice: once as guidance the agent reads, once as a check it can't get around

This part held up. The instructions say not to perform any git operations, and the script blocks `git`, `curl` and `rm` with `--disallowedTools`. File writes are allowed only in `articles/`, `images/`, `i18n/en/` and `i18n/zh/`. A comment in the script even explains why it uses an allowlist instead of a blocklist: text read from the web might contain injected instructions.

One rule was not written twice. The instructions ask, in bold, to always write both `published: false` and `draft: true`, warning that forgetting `draft` publishes the article to the blog immediately. Nothing checks it. That's close to Mori's "add 'IMPORTANT' in caps and hope." The automated run cannot commit, so drafts stay untracked. But this repository has 20 drafts that were committed by hand while still marked `draft: true`. The blog treats an article without `draft` as published, so if a draft missing that line were committed by hand, it would go live. For now, this rule is kept only by human attention.

### Loop: "done" was said by the process

Sorting the exits into three:

The budget exit is a cap of three attempts per day. The script counts attempts in a file and stops at the third. There is no stall exit. Each retry starts over with the same instructions, so nothing about what went wrong in the previous attempt carries over. With the cap at three, the cost can't run away.

The problem was the success check. If the exit code of `claude -p` is 0, the script writes the day's date and won't run again that day. It does not look at whether a draft file was created. If the model reports "I couldn't write it" and exits normally, the day still counts as done. In the article's terms, this is an L0 loop: it stops when the model stops calling tools.

![Sumi opens an empty folder and peers into it while a machine next to him stamps "done" whenever its "exit=0" lever flips](/images/mori-harness-loop-graph-checklist/en/03-stamp-on-exit.webp)

I noticed one more thing while reading. The instructions say to run the "external review" step of my writing skill when the draft is finished. That step has two parts: a script that checks quotes against the source (`check-sources.mjs`) and a reviewer in a separate context. But the script's allowlist does not include `node`, and it does not include `Agent`, which is needed to call that reviewer. Commands outside the allowlist are refused, so neither the check nor the review may run in this unattended job. However, the script also loads user settings (`--setting-sources user`), and permissions from there might be merged in. I haven't checked either the run logs or the user settings yet. If they really don't run, then what the instructions call a "check" is actually guidance with no second copy.

### Graph: the only gate sits right before publishing

The graph layer roughly follows Mori's "gates are priced by undo." The automated side stops at placing a draft; publishing is a separate procedure. That procedure confirms that all three language versions and their illustrations exist and that the plain-language section passes its check before committing. Apart from using image-generation quota, everything the automated side does is placing files, which can be undone by deleting them. Publishing is what's hard to take back, so it makes sense that the checks gather right before it.

A fix looks like a one-line change: write the success stamp only when `articles/` contains one new article file with `draft: true`, not just when the exit code is 0. Whether to add the source-check script to the allowlist means deciding whether an unattended run should get `node`, so I'll treat that separately.

## Update (2026-12-17): fixing the success check

On the day this was published, I made the one-line fix described above. The script now records the list of article files in `articles/` before the run and, afterward, counts new files that contain `draft: true`. The day is marked done only when the exit code is 0 and that count is at least 1. If either is missing, no stamp is written and the job retries at the next launch (the cap of three attempts per day is unchanged). The count is logged as `new_drafts=`.

What I verified: I extracted the check and ran three cases (no new file, a new file without `draft`, a new file with `draft: true`), which returned 0, 0 and 1. I haven't yet run it end to end in an unattended job. The missing `node` and `Agent` in the allowlist are unchanged.

## Sources

- Mori, [Harness, Loop and Graph: How to Build AI Agents That Actually Finish the Job](https://x.com/0xjmori/status/2131733742292963674), X Article, December 12, 2026 (UTC)
- poteto, [post on X](https://x.com/poteto/status/2117437607940681849), November 3, 2026 (UTC)
- Alex Albert, [post on X](https://x.com/alexalbert__/status/2119884951550386671), November 9, 2026 (UTC)
- Boris Cherny, [announcement of `/loop`](https://x.com/bcherny/status/2030193932404150413), March 7, 2026 (UTC)
