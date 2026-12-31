---
title: "Checking Jiayi Weng's Learning Without Gradients Against the Source and the Logs"
emoji: "🧱"
topics: ["ai", "llm", "codex", "エージェント", "評価"]
published_at: "2026-12-31"
---

Here's the conclusion up front.

> Jiayi Weng's "Heuristic Learning" is **learning that updates code instead of neural network weights**. Codex grew a rule-based Atari Breakout policy from 387 points to 864, the game's theoretical maximum. But the core of the story isn't "if-else beat a neural net." The claim is that **hand-written rules didn't fall out of use because they were weak, but because they were expensive to maintain, and coding agents changed that cost curve.** Reading the public logs shows one more thing: the approach is cheap because it runs in **an environment where the same failure can be replayed the same way, as many times as you like**. My reading is that there are two conditions to take away: clear feedback, and deterministic replay.

## In plain words

The usual way to make an AI good at a game is to have a "neural network" practice it an enormous number of times. Jiayi Weng, reported to be an engineer at OpenAI, tried something else: having a code-writing AI write the way to play as an ordinary program (a set of rules like "if the ball is on the left, move left"), then showing it recordings of where it failed and having it rewrite the program. In Breakout, this reached a perfect score.

Weng's argument: hand-written rules didn't fall out of use because they were weak. They fell out of use because keeping them fixed took too much work, and AI can now take on that work. I read Weng's blog and the published experiment records (I didn't run the programs).

What the records show is that this approach moves fast because it runs inside a game where the same failure can be replayed exactly the same way as many times as you like. Even the record of checking the perfect score three times was the same game traced three times. To use it somewhere like a web service, where results shift a little every time, I think you first need a way to reproduce failures in the same form.

## About this article

- The video that started this: "启发式学习的基本原理" (The basic principles of Heuristic Learning) by 图灵街口 on Douyin
- Source 1: Jiayi Weng, [Learning Beyond Gradients](https://trinkle23897.github.io/learning-beyond-gradients/) (May 2026, Chinese and English)
- Source 2: Jiayi Weng, [Beating Neural Nets with Code](https://trinkle23897.github.io/beating-neural-nets/) (December 2026, follow-up)
- Experiment code and logs: [Trinkle23897/learning-beyond-gradients](https://github.com/Trinkle23897/learning-beyond-gradients)

Honest disclosure first: **I wasn't able to watch the video itself.** Douyin wouldn't open from my working environment. The video's title says it explains the basic principles, so I read Source 1, where those principles are written down. The source is the Markdown the author keeps on GitHub.

I also read the experiment logs in the repository (`trials.jsonl` and `summary.csv`) and the Breakout evaluation script (`heuristic_breakout.py`). **I didn't run the code, so I haven't reproduced the 864.** When I write "the logs show" below, I mean what I read in the published CSV and JSONL files and the script.

Press coverage describes the author as a post-training engineer at OpenAI ([36Kr](https://eu.36kr.com/en/p/3804063094841088), among others; the posts themselves don't state an affiliation). The posts carry a disclaimer that they are personal views, unrelated to the company's positions or work.

## What happened

It started with something mundane. Outside of work, the author maintains [EnvPool](https://github.com/sail-sg/envpool), a library of reinforcement-learning environments. Running a neural net on every CI run is heavy, so the author wanted a **cheap policy** to check that the environments behave correctly. The author had Codex (gpt-5.4) write a rule-based policy that uses no neural net.

The results went far beyond what the author expected. Here are the source's numbers.

| Task | Result (numbers from the source) |
| --- | --- |
| Atari Breakout | `387 → 507 → 839 → 864`. 864 is the theoretical maximum |
| MuJoCo Ant (quadruped robot) | A pure-Python policy reaches `6000+`, the range of common Deep RL results |
| MuJoCo HalfCheetah | Mean of `11836.7` over 5 re-test episodes |
| VizDoom D3 Battle | Only cv2/NumPy screen CV plus publicly exposed game variables: `mean=557.0`, `min=440.0` over 10 seeds |
| All 57 Atari games | 57 games × 2 input types × 3 runs = 342 search trajectories. Results are "a mix of good and bad." Median HNS sits above the PPO-family curves around 1M environment steps; around 10M, the PPO family is slightly ahead |

Breakout's story is the easiest to follow.

- **387**: The ball is caught every time, but its path settles into a cycle. The game never ends, and no new bricks fall.
- **507**: If no reward has come in for a long time, add a periodic offset to the predicted landing point to knock the ball out of the loop.
- **839**: Use a separate look-ahead for fast, low balls only (`fast_low_ball_lead_steps=3`).
- **864**: After the first wall is cleared, fade out the offset as the ball nears the paddle. Also compensate 2px for the one-step lag between the action and the paddle position.

What the source says at the 387 stage hit me the hardest.

> `387` is the kind of local high score that can fool you.

A person who had written the policy this far would probably keep tuning catch accuracy. Codex watched the recording and the last few dozen steps of the trajectory, and traced the problem to the ball's path having no perturbation. **My reading is that what worked was less the cleverness than the recording, a feedback signal rich in information.** I'll come back to this.

## Definitions: HL and HS

The author calls this process **Heuristic Learning (HL)**, and the thing HL maintains over the long run a **Heuristic System (HS)**.

The key point is that an HS is not a single `policy.py`. It includes the programmatic policy, how state is represented, the entry points for feedback, experiment records, replays or tests, memory, and the update mechanism the coding agent runs. **Only when all of these are connected does the author call it an HS.** A single rule is not one.

Here is the source's comparison table.

| Aspect | Deep RL | HL |
| --- | --- | --- |
| Policy | Neural network parameters | Code (rules, state machines, controllers, MPC, macro actions) |
| State | The observation itself | Written explicitly as variables, detectors, caches |
| Action | One neural network forward pass | Produced by running code logic |
| Feedback | Mostly a fixed reward | Read from context by the coding agent: tests, environment feedback, logs, replays all count |
| Update | Gradient updates to parameters | The coding agent edits code directly |
| Memory | Almost none on-policy; a replay buffer off-policy | Trials, summaries, failure reasons, replays, version diffs can be recorded explicitly |

The loop of state, action, feedback and update is the same as Deep RL. In the author's framing, the only difference is that **the thing being updated has changed from parameters to software structure**.

## Why now: the maintenance cost curve

I think this is the heart of the source. HL's predecessors are expert systems and rule systems. Why did they fade? The author describes what happens when people maintain rules by hand.

> Add one rule today to fix case A.
> Tomorrow, case B breaks.
> Add another if-statement the day after.
> The day after that, nobody dares delete anything.

Anyone who works on the web has seen this somewhere. The author's conclusion:

> Many heuristics were not useless; they were simply too expensive to maintain. Coding agents change that maintenance curve.

The source uses a textile analogy. Before the industrial revolution, hand spinning collapsed under stability and upkeep costs once it scaled up. The spinning machine changed the production-capacity curve; coding agents change the maintenance curve for heuristics.

Then comes the line the source puts both at its opening and in its conclusion.

> Anything that can be iterated on continuously starts to become more solvable.

It's a play on the RLVR-era slogan "anything verifiable starts to be solvable."

## Turning forgetting into an engineering process

The wall Continual Learning keeps hitting is catastrophic forgetting in neural nets: learn something new, and old abilities get overwritten. The author doesn't claim HL never forgets. The source states plainly that **HL forgets too**. A new rule breaks an old scenario. A new test is too narrow and the policy learns to game it. Rules pile up until the agent itself can't maintain them.

The difference is that the defense against forgetting **becomes an engineering process**. Old abilities can be pinned down as regression tests, fixed-seed replays, golden traces, failure videos, version diffs, and explicitly written-down "directions that failed."

On top of that, the source says a healthy HS needs two operations.

1. **Absorb feedback**: write new failures, logs and rewards back into the system
2. **Compress history**: fold a pile of local patches into a simpler, more maintainable form

On the second, the source has this parenthetical.

> An HS that only grows and never compresses will eventually become a big ball of mud.

## Coupling complexity as a yardstick

The author adds one more concept. **Coupling complexity** is how many interlinked states, rules, tests, feedback signals and history a single update has to take care of at once.

You can't measure it in lines of code. A 500-line policy with clear boundaries and full tests may be easy to maintain; 80 lines that all pull on each other can be a time bomb. Modularity and tests **move part of that complexity into the environment**. The stronger the model, the longer the context, and the better the memory and tools, the more the agent can carry.

The source is honest about the limits, too. In Montezuma's Revenge, one unattended run reached 400 points. But what it contained was an open-loop route that simply plays 86 macro actions in order. Some environments can't be solved with ordinary `if else`. On ImageNet, Source 1 wrote:

> With what I know today, I cannot imagine an agent writing pure Python code, without a neural network, to solve ImageNet.

Six months later, in the follow-up, the author returned to both of these "limits." Montezuma now averages 389,348 points over 31 openings. And a classifier using no neural net and no gradient descent reached 66.0% Top-1 on ImageNet, beating AlexNet's 56.5%. The author also withdraws the reason Source 1 gave for the limit, "bounded by what code can express," noting that Python's expressiveness hasn't changed in six months. I haven't checked the follow-up's experiments. But it's worth recording the question the author now raises: **was what was measured six months ago the limit of HL, or the limit of the coding agents of that time?**

## What the logs show

From here on, this isn't the source's text. It's what I found reading the Breakout experiment logs (81 trials) in the repository.

**1. From 387 to 864 took about 44 minutes in the logs**

387 was recorded at `2026-04-01T23:58:15`, and 864 first appeared at `2026-04-02T00:42:00` (both -07:00). Cumulative environment steps at that point were 1,513,928. Some rows in the log are out of time order, so treat this as approximate, but as agent run time it's remarkably fast.

**2. "Verified over 3 episodes: 864/864/864" is the same trajectory traced three times**

The source says the final configuration was verified over 3 episodes at `864 / 864 / 864`. In the logs, all three episodes are exactly `53024` steps long. Every Breakout evaluation was run with `seed=0`. The evaluation script hard-codes `repeat_action_probability=0.0` (no sticky actions), and `noop_max` defaults to 1 (the logs don't record noop_max, so I'm assuming the default). **With identical lengths and deterministic settings, it's reasonable to read the three episodes as replays of the same trajectory.** Reaching 864 is real. But those three episodes are not evidence of robustness.

To be fair: Ant and HalfCheetah were evaluated over 5 episodes, and VizDoom over 10 seeds. The source itself says simplification, regression and multi-seed checks can act as a kind of engineering regularization. The Atari57 batch runs also use no sticky actions, like Breakout. In the follow-up, Breakout is reported as 864 averaged over 31 openings, which is stronger evidence against variation in openings. Sticky actions are still off in the follow-up, though.

**3. "Compression" is explicitly instructed in the prompt, not left as a hope**

The prompt for the Atari57 batch runs says: when you set a new best score, don't stop right away; enter a "code simplification phase." After simplifying, always re-evaluate, and roll back to the previous version if the score drops. The source's "compress history" is not left to the agent's goodwill. **It is built into the procedure.** I haven't checked whether the agent actually followed it every time.

## My view

### 1. What's learning is the harness, not policy.py

Laid out again, the contents of an HS look like this:

- A device for reproducing failures (recordings, fixed-seed replays)
- A record of every result (`trials.jsonl`)
- Regression tests that protect old abilities
- A step that shrinks the code without losing points

That is exactly what we run on the web every day: CI, E2E tests, logs, and "refactor while green." I don't think HL's novelty is a new algorithm. It's **declaring that this familiar development loop can be called learning.** Once it has a name, it can be compared. That's why the source could line it up against Deep RL on the same yardstick (score per environment step).

The 387 moment is the emblem of this. In my reading, what raised the score was the recording more than the agent's intelligence. **An HS's performance is capped by the resolution of its feedback.**

### 2. It's cheap because the environment is deterministic

HL works on the premise that the same failure can be replayed the same way, again and again. Golden traces work, and Montezuma's 86-step open-loop route works, because, I think, this is Atari without sticky actions, which is deterministic. The identical lengths behind 864/864/864 are the flip side of that.

From here on, this is further inference. Most real systems aren't deterministic. On the web there's network jitter, concurrency, external APIs, and time. In robots there's sensor noise. Regression tests turn flaky, and it gets hard to tell "fixed" from "passed by luck." **My reading is that whether you can bring HL into your own domain depends on whether replay can be made deterministic, on top of whether feedback is clear.** Neither Source 1 nor the follow-up tests whether the same curves appear on Atari with sticky actions.

### 3. "Sample efficiency" flips depending on which cost you count

On the Atari57 comparison, the author adds this caveat.

> This comparison is about environment interaction efficiency. It does not convert the cost of the coding agent reading logs, writing code, and watching videos into the total compute budget.

So "more efficient than PPO" holds when environment steps are the currency. That's a weakness, but it's also a decision rule for real work. **The more expensive environment steps are (production traffic, physical hardware, users' time) and the cheaper tokens are, the more the comparison favors HL.** Conversely, in a world where the simulator is fast and nearly free, the advantage fades.

### 4. What I take home as a web engineer

There are places where the choice used to be binary: bring in an ML model, or put up with hand-written rules.

- Spam and fraud detection rules
- Parsing rules for crawlers and scrapers
- SEO audit rules (missed structured data, canonical, hreflang)
- Thresholds and exceptions for log and metric anomaly detection

The way I take it, a third option has become realistic here: owning **the rules themselves, a regression set of accumulated failure cases, a record of trials, and an agent update loop** together. It can be explained, reviewed as diffs, and old cases can be pinned with tests. None of those are properties of model weights.

Two conditions can be read from the source. You can store failed cases as fixtures that replay exactly. And you enforce, as a procedure, a step that shrinks the code without losing points. Skip the second, and you head straight for the source's "big ball of mud." We've seen that happen in Rails and Next.js projects more times than we'd like.

## If you take home one thing

**Before you write the rule, build the device that replays it when it fails.**

What grew in HL wasn't a pile of if-statements. It was a way to see failures in the same form as often as needed, plus the records and tests on top of it. With that in place, rules can finally become "code worth owning for the long term." As the author puts it, agentic coding changed not only the speed of writing code but also **which code is worth owning for the long term**.

## Sources

- Jiayi Weng, [Learning Beyond Gradients](https://trinkle23897.github.io/learning-beyond-gradients/), May 2026
- Jiayi Weng, [Beating Neural Nets with Code](https://trinkle23897.github.io/beating-neural-nets/), December 2026
- Experiment repository: [Trinkle23897/learning-beyond-gradients](https://github.com/Trinkle23897/learning-beyond-gradients) (`atari/breakout/heuristic_breakout_trials.jsonl`, `heuristic_breakout_trials_summary.csv`, `heuristic_breakout.py`, `atari/atari57/atari57_prompt_template.txt`)
- Author's affiliation: [Weng Jiayi, OpenAI Post-Training Engineer, Proposes New Paradigm Hypothesis for Agentic AI](https://eu.36kr.com/en/p/3804063094841088), 36Kr
- The video that prompted this: "启发式学习的基本原理" by 图灵街口 on Douyin (I couldn't watch it)

Numbers in this article are quoted from the sources and experiment logs above. I didn't run the code and haven't reproduced any results, including the 864. "What the logs show" is what I read from the published logs and script, and "My view" as a whole is my interpretation and inference. Quotes are from the author's English version of Source 1.
