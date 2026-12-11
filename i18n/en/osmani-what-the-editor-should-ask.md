---
title: "What Should You Ask an AI Editor to Flag?"
emoji: "✍️"
topics: ["ai", "技術記事", "ライティング"]
published_at: "2026-12-11"
---

## In plain words

When you ask AI to review a draft technical article, try asking: "After reading this explanation, what would a colleague still be unable to decide?" Looking for the answer can make you change a sentence that had seemed perfectly polished.

## How far can you go when you say it got faster?

"We added a cache to CI. The build got faster." If you give those two sentences to AI and ask it to make them easier to read, it can combine them into: "Adding the cache reduced the build time." The result reads more smoothly, but the gap between the original sentences is now harder to see. Was the cache really what made the difference?

Addy Osmani asked AI for help structuring articles, had it argue against his drafts, and even experimented with having it generate the full text. From that experience, he gives three requirements for good writing: it should be useful to the reader, clear, and recognizably your own. In technical writing, I think all three come into play at the point where you turn something you observed into advice for the reader. [Good writing, with or without an agent (December 8, 2026)](https://x.com/addyosmani/status/2130198795678015606)

## What went from 12 minutes to 7?

The CI job at the start is a hypothetical example for this discussion. We have one job record from before the cache was added and one from after. Total completion time fell from 12 minutes to 7. What else the article needs to record depends on who will read that number.

![Total CI elapsed time fell from 12 minutes to 7, but no step-by-step breakdown was recorded](/images/osmani-what-the-editor-should-ask/en/01-total-time-only.webp)

Suppose a teammate reads it while deciding whether to add the same setting to another repository. They want to know whether their own job might save the same five minutes. If the 12 and 7 minutes include queue time, perhaps the later job simply got an idle runner sooner. If both logs contain the time spent installing dependencies, you can be more specific.

Osmani suggests trying to place a word such as "therefore" or "nevertheless" between adjacent sentences. Choosing the connective forces the writer to explain how the two facts relate. In this example, the logs show that the job was five minutes shorter **after** the change. To write that it was five minutes shorter **because of** the change, you still need more evidence. A small change in wording changes the claim you take responsibility for.

## Ask for one question before asking for a rewrite

If you give the same draft to AI, you could use this prompt:

> Read this as a teammate deciding whether to add the setting to their own repository. Ask just one question about something the article does not say but that you need in order to decide.

If the response is, "How many of those five minutes came from the installation step?", the next thing to open is the CI log. If you can recover the breakdown, write it down. If the old log has expired, you can write: "The two total times were 12 minutes and 7 minutes. We did not record a breakdown by step." Your teammate can then decide what to measure before making the change in their own environment.

Osmani says he asks whether a paragraph could be pasted into someone else's article on the same subject and still fit. "Caching can make builds faster" could go anywhere. What the old log retained, and what it left unknown, is an account only someone who inspected that job can provide. If AI is going to mark up my draft, I first want it to circle the words "because of" in "five minutes faster because of the change."
