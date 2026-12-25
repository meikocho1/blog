---
title: "Sorting pstack's commands by situation"
emoji: "🗂️"
topics: ["ai", "claudecode", "エージェント", "スキル"]
published_at: "2026-12-07"
---

When I wrote "[Reading the pstack manual against its README](/articles/pstack-what-it-is)" on December 1, I had not read the SKILL.md of each skill. This time I did. The goal was a list of pstack's commands that I can look things up in, in Japanese.

The README has a table of 36 commands. Right above that table, it says this about `/poteto-mode`, the entry-point command.

> runs most of these for you when a step needs them (`why`, `architect`, `arena`, `swarm`, `interrogate`, `unslop`, `no-comments`, `technical-writing`, `tdd`, and the principles). the table below is for when you want one directly

Here is the conclusion first.

> Of the 36 commands, 13 are ones `/poteto-mode` calls directly in the middle of a task. The other 23 are mostly the ones you remember and type yourself, and those are easy to look up once they are sorted by situation. The README table has no column for this difference, so I added one. Only one command, `/setup-pstack`, is loaded by the AI on its own from the user's words.

---

## In plain words

pstack is a toolbox that bundles ways of working for when you have an AI write programs. It was made by poteto, an engineer at a company called Cursor. You use the tools through short call words that start with `/` (commands). There are 36 of them by my count.

You do not need to memorize all 36. Thirteen of them are used by `/poteto-mode` itself (the entry-point command, a word you put at the start of a task you want done carefully) when it needs them along the way. The other 23 are mostly the ones a person remembers and types. pstack's own table of commands lists both kinds in one column without telling them apart.

In this article I split the 36 into "the ones `/poteto-mode` uses" and "the ones a person types", and sorted them by the situation you use them in. The Japanese edition also translates every description. According to pstack's documents, there is only one command whose instruction sheet the AI opens and uses on its own, prompted by the wording of a person's request: the one for the first setup. The rest are used when a person types the name, or when `/poteto-mode` opens them along the way. So you need a table where you can look up names and when to use them.

## About this article

What I read is pstack in the `cursor/plugins` repository. The version is v0.15.51, at the head of main as fetched on December 7, 2026 (commit dc596cc). There are 60 skills. Twenty-four of them are principles whose names start with `principle-`, and the other 36 are the commands in the README table.

I read these in full: the README, the SKILL.md of `/poteto-mode` and `/poteto-help`, pages 2 and 10 of the guide, and the mapping document for Claude Code (the repository calls it the adapter). For the 60 SKILL.md files, I read the settings block at the top (the frontmatter) of every one, and only searched the bodies for words. For the 22 playbooks (step lists for each type of work), I only picked out the lines where a skill name appears. I did not read them through. I did not read the other 8 pages of the guide.

pstack is now installed in my Claude Code (the December 1 article said it was not). I have not checked which version is installed. I also did not run any command for this article. What follows is what I got from reading and counting the documents and files. The counts are mine, and I say how I counted each time.

Command names are written in their Cursor form (`/how`). In Claude Code they take a `pstack:` prefix and become `/pstack:how`.

The Japanese edition of this article translates each description. In this English edition, the table cells are the README's own words, copied as they are.

## 13 of the 36 are called by /poteto-mode

The README's parenthesis names 9 commands. The SKILL.md of `/poteto-mode` has a list of "in this case, this skill" pairs.

> Code → name the data shape first. Across a function boundary → **architect**. Fan-out → **swarm**. Bakeoff → **arena**. Contested design → **interrogate**.

The same list has names that are not in the README's parenthesis. A number you measured goes to `benchmark-checklist`. Long or unattended work goes to `show-me-your-work`. It also says that a task no playbook fits routes to `figure-it-out`. Among the 22 playbooks, Bug fix calls `why` and `tdd`, and Autopilot-full calls `ketchup` for its reply.

Collecting the names from both the SKILL.md and the playbooks gave me 13. That is the README's 9 plus 4 more: `benchmark-checklist`, `show-me-your-work`, `figure-it-out`, and `ketchup`.

| Command | README: use it when | Where `/poteto-mode` calls it |
| --- | --- | --- |
| `/architect` | you're about to write code that crosses a function boundary and want the caller's usage, types, and module shape settled first. | Across a function boundary |
| `/arena` | you want N parallel attempts at the same thing, then to grab the best parts of each. | Bakeoff |
| `/swarm` | you want N parallel workers across different slices or races, then one aggregated report. | Fan-out |
| `/interrogate` | you have a diff and want different models to try to break it, keeping only findings a run proves. | Contested design |
| `/unslop` | you're cleaning up writing. removes AI tells. | Prose, your reply included |
| `/technical-writing` | layered doc standard (Diátaxis + Google developer style + STE + Global English) for docs, RFCs, readmes, PR descriptions, commit messages. | Docs, PR descriptions, commit messages |
| `/no-comments` | strip comments before review; spawns Comment Sicko, fixes accepted findings, offers encodings for claimed constraints. | Before review |
| `/benchmark-checklist` | you ran a benchmark or measured a speedup or regression. vets the number (limiter, tuning, errors, repeat runs, end-to-end relevance) before you report or act on it. | A number you measured |
| `/show-me-your-work` | you want a reviewable decision trail. logs decisions to a tsv you can commit. | Long or unattended work |
| `/figure-it-out` | no bundled playbook fits. designs a rigorous, auditable playbook for the task. | Large, cross-cutting, or unattended work, or a task no playbook fits |
| `/why` | you want to know why something was built this way. answers from the record, not the code: the commits and pr discussions that introduced it and each later change, and other sources when that trail is thin. cites what the authors wrote, marks its own inferences, and says what the record does not answer. | Bug fix, for regression history. Investigation, for motivation questions |
| `/tdd` | you're fixing a bug and there's a cheap local test path. write the failing test first, then the fix. | Bug fix, when the bug has a cheap local test path |
| `/ketchup` | you want what changed in this chat since your last message, in plain words and small visuals, with every item waiting on you listed and decidable from the reply alone, even when that makes the reply long. | The reply of Autopilot-full |

The third column is what I collected from the SKILL.md and playbooks of `/poteto-mode`. The README table does not have this column.

You can also type these 13 directly. The README gives examples such as `/interrogate review this pr.` But page 10 of the guide lists enumerating skills in a `/poteto-mode` prompt as the first pitfall.

> "use /architect then /arena then /interrogate" reorders steps the playbook already sequences. State the goal and constraints. Name a skill only to override a default.

All three in that example are on the side of the 13.

![Sumi stands by a table with a stack of cards marked "36" in red. An orange arrow goes from the stack to a box marked "13", and a blue arrow goes to the "23" next to Sumi's hands. A small potato-shaped robot is taking cards out of the box by itself. Sumi holds his cards like a fan and pulls one out with his own hand](/images/pstack-commands-in-japanese/en/01-two-trays.webp)

## The 23 you type are looked up by situation

The other 23 do not appear as a call target in the SKILL.md of `/poteto-mode` or in its playbooks (only `/setup-pstack` is named there, as the command that writes the settings). If you want one, you basically type it.

But what I counted is only what the SKILL.md and playbooks of `/poteto-mode` name directly. A skill that gets called can go on to use another skill. `/interrogate` uses `in-your-own-words` to restate the intent, and `/teach` runs how and why. The type-system-discipline principle points to `typescript-best-practices` for TypeScript syntax. I did not trace beyond that.

The README table puts all 36 in one column, so I regrouped them by situation. The grouping is mine. The descriptions are the README's "use it when" column.

### Entry and setup

| Command | README: use it when |
| --- | --- |
| `/poteto-mode` | default entry point for any non-trivial task. |
| `/poteto-help` | you're new to pstack, or unsure which skill, playbook, or principle fits. finds out what you're trying to do, answers that part, and hands you a prompt to type. runs only when you type `/poteto-help`. |
| `/setup-pstack` | you want to pick which models pstack uses per role. detects your models and writes a config rule. |

### Getting the words of the request right before you ask

| Command | README: use it when |
| --- | --- |
| `/in-your-own-words` | you want the agent to play back your goal and the problem before it starts. runs only when you type `/in-your-own-words`. |
| `/sharpen` | you want a prompt made deeper, not bigger, before you send it: what a top professional would do that you didn't ask for, the raw material they'd start from, their methods and tools, and an outside check that the result is right. hands back the rewritten prompt, which asks the agent to prototype any choice an experiment can settle and leaves product and preference choices to you. doesn't do the task. runs only when you type `/sharpen`. |
| `/reframe` | you can't name what you're building, so you can't ask an agent for it clearly. starts from your files and your own words. if they could describe more than one problem, it lists the two or three it could be, with the sign that tells each apart, and picks the likeliest. then it gives 8 to 12 expert terms ranked by how much they'd change what you build, each tied to the part of your description it names and to a real project whose link it checked. borrows terms from 2 or 3 neighboring fields that solved the same problem under other names, says where each analogy breaks, then rewrites your description with the new words. runs only when you type `/reframe`. |

### Understanding code

| Command | README: use it when |
| --- | --- |
| `/how` | you want a walkthrough of how a subsystem works. |
| `/teach` | you want to actually understand a change or subsystem, not just have it summarized. runs how + why and weaves one plain explanation, built up diagram by diagram. |

`/why`, which asks for reasons, is on the side of the 13, but the README also has an example of typing it alone (`/why is this feature flag not on yet?`).

### Catching up on work you were away from

| Command | README: use it when |
| --- | --- |
| `/recall` | you're starting or resuming work and want your recent context on a topic rebuilt from your own chat history and the shared record, handed back as a tight current-state brief. |
| `/ketchup-video` | you want the `/ketchup` catch-up as a short subtitled video of slides, with the calls waiting on you as text under it. |
| `/bro` | you want the last message restated in plain human language, no jargon. |

### Inspecting a change

| Command | README: use it when |
| --- | --- |
| `/blast-radius` | you have a small-looking change and want to know what else it could break, with the one fact it's safe because of proven by running code, not asserted. |
| `/typescript-best-practices` | you're reading or editing typescript. grounds the type-system-discipline principle in syntax. |

### Building and keeping verification

| Command | README: use it when |
| --- | --- |
| `/create-verification-skill` | your project has no scripted way to prove app behavior. generates a project-local verify skill with a feature map, for any language or platform. |
| `/maintain-verification-skill` | your verify skill's feature map has drifted from the app. source wave + one live pass, at most one PR of proven corrections. |
| `/create-formal-verification-skill` | tests can't reach the case that breaks a race, retry, state machine, parser, or unsafe code. verifies one property with the tool that fits and generates a project-local skill to recheck it on every change. |
| `/maintain-formal-verification-skill` | code your formal verification covers has changed since it was last checked. updates the model, harness, or properties to match the code, reruns, and says whether each failure is drift in the verification or a bug in the code. |
| `/statechart` | someone who owns the behavior or proof needs to see it, not read a spec. checks a tla+ model or a lean 4 proof, draws it as mermaid, marks each rule break or unproven gap, and gives the shortest path to each one. |

According to the SKILL.md of `/poteto-help`, `/setup-pstack` offers once each, at its end, to generate the two "create" ones, unless the project already has one.

### Growing your own

| Command | README: use it when |
| --- | --- |
| `/automate-me` | you want your own `-mode` skill, drafted from how you've actually worked. |
| `/reflect` | a long task landed and you want the recipe captured as a skill edit. |
| `/correct` | you keep correcting agents for the same mistakes. mines history for mistake classes, fixes each at the highest level that works (architecture, then types, lint, and ci, then tests, with docs last), and keeps a table pairing each rule with what enforces it. |
| `/no-prose` | you want to cut agent-facing markdown bloat. inventories docs, rules, and skills, replaces enforceable claims with code, types, lints, or tests, deletes dead prose, and drops surviving text that fails blinded ablation. |

### Everything else

| Command | README: use it when |
| --- | --- |
| `/make-bot-ui` | you want a page or dashboard whose buttons wake a Grok Bot over a webhook, including the sender-key handoff and Tailscale. |

## Six close calls

The SKILL.md of `/poteto-help` collects six sets of commands with similar names or neighboring roles under "Close calls".

- `/how` explains what the code does. `/why` explains the reasons. `/teach` runs one or both and explains the result plainly.
- `/arena` gives every worker the same brief and merges the best parts. `/swarm` splits work into slices or a race and returns one report.
- `/interrogate` reviews the diff. `/blast-radius` looks for breakage outside the diff and proves the one fact that makes the change safe.
- `/recall` rebuilds context across recent chats. `/ketchup` covers only this chat since the user's last message. Resuming one specific chat or branch is the Session pickup playbook.
- `/figure-it-out` designs one rigorous run. The Autonomous run playbook drives one task to a finish condition.
- `/correct` starts from recurring agent mistakes and encodes fixes. `/no-prose` audits existing docs, rules, and skills top-down and deletes prose that fails blinded ablation.

![Sumi stands with his back to us between two doors of the same shape, holding the left handle while reaching for the right door too. Above the left door is "/how" in blue, with gears and a belt mechanism inside. Above the right door is "/why" in orange, with a calendar and piled-up papers inside. The black cat at his feet looks at the right door](/images/pstack-commands-in-japanese/en/02-how-or-why.webp)

## Playbooks have no command

The 22 playbooks are not skills. This is how the SKILL.md of `/poteto-help` puts it.

> Playbooks are step lists inside `/poteto-mode`, not skills, so they have no slash command.

If you describe the task after `/poteto-mode`, the matching one is picked. The same document also lists phrases that name one directly.

| Phrase | Playbook it runs |
| --- | --- |
| "babysit this pr", "check on pr 123" | Babysit |
| "land the stack" | Shipping |
| "take over this branch" | Session pickup |
| "pause safely" | Pause safely |
| "full autopilot on this queue" | Autopilot-full |
| "autopilot, don't merge" | Autopilot-stack |
| "run the eval playbook" | Eval |

Babysit drives the PR to merge-ready and stops there. It does not merge unless you ask to merge, land, or ship. The same document also warns that without `/poteto-mode`, saying "babysit this pr" can start Cursor's own skill for the same job. I have not tried whether saying the same thing in Japanese picks the same playbook, so I do not know.

The list of 22 is the README's table.

| Playbook | README: for |
| --- | --- |
| investigation | a read-only question. how does x work, why was y built this way, are we sure. |
| bug fix | reproduce a defect, root-cause it, and fix with runtime evidence. |
| perf | trace a measured slowness and improve it against a baseline. |
| hillclimb | sustained, scientific improvement of one metric against a target, looping hypotheses with before/after measurement and one commit per accepted win. |
| runtime forensics | diagnose a live symptom (leak, idle-cpu spin, glitch) from instrumentation. |
| trace forensics | diagnose a captured profiling artifact (cpuprofile, trace, spindump, heap snapshot). |
| feature | new or changed behavior, built from a named data shape. |
| refactoring | a behavior-preserving change to structure or shape. |
| prototype | a throwaway sketch to make a design or behavioral decision cheaply, or to settle an empirical fork by observing it. |
| visual parity | pixel-exact ui equivalence between two implementations. |
| authoring a skill | writing or editing a SKILL.md. |
| eval | test how a skill or prompt change affects agent behavior, blinded. |
| babysit | drive a pr or a stack to merge-ready: conflicts, review threads, ci. |
| shipping | independently verify a green stack, then land the contiguous verified run bottom-up through github by default or origin when available. |
| autonomous run | drive a long task to completion without stopping. |
| autopilot-full | run independent prs to merged with one owner per pr. a swarm verifies each code-ready head, and every later change to the patch gets a fresh check. |
| autopilot-stack | autopilot-full without the merge. build and verify prs for the operator to review and land, stacking a pr only on a pr it builds on. |
| session pickup | resume or take over a prior agent's in-flight work. |
| pause safely | suspend in-flight work cleanly so it can be resumed later. |
| multi-phase plan | work that spans phases or stacked PRs. |
| worktree cleanup | reclaim disk by pruning merged or abandoned worktrees and stale ios simulators, safety-gated. |
| opening a pr | open a ready pr from small ordered commits with a conventional commits title and a briefing-style body. invoked at the end of every other playbook. |

## Principles are called by name, not typed

Each of the 24 principles also has its own SKILL.md, and typing something like `/principle-prove-it-works` loads one. But the SKILL.md of `/poteto-help` says the user rarely invokes a principle directly and steers with the names instead. Its example is "apply prove it works. show me the real output."

To say a name, you have to know the name. Here are the 24 from the README table. The groups are the README's too.

| Principle | Group | README: rule |
| --- | --- | --- |
| laziness-protocol | core | Bias toward deletion and the smallest change that solves the problem. |
| foundational-thinking | core | Apply before writing logic: choosing core types and data structures, sequencing scaffold-vs-feature work, asking what concurrent actors share. Get the data structures right so downstream code becomes obvious. |
| redesign-from-first-principles | core | Redesign as if the requirement had been a foundational assumption from day one, instead of bolting it on. |
| attack-the-premise | core | Apply when two or more fixes that share one premise have failed the same gate. Write the premise down and test it directly before you write another fix that assumes it. |
| subtract-before-you-add | core | Remove dead weight, redundant validators, and stub references first, then build on the simpler base. |
| minimize-reader-load | core | Count layers between question and answer, and hidden state in the reader's head; collapse one-caller wrappers and shrink mutable scope. |
| outcome-oriented-execution | core | Apply during planned rewrites and migrations with explicit phase boundaries. Converge on the target architecture; don't preserve smooth intermediate states with throwaway compatibility code. |
| experience-first | core | Choose user delight over implementation convenience; ship fewer polished features over more rough ones. |
| exhaust-the-design-space | core | Build 2-3 competing prototypes and compare side by side before committing. |
| build-the-lever | core | Apply to any non-trivial work, not just bulk work: edits, migrations, analyses, checks. Build the tool that does it or proves it (codemod, script, generator, or a skill your subagents follow) instead of working by hand. The tool is the artifact a reviewer can rerun. |
| model-the-domain | architecture | Encode the domain in a structure instead of scattered conditionals. |
| boundary-discipline | architecture | Concentrate guards at system boundaries (CLI, config, network, external APIs); trust internal types and keep business logic in pure functions. |
| type-system-discipline | architecture | Make illegal states unrepresentable, brand semantic primitives, parse external data at boundaries, exhaust variants, derive from authoritative schemas. |
| make-operations-idempotent | architecture | Converge to the same end state regardless of partial prior runs. |
| migrate-callers-then-delete-legacy-apis | architecture | Migrate callers and delete the old API in the same wave instead of preserving compatibility layers. |
| separate-before-serializing-shared-state | architecture | Eliminate the sharing first; serialize structurally only when one shared writer is a real invariant. |
| prove-it-works | verification | Apply after completing a task, before declaring done. Verify against the real artifact (run the feature, read the actual value, inspect the diff), not a proxy, self-report, or 'it compiles.'. |
| fix-root-causes | verification | Trace each symptom back to the first place the system went wrong and fix it there. A guard is a fix only when the state it handles is legitimate. |
| sequence-verifiable-units | verification | Apply to multi-step work (sweeps, migrations, runs of similar edits) and to how you stack commits and PRs. Break work into small units that each end in a verifiable state, check each before the next, and order delivery so the sequence proves itself to a reviewer. |
| test-behavior-not-implementation | verification | Apply when you write, change, or keep a test. Assert what the code's users can observe, so the test fails when that behavior breaks and keeps passing when only the internals change. |
| explain-the-number | verification | Apply before you trust, report, or act on a number you measured: a speedup, a regression, a throughput, a latency, or an eval result. Find what limits it, and rule out that it measured something other than the work you think. |
| guard-the-context-window | delegation | Route bulk to subagents; keep summaries in the main thread, not raw payloads. |
| never-block-on-the-human | delegation | Proceed, present the result, let the human course-correct after the fact; reserve confirmation for irreversible actions. |
| encode-lessons-in-structure | meta | Encode the rule as a lint, metadata flag, runtime check, or script instead of more text. |

## Only one loads from the words of a request

Counting the settings blocks of the 60 SKILL.md files, 59 have `disable-model-invocation: true` (a setting that stops the AI from starting the skill). Only `setup-pstack` does not. The SKILL.md of `/poteto-help` says the same thing.

> Installing changes nothing until the user invokes a skill. Only `/setup-pstack` loads from the user's words.

Elsewhere in the same document, it says the other skills load when the user types them or when `/poteto-mode` runs them, and that `/poteto-mode` does not run every skill.

I had Claude Code help draft this article. In the list of skills handed to the AI in that session, the only pstack entry was the single line `pstack:setup-pstack` (this is the AI's own report). The other 59 are not in the list.

There is one thing I could not check. The settings block of `typescript-best-practices` has `paths` (the files it targets: `.ts` and `.tsx`) in addition to `disable-model-invocation: true`. I do not know how that behaves when a TypeScript file is touched.

So how does `/poteto-mode` call the 13? The mapping document for Claude Code gives the step for running another pstack skill as "Read that SKILL.md and follow it", and adds the reason.

> The `Skill` tool refuses most pstack skills.

The order is this: the entry document is loaded only when a person types `/pstack:poteto-mode`, and then the other skills' files are read one after another on that document's instructions.

What Claude Code installs is the generated tree at `harness/pstack/claude-code/` in the repository (the marketplace definition points there). Comparing it file by file with the original `pstack/skills/`, 22 of the 36 commands had one line added that says to read the mapping document first, and 14 had not changed by a single character. The 14 unchanged ones are `benchmark-checklist`, `blast-radius`, `bro`, `correct`, `in-your-own-words`, `ketchup`, `ketchup-video`, `reframe`, `sharpen`, `statechart`, `tdd`, `typescript-best-practices`, `unslop`, and `why`.

The generator script adds this line to a skill that contains a word such as a Cursor tool name, model name, or path, or that names another pstack skill. So the 14 are the skills that contain none of the Cursor-specific words the script tracks. That does not let me say they work as they are in Claude Code. `/statechart`, for example, checks a TLA+ model or a Lean 4 proof, so it should need those tools separately.

The mapping document also says how features that only Cursor has are handled. A step that uses Cursor Automations is skipped with a one-line note in the reply. Bugbot comments are treated as ordinary review threads. The `environment: "cloud"` field used when spawning a subagent is mapped to isolation in a worktree (a separate working folder cut out for the job). A step that needs the cloud agent itself (its dashboard status, or its own machine) is skipped. Searching the skill folders with the same search terms the generator script uses, the hits were `/make-bot-ui` (its webhook target is a Cursor Automations URL), three playbooks (Bugbot in Babysit, Cursor cloud agents in Shipping and Autopilot-full), the reference document of `/poteto-mode` on how to handle Bugbot findings, and `/poteto-help`, which mentions them as explanation. `/swarm` tells the agent to spawn workers with `environment: "cloud"`, so it is on the side that gets mapped to a worktree.

Models are mapped too. According to the README, the default review panel has three seats: Fable 5.2, Opus 5.5, and Gemini 4 Neon. The mapping document turns the Gemini seat into "omit the model", which means it runs on the session model. In my `~/.claude/rules/pstack-models.md` too, the third seat of `arena runners` and `interrogate reviewers` was `inherit-parent` (take over the parent's model). The README describes `/interrogate` as having "different models try to break it", but if the session model is an Anthropic one, all three seats in Claude Code are Anthropic models.

![A clear dome sits over a table of many push buttons, with "59" written on it in red. Sumi puts his arm through a round hole in the dome and presses one of the buttons inside. Outside the dome there is just one uncovered button, with a blue "1" next to it. A small robot is pointing at that button](/images/pstack-commands-in-japanese/en/03-one-open-button.webp)

## My take

I think the README table is hard to look things up in because it is missing a column, more than because it is in English.

The table has 36 rows of the same weight. If you read the parenthesis you learn that `/poteto-mode` "runs most of these", but you cannot tell from a row whether it is one of them. The 9 in the parenthesis are not all of them either. Reading as far as the SKILL.md, it was 13. Maybe the parenthesis only gives examples. Even so, a person who is handed only a translation of the table will read all 36 as "things I pick and type". From there, they could easily list the 13 names in a `/poteto-mode` prompt and walk into the first pitfall in the guide.

So when I put it into Japanese, I added the "who calls it" column before I worked on the translation. In practice, the table of 13 is "the list of names you do not need to write when you ask `/poteto-mode`".

One more thing. The reader of pstack's descriptions is a person, not the AI.

With an ordinary skill, the AI reads the description and decides for itself whether to use it. pstack turns that off for 59 of them. The description of `architect` has trigger phrases and a use case in it, "Use for /architect, 'architect this', 'design this', or non-trivial work where jumping to code would lock in the wrong shape.", but at least in my Claude Code session, the AI does not receive that description in its list. Saying "design this" alone should not load architect (inside `/poteto-mode`, it is called where code crosses a function boundary). The ones who read the descriptions are a person who opens the `/` menu, and `/poteto-help`, whose job is to point the way.

This matters to someone who uses it in Japanese. If the AI read the descriptions and picked skills up, it would match a Japanese request against the English descriptions for you. In pstack, a command whose name you do not know tends to stay unused. If you ask `/poteto-help` in Japanese, it may give you the matching name. I have not tried that. Even so, you cannot type `/poteto-help` unless you know that one name. I think a translated list is worth more here than for an ordinary plugin. That is why I wrote this article.

I support this design. "Installing changes nothing" is a promise that 36 skills will not cut in on their own. In exchange, the user has to carry the map.

Last, a follow-up to the previous article. `/setup-pstack`, the only command that can load from the user's words, writes `~/.claude/rules/pstack-models.md` in Claude Code. According to the mapping document, Claude Code loads every `.md` in that folder into each new session. My environment has this file, and it has the line `feature, refactoring: opus xhigh`. My own rule, on the other hand, says "when you want to raise Opus above high, try Fable 5.2 at high before going to xhigh". In the December 1 article I wrote that if you install pstack whole, these two policies end up side by side in the same environment. That is what happened, and both were loaded in the session that helped with this article. My current rules say that pstack roles are an exception and follow `pstack-models.md`, so which one takes priority is settled.

## If you take away just one thing

When you ask `/poteto-mode`, do not list the 13 names. Name one only when you want to override a default. For the 23, look the name up in the situation tables and type it yourself. If the name does not come to you, ask `/poteto-help`.

Sources: poteto, "[pstack](https://github.com/cursor/plugins/tree/main/pstack)" (cursor/plugins, v0.15.51, commit dc596cc, MIT license): the README, `skills/poteto-mode/SKILL.md`, `skills/poteto-help/SKILL.md`, pages 02 and 10 of `docs/guide/`, `docs/harness/claude-code.md`, and `scripts/generate-pstack-harness-trees.mjs` at the repository root. I did not read the bodies of the other SKILL.md files or the playbooks through. I did not run any command.
