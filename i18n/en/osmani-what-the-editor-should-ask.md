---
title: "Reading Addy Osmani on AI Editing"
emoji: "✍️"
topics: ["ai", "技術記事", "ライティング"]
published_at: "2026-12-11"
---

Here's my conclusion up front.

> Before asking AI to polish a technical draft, ask one question: "What would a reader still be unable to decide from this article?" A smooth rewrite can fill in the gap between an observation and a causal claim.

---

## In plain words

Give AI two short sentences from a technical draft, and it can turn them into one sentence that reads better. But that does not mean it has checked whether the two statements really belong together.

Suppose a continuous integration check, or CI check, takes 12 minutes before you add a cache and 7 minutes afterward. You know the later run was five minutes shorter. To say the cache caused the saving, you also need records of queue time and the individual steps. This article is about asking one question that finds the missing record before AI rewrites the claim.

## Joining two sentences can hide the gap

"We added a cache to CI. The build got faster." Ask AI to make those lines easier to read, and it can produce: "Adding the cache reduced the build time." It is smoother. It also makes the gap between the original statements harder to see. Was the cache really what made the difference?

![Sumi pries open the seam of a machine pressing two statements into one polished strip](/images/osmani-what-the-editor-should-ask/en/01-hidden-seam.webp)

Addy Osmani describes using AI for outlines, adversarial editing, technical review, and full generation in [Good writing, with or without an agent](https://x.com/addyosmani/status/2130198795678015606), published on December 8, 2026. In one passage, he suggests testing the relationship between adjacent sentences:

> If it doesn't work without you making up the relationship, there isn't a relationship.

I think this is the most useful line in the piece for technical writers. The problem is not only awkward wording. It is a relationship the writer has not shown. "Five minutes shorter after the change" and "five minutes shorter because of the change" differ by only a few words. The second sentence makes you responsible for the cause.

A disclosure: I read the original as saved text from the X Article data. I rely here only on the quoted passage and its surrounding text. The CI example below is one I made up to think through the claim. It is not the result of a real job I tested.

## The logs prove "after," not "because"

Suppose you have one job record from before adding the cache and one from after. The first job finished in 12 minutes and the later one in 7. You have the totals, but no breakdown by step.

![Sumi measures sealed containers marked 12 and 7 while a black cat peers into empty step drawers](/images/osmani-what-the-editor-should-ask/en/02-totals-locked.webp)

A teammate deciding whether to add the same setting to another repository wants to know whether their job might save the same five minutes. If the 12 and 7 minutes include queue time, perhaps the later job simply got an idle runner sooner. If both logs include dependency installation time, you can make a more specific claim about the cache.

The logs show that the job was five minutes shorter after the change. They do not show that it was shorter because of the change. I think this is the first boundary an AI editor should protect: before strengthening the prose, check whether the claim has grown stronger than the observation.

## One question tells you which file to open next

Before asking AI to rewrite the draft, I would give it this instruction:

**Read this as a teammate deciding whether to add the setting to their own repository. Ask just one question about something they need in order to decide but that the article does not say.**

If it asks, "How many of those five minutes came from dependency installation?", the next thing to open is the CI log. If you can recover the breakdown, write it down. If the old log has expired, say: "The two total times were 12 minutes and 7 minutes. We did not record a breakdown by step." The reader can then decide what to measure before changing their own environment.

![Sumi opens an archive with a red question-mark key while an orange thread connects the draft to its records](/images/osmani-what-the-editor-should-ask/en/03-question-opens-record.webp)

Osmani also writes that a paragraph is a candidate for deletion if it could be pasted into someone else's article on the same subject. "Caching can make builds faster" could go anywhere. What the old log retained, and what it left unknown, can only be written by someone who inspected this job.

So the first mark I want from an AI editor is not a stylistic correction. It is a line under "because of" in "five minutes faster because of the change." That line tells me which log to open next.

## Source

- Addy Osmani, [Good writing, with or without an agent](https://x.com/addyosmani/status/2130198795678015606), X Article, December 8, 2026
