---
title: "Reading the pstack manual against its README"
emoji: "🥔"
topics: ["ai", "claudecode", "エージェント", "考察"]
published_at: "2026-12-01"
---

There is a Chinese-language site called "pstack 原理与实践手册" (the pstack Principles and Practice Manual). It is a one-page manual for pstack v0.15.48. It opens like this.

> pstack 的核心目标不是让 AI 一次写出更多代码，而是先把单个代理的思考深度、隔离边界和验证门禁做扎实，再把工作拆成可并行的安全单元。
>
> (The core goal of pstack is not to have AI write more code at once. It is to first solidify a single agent's depth of thinking, its isolation boundaries and its verification gates, and then split the work into safe units that can run in parallel.)

pstack itself is not by the author of this site. It is published by poteto in Cursor's collection of plugins. In this article I put the manual site next to the original repository's README, summarize what pstack is, and compare it with my own rules.

Here's the conclusion up front.

> Many of pstack's principles overlap with the rules I have Claude Code read, and on how to use models it points the opposite way. So what I want to copy is less the wording of the principles than two structures: a default entry point that routes work into a work pattern, and giving principles names so they can be called by name.

---

## In plain words

When people have AI write a program, they tend to spell out "how to proceed" in detail every time, in the instruction text given to the AI (the prompt). pstack is a toolbox that bundles that way of proceeding in advance. It was made by poteto, an engineer at Cursor, a company that builds tools for writing programs with AI.

The user sets up once, at the start, which AI to use. After that, whenever a task needs care, they write a one-line call, `/poteto-mode`, followed by what they want done and "what counts as passing". The AI then picks the fitting one from 22 work patterns, such as fixing a program's defects (bug fixing), a new feature, or a speed improvement, and proceeds by that procedure. At the start of the work it reads a list of 24 rules and uses the ones that suit the situation, according to the documentation (I have not run it). The Chinese site is a manual written by another person (qiwihui) on how to use this toolbox.

In this article I compared those 24 rules with the rules I have my own AI read. My conclusion is that I should not add the rules that overlap, and should copy only the structure that routes work into a work pattern.

## About this article

What I read: qiwihui's manual site (including the playbooks and the list of principles embedded in the page), the README for pstack in the original `cursor/plugins` repository, and the README of qiwihui's `pstack-all` repository. I did not read each skill's SKILL.md, nor the pstack guides the README points to.

I have not installed pstack. What follows covers only what I could tell from reading the documents.

## pstack is poteto's plugin for Cursor

The original README starts with a self-introduction. It says poteto worked on millions of lines of code at Meta, Netflix and Cursor, and helps develop and maintain React Compiler on the React core team. It goes on:

> throughput without quality is not a goal i aspire to. if you want to go fast, go deep first.

The manual site also carries "if you want to go fast, go deep first" as is, above its headings.

Usage has two steps. First, `/setup-pstack` lets you choose, per role, the model to use and the reasoning budget. After that, whenever a task needs rigor, you add `/poteto-mode` when you ask. The README calls `/poteto-mode` the default entry point, and also lists more than 30 skills you can call directly, such as `/how`, `/why` and `/interrogate`. `/poteto-mode` matches your request to one of 22 playbooks, copies that playbook's steps as they are to the top of the ToDo list, and only then starts moving. The playbooks cover investigation, bug fixing, performance, new features, refactoring, prototypes, PR upkeep, merging, overnight autonomous runs and so on. If no playbook fits, `/figure-it-out` assembles a procedure for that task.

There are 24 principles, and each principle is its own small skill. `/poteto-mode` reads the index of principles at the start of the work, and other skills can refer to a principle by name. Many of the principles are conditional; Attack the Premise, for example, is for "when fixes that rest on the same premise have failed twice or more". For each principle, the manual site provides a ready-to-paste sentence such as "apply Attack the Premise: ...".

The README also states the model defaults. Delegated coding work (new features, refactoring, bug fixes, performance, hillclimb), writing and judgment run on Opus 5.5 at xhigh, and no role runs above xhigh. It then says:

> outside a review panel, fable 5.2 runs only when you name it or after two opus 5.5 runs of the same brief fail.

You can also install it in Claude Code by adding the original repository as a marketplace. In that case, the README says, commands get a prefix like `/pstack:poteto-mode`, and steps that use features available only in Cursor are skipped with a one-line note.

![Sumi drops a note reading "Goal + pass criteria" into a single mail slot labelled /poteto-mode. Behind the wall, the note slides down a chute while a tiny potato sorter files it into one of the "22 playbooks" drawers](/images/pstack-what-it-is/en/01-one-door.webp)

## The manual is a summary, and the mirror's addition is for Antigravity

The author of the manual site is qiwihui, not the author of the original pstack. At the bottom of the site it says "pstack v0.15.48 · cursor/plugins/pstack & qiwihui/pstack-all".

`pstack-all` is a repository that takes a mirror of pstack in `cursor/plugins`, copied as is, and adds distributables generated for Claude Code and Google Antigravity. According to GitHub's information it was created on November 25, 2026, and it has a file recording the source commit and version (0.15.48) it copied from. Claude Code can install straight from the original repository, so as far as I could tell by comparing READMEs, I read the mirror's main addition as the conversion for Antigravity (the manual site itself walks through installing from this mirror even for Claude Code).

The site's content is a summary of the original README with additions of its own as a manual. There are 8 examples of frequent ways to ask, 6 pairs contrasting a common mistake with the right way, and a 12-item practice checklist from L1 to L4. The first common mistake is writing the order by hand in the prompt, as in "first /architect, then /arena, then /interrogate"; the right way is "give `/poteto-mode` only the goal and the passing conditions, and let the playbook assemble the steps".

## My take

My first thought on reading the 24 principles was "I know this". At least four are close to rules I have Claude Code read.

- Laziness Protocol (prefer deleting, and the smallest change that solves the problem) and my "Change only what's needed". pstack's, though, includes a bias toward the deleting direction.
- Migrate Callers Then Delete Legacy APIs (once callers are moved, delete the old API in the same wave) and "No backward compatibility — delete deprecated paths. Don't add compatibility layers or fallbacks."
- Boundary Discipline (gather checks at the system's boundaries) and "Validate input at the boundary".
- Prove It Works (before saying done, verify with the real thing, not a substitute) and "Decide the success criteria first, and call it done only after verifying". Here pstack goes further with "the real thing".

![Sumi holds two sheets side by side, "pstack principles" and "My rules", with orange lines joining matching lines and a red note saying "Nearly the same"](/images/pstack-what-it-is/en/02-same-rules.webp)

On the other hand, some parts point the opposite way: how to use models. My rule says that when I feel like raising Opus 5.5's effort above high, I should try Fable 5.2 at high before going to xhigh. pstack runs delegated work on Opus 5.5 at xhigh from the start, and runs Fable 5.2 only when named or after Opus has failed twice. Which is right, I don't know, because I haven't measured it. But if I installed pstack whole, these two policies would sit side by side in the same environment. Overlapping principles would just mean two copies of the same rule in different wording, but policies that point in opposite directions leave the AI not knowing which to follow. In my case, I would not bring in the wording of the principles.

What I want to copy is the structure. One part is deciding on a default entry point and routing work into a work pattern. The first "common mistake" the manual site lists is "writing the order by hand", and I read that as there to spare people from assembling the procedure from scratch every time. The way I make articles for this blog actually has the same shape. When I ask for an article, it goes through the same steps every time (read the primary sources, write, cross-check, send to review, translate, make illustrations), and those steps are written as a numbered list in the workflow section of SKILL.md. What I don't have is pstack's rule of copying those steps into the ToDo list before starting.

The other is giving principles names so they can be called by name. When a rule is buried in prose, saying "keep to that thing from before" means hunting down the sentence and pasting it. With a name, "apply Attack the Premise" is enough, and other skills can point to the same name. In a previous article I wrote about how Uber separates "requirements to keep" from "wording aimed at today's models". I think a short, named principle is a form that is easy to place on the "requirements to keep" side.

## If you take away just one thing

Before installing pstack, put its 24 principles and its model defaults next to your own rule files. Don't bring in the principles that overlap, decide one way or the other on the policies that point opposite, and take home only the principles you lack and the structure that routes work into a work pattern.

![Sumi sticks name tags onto short rule cards, one tagged "Attack the Premise", while a robot calls that card by name from a speech bubble: "apply Attack the Premise". Blue text below: "Name it, then call it"](/images/pstack-what-it-is/en/03-name-tags.webp)

Sources: qiwihui "[pstack 原理与实践手册](https://pstack.qiwihui.com/)" (v0.15.48). The README of poteto's "[pstack](https://github.com/cursor/plugins/tree/main/pstack)" (cursor/plugins). The README of qiwihui's "[pstack-all](https://github.com/qiwihui/pstack-all)". I have not read each skill's SKILL.md or the pstack guides. I have not tried pstack.
