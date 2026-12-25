---
title: "Netflix's sandbox for agents"
emoji: "🧱"
topics: ["ai", "エージェント", "セキュリティ", "考察"]
published_at: "2026-12-17"
---

Here is the conclusion up front.

> Netflix built a system that wraps any agent an employee picks in OS isolation, right where it already runs (laptop, VM, Pod), keeps real credentials out of it, and watches its traffic through a proxy outside. The candid part of the post's second half is that letting each team write the policy (what to allow) failed twice. Deny by default with approved exceptions turned into a stream of approvals and an allowlist that only grew, and restating it at the command level changed nothing. In the end the platform took ownership of policy: it collects real usage and, when a real risk shows up, enforces a policy across the fleet.
>
> I read this as a record of the condition Netflix set at the start, a unique identity "allowing us to define narrowly scoped authorization rules", surviving as a mechanism but losing anyone who writes those rules. The two things the post says worked were building the sandbox into the entry point so it is on by default, and moving policy to the platform. Neither waits on each team's case-by-case judgment. But the default tier is the local environment, not a VM, and users can opt out. The post says only that the majority of agents run inside; it gives no percentage.

![Sumi lowers a large glass bell jar over a small robot working at its desk. A thin tube runs from the jar to a small guardhouse on the right, and paper planes taking off from the guardhouse get an ID tag. The real key ring hangs from Sumi's waist, outside the jar. It says no key](/images/netflix-agent-sandbox-policy-owner/en/01-bell-jar.webp)

---

## In plain words

An AI "agent" that you hand work to runs on the employee's laptop or server, with that employee's permissions. An employee knows "I shouldn't delete this"; the AI might not. So Netflix runs the AI inside an enclosure. No real master keys (passwords, or data that proves who you are) are kept inside, and a gatekeeper (a proxy) watches traffic going out. The gatekeeper sends each request out with a name tag saying "this is that agent", and a record of where it went and what it asked for is collected centrally.

The hard part was who writes the gatekeeper's list of places that may be reached. At first each team wrote it, and every time the agent tried to reach somewhere not on the list, the team was asked "allow this?". Many people pressed "yes" without knowing what they were being asked, work kept stopping, and the list only grew.

Now teams no longer write the list. A central team looks at the collected records and, when it finds something truly dangerous, quickly blocks it everywhere. The enclosure covers the majority of agents, but you can take it off if it doesn't fit your work. What gets through before the central team spots something is not stated in the post.

## About this article

The original is the Netflix Technology Blog post "[Isolating, observing and controlling AI agents](https://netflixtechblog.medium.com/isolating-observing-and-controlling-ai-agents-c8f6e4c505e7)" by five authors: Alex Burnos, Ian Haken, Josh Leder, Justice Cassel and Scott Behrens. The publication date is December 14, 2026 according to the Exa metadata from which I took the text (I could not confirm a date on the Medium page itself).

I am a reader, and a little bit a party to this. I don't run Netflix's system. But the drafts on this blog are written by Claude Code, this one included. The session that wrote this article also runs in auto mode (a setting where a classifier judges tool calls automatically), calling tools under an allowlist and that classifier. In the analysis section I also use counts from this repository's allowlist.

Here is what I read, all retrieved on December 15, 2026 (UTC).

- The full text of the original post. Fetching the Medium URL directly returned 403, so I read it through Exa's fetch result. There are two figures, but the result showed only the line "Press enter or click to view image in full size", and I did not see their content
- Anthropic's engineering post "[Beyond permission prompts: making Claude Code more secure and autonomous](https://www.anthropic.com/engineering/claude-code-sandboxing)" (October 20, 2025), in full
- The README of Anthropic's [sandbox-runtime](https://github.com/anthropic-experimental/sandbox-runtime) (default branch at retrieval time)
- This repository's `.claude/settings.local.json`. I looked only at counts, the first 70 characters of each line, and the file's creation time

## The design: wrap agents where they already run

Netflix sets three conditions for calling an agent safe.

> 1. It has a unique identity, allowing us to define narrowly scoped authorization rules (what an agent can and cannot do).
> 2. Its activity is observable fleetwide (what it connected to, what it asked for, and if policy allowed it).
> 3. Critical policies (e.g. “no agent should be able to do harmful action X”) are enforceable fleetwide.

Building a dedicated runtime and moving everything there was rejected: clean, but migration takes time and leaves everything exposed meanwhile. What they chose, inspired by Anthropic's sandbox for Claude, is wrapping with bubblewrap (a Linux isolation tool) and seatbelt (macOS's isolation feature). Two processes run outside the enclosure: a man-in-the-middle (MITM) proxy that handles L4/L7, TLS and DNS traffic, and a management server that coordinates sandboxes, proxies and policy.

The reason the default tier is not a VM is spelled out.

> They debug launchd and systemd configurations that require visibility into the host, build code with bespoke toolchains installed on their laptops, and develop iOS and native macOS applications that can’t be cross-compiled from a Linux container or VM.

Stronger isolation such as VMs is kept for higher-risk cases. The agent inside holds no valid credentials; the proxy attaches a unique identity. Activity goes to a central collector, and policy (written in an in-house protobuf schema as YAML or JSON) can be applied centrally to individual agents, down to an HTTP method and path or a single GraphQL mutation. Agents can also be stopped.

The rollout is described too. They worked with the owners of the main agent "entry points" inside the company and put the sandbox into the launch path. For example, Netflix's Claude Code is distributed as a wrapper script that runs internal setup before starting the tool itself, and they added sandbox startup to that wrapper. For uses that clash with the enclosure, such as jobs that fail because they can't read SSH keys, they offered an opt-out, collected the reasons people opted out, and turned them into a list of things to fix. With this, they say, they kept sandbox coverage for the majority of agents.

## Two changes of method, one change of owner

This is the core of the post. At first, the teams that own agents decided for themselves what the agent could do outside the network. A learn mode watched an agent's behavior for days to weeks and then switched it to a "deny by default" policy, with exceptions approved one at a time from a UI, Slack or a CLI. The result:

> We quickly learned that this approach leads to the worst possible outcome:

There were two reasons. Owners were repeatedly interrupted by approval requests for exceptions they didn't understand. And since most people pressed approve, the real policy became an ever-expanding allowlist, and security did not improve. Even after weeks of learn mode, enough legitimate exceptions remained.

![A wooden fence runs from left to right, and the further right it goes, the more its boards are replaced by small open gates. At the right end Sumi is screwing on yet another gate, with a red +1 overhead and a pile of request slips stamped OK at its feet. A small robot walks through the open gates](/images/netflix-agent-sandbox-policy-owner/en/02-fence-of-gates.webp)

The second attempt raised low-level network rules to units people could reason about. Named boundaries called "zones": an agent starts in a zone with no network, and runs only permitted commands in a zone with full network access. Netflix says it works like "sudo" but for sandbox policies. This didn't work either.

> Command-level policies turned out to be as ambiguous and broad as network-level ones: owners had no easier time deciding what to allow.

Agents also used the escalation mechanism inconsistently and, when it failed, handed the confusion back to owners. At scale, they have "mostly" moved away from it.

![Inside a tall, narrow elevator marked zone, a robot hovers its finger in front of a panel of identical buttons stacked in a column, while its other hand holds out a crumpled slip marked with a red ? to Sumi. Sumi stands outside and takes the slip without expression](/images/netflix-agent-sandbox-policy-owner/en/03-zone-elevator.webp)

Then policy ownership moved from the teams to the platform. The post says that in this form owners stay productive and security improves.

> When a real risk emerges, we can enforce a policy quickly and everywhere, without waiting on each owner to act.

They also explain why they didn't use an off-the-shelf product. The sandboxes built into Claude or Codex are per-harness implementations that can't integrate with Netflix's authentication and authorization, and have no central observation or policy management. Open-source runtimes such as OpenShell are architecturally similar, but none was mature when they started. My fetch result had no link for OpenShell, and I have not checked which project it refers to.

## My view

### "Narrow authorization" lost its authors

Netflix's condition 1 was a unique identity "allowing us to define narrowly scoped authorization rules". In the final form, the agent identity, the proxy and the means to enforce policy all remain. The rules can be defined. But as far as I can tell from the post, nobody writes them day to day anymore. Owners couldn't. The platform does not write narrow policies for every agent; it enforces fleetwide only what it sees as a risk.

This is my reading. Netflix does not write "we made everything allowed by default". Given the phrase "Before abandoning deny by default", they presumably dropped owner-written deny by default. What the current default lets through cannot be told from the post.

If the reading is right, the weight of the conditions has moved from 1 to 2 and 3. Instead of narrowing each agent in advance, watch everything and stop a risk once it is seen. The defense has shifted from before the fact to after it. By the time a risk is "seen", that kind of action has been observed at least once. Stopping that first occurrence inside the enclosure becomes the job of the enclosure itself and of withholding credentials, not of policy.

### What the post says worked didn't wait for anyone's judgment

The post says two things worked. Putting the sandbox in the wrapper, so it starts by default without users doing anything, covered major workloads quickly. Moving policy to the platform kept owners productive and improved security. Neither needs a team to decide "allow or not" for each connection or action. Keeping credentials out of the enclosure with the proxy attaching identity, and brokering mTLS certificates outside, are mechanisms of the same kind, but the post gives no assessment of their effect; they are only listed as parts of the design.

Both failures asked people for judgment. Learn mode reduced the number of decisions, but decisions on the remaining exceptions remained. Zones raised the unit of decision, but deciding was still hard at the higher unit.

Put Anthropic's post next to it and the same shape appears. Anthropic's sandbox also routes network traffic through a proxy and asks the user about new domains.

> This proxy server enforces restrictions on the domains that a process can connect to, and handles user confirmation for newly requested domains.

Anthropic writes that in internal usage, permission prompts dropped by 84%. That is about the number of prompts; what Netflix wrote about is how owners answered the prompts that remained. They measure different things, so there is no contradiction. Still, adding Netflix's experience, evaluating ways to reduce prompts seems to need, alongside the count, how the remaining prompts were answered. If the remaining prompts after an 84% cut keep getting approved the way Netflix's owners approved theirs, they keep widening the allowlist. Anthropic's post has no number on this, and this part is my guess.

Anthropic's post also has the same idea as Netflix. For Claude Code on the web, it says git credentials are kept outside the sandbox, only a narrowly scoped credential goes inside, and the proxy checks the request before attaching the real token. Keeping real credentials outside and having the proxy attach them is the same idea as Netflix's. What gets attached is described as identity at Netflix and as the real token at Anthropic.

### This repository's allowlist also mixes broad and narrow lines

Counting this repository's `.claude/settings.local.json`, there are 95 allow lines and 0 deny or ask lines. 80 of the 95 are Bash. They fall into two kinds. Lines like `python3 *`, `gh api *`, `git push *`, `codex exec *` and `brew install *`, each of which lets a wide range through on its own. And narrow lines that look like a single one-off action, such as deleting a specific file or fetching a specific URL.

What this supports is limited. There is no timestamp per line, and the file's creation time is December 7, so I can't say it "kept growing". I can't tell which lines were allowed without understanding them. Nor does the allowlist necessarily match the boundary of what actually gets through in this session.

Even so, Netflix's "ambiguous and broad" resembles the shape of these 95 lines. With one `python3 *` line, almost anything you can write in Python gets through. Then the narrow lines beside it restrict almost nothing. Netflix is talking about network policy written by teams, and this is one person's Bash allowlist, so the layers differ and I can't call it the same phenomenon. But a broad line that lets almost anything through, left in a policy that people wrote, looks like something they share.

![Sumi holds a large round sieve over a tub. The sieve has many fine holes and one huge hole near the rim. Water poured from a watering can above falls mostly through the huge hole in an orange stream into the tub, while only a few drops drip from the fine holes. The rim of the sieve says 95 in blue, and a red * is written next to the huge hole](/images/netflix-agent-sandbox-policy-owner/en/04-sieve-95.webp)

I wrote about the approval button itself earlier in "[On Auto Mode Becoming the Default in Claude Code](/articles/approval-prompt-not-a-control)". What Netflix's post adds is a problem of authorship, not of UI. Whether left to the teams that own the agents or with the button swapped for a higher-level concept, the policy didn't get written.

### Discount the missing numbers and the opt-out

The subtitle says "without slowing developers down", but the body has no measurement to back it. It says only that the majority of agents run inside the sandbox, with no percentage. The number of opt-outs and the breakdown of reasons, the count of approval requests, and the number of things the platform policy actually blocked are not given either.

The default tier is OS isolation in the local environment, which leaves part of the host visible. Netflix itself writes that "No single mechanism provides perfect isolation" and pairs it with detection and monitoring. Opting out is also possible. Reading it as "Netflix locked up every agent" is stronger than what is written.

## What I couldn't confirm

- The content of the two figures in the original post. They are probably architecture diagrams, but the fetch result included no images
- The publication date. I have only December 14, 2026 from Exa's metadata, not checked against the Medium page itself or the RSS feed
- The exact syntax of the zone escalation command. The symbols were garbled in the fetch result, so I did not quote it
- Which project OpenShell specifically refers to
- Whether Netflix considered Anthropic's sandbox-runtime. Its README says it can wrap agents or arbitrary processes, so I can't tell whether the rejection reason that these sandboxes are built per harness applies to it. The other two reasons, no integration with authentication and authorization and no central observation, seem to apply within the scope of the README

## If you take away one thing

If you are designing a setup where each team writes its agents' policy, read Netflix's two failures first. Deny by default plus approvals became a stream of approvals and an allowlist that only grew, and raising the unit to commands didn't change it. What the post says worked was making it the default at the launch entry point, and moving to a form where the platform owns policy. My reading is that building the parts that don't wait on each team's judgment first pays off sooner.

## Sources

Netflix Technology Blog (Alex Burnos, Ian Haken, Josh Leder, Justice Cassel, Scott Behrens), "[Isolating, observing and controlling AI agents](https://netflixtechblog.medium.com/isolating-observing-and-controlling-ai-agents-c8f6e4c505e7)" (December 14, 2026 per Exa metadata). Anthropic, "[Beyond permission prompts: making Claude Code more secure and autonomous](https://www.anthropic.com/engineering/claude-code-sandboxing)" (October 20, 2025). Anthropic, "[sandbox-runtime](https://github.com/anthropic-experimental/sandbox-runtime)" README. All retrieved on December 15, 2026 (UTC).
