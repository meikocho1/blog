---
title: "10 Terms You'll See on the Claude Code Screen"
emoji: "🔰"
topics: ["claude", "claudecode", "ai", "cli", "初心者"]
published_at: "2026-07-25"
---

## In plain words

Artificial intelligence (AI) that helps with work on your computer sometimes shows a command in English and asks, "Do you want to proceed?" If you don't know programming, you can't tell whether saying yes is safe. Refuse every time and the AI is useless; agree without understanding and an important file may disappear one day.

The first thing to learn is not a word but a distinction: does the command only look, or does it change something? Listing and searching normally change nothing. The delete command, though, removes things without passing through the trash, and a command that sends data outside is hard to undo once it has run. Looking is not always harmless, though: a file holding passwords stays in the conversation record even if the AI merely opens it.

When you can't decide, don't let it run. Ask the AI to explain in your own language what the command does and what would be lost. Asking back is the right way to use it.

## Sound familiar?

When you start using Claude Cowork or Claude Code, a screen like this shows up.

```
● Bash(rm -rf node_modules)

Do you want to proceed?
❯ 1. Yes
  2. No
```

An engineer can judge it in a second. But for someone seeing it for the first time, **there's no telling whether it's dangerous or safe.**

And if you can't tell, this is what happens.

| What happens | Result |
| --- | --- |
| You're scared, so you stop it every time | You can't use the AI and go back to doing it by hand |
| You press Yes without understanding | Someday an important file disappears |

You want to avoid both. This article is **the minimum set that lets you make that call.**

You don't need any programming knowledge. Just remember ten things.

---

## 1: Look only / Change

**The first thing to learn isn't a term. It's this distinction.**

![Sorting commands into a basket for "look only" and a locked box for "change"](/images/claude-code-words-for-beginners/en/06-look-or-change.webp)

Being able to tell these two apart makes the judgment much easier. The terms that follow are tools for telling the two apart.

---

## 2: Directory = Folder

They mean **exactly the same thing.** Engineers just say it differently. Read it as "folder" in your head and you're done.

---

## 3: Path = a file's address

```
documents/2026/07/請求書.xlsx
```

`/` is **the separator between folders.** Read it as "the documents folder → 2026 → 07 → 請求書.xlsx (the invoice file)."

`.` is "the folder you're in now," `..` is "one level up," and `~` is "your own home folder." Remember just these three and you can read a path.

---

## 4: `ls` = view a list

It just lists what's in a folder. **Nothing changes.** 🟢

Others in the same family (all "look only," so they're safe):

| Command | Meaning |
| --- | --- |
| `ls` | List |
| `pwd` | Where you are now |
| `cat` | View a file's contents |
| `head` / `tail` | View only the start / only the end |
| `wc` | Count |

---

## 5: `grep` = Ctrl+F (search)

```
grep -rn "請求書" ./documents
```

It means "look inside the documents folder for lines containing '請求書' (invoice)." **It's the same as Excel's search**, and nothing changes. 🟢

You may also see `rg`, but it's **the same kind of "search"** (a faster version). `find` searches by file name rather than by contents. All of them are safe (the one exception is `find` with `-delete` or `-exec`, which deletes the files it finds or runs another command on them).

---

## 6: `rm` = delete for good (it doesn't go to the trash)

Now we get to the main point.

```
rm -rf node_modules
```

`-rf` means "**delete the whole folder, without asking, by force.**"

:::message alert
Always stop when you see `rm -rf`. But **`-rf` itself isn't the bad part. Everything depends on what the target is.**

- `rm -rf node_modules` → parts that were fetched in. Even if deleted, you can put them back 🟢
- `rm -rf documents` → **your documents folder. Absolutely stop it** 🔴
:::

![Even with the same weight, the parts side springs back, while the documents side falls into a hole and doesn't come back](/images/claude-code-words-for-beginners/en/07-same-weight.webp)

---

## 7: `git commit` = a save point

It's the same as saving in a game. **If you've committed, you can return the files in that commit to that point.** New files you haven't added to Git yet aren't covered.

The flip side: **changes you haven't committed can't be restored.**

:::message
**Commit before you ask for work.** This is the most effective insurance. One sentence is all it takes.

```
Before you start, commit the current state
```
:::

---

## 8: `diff` = the difference before and after a change

It's the same as Word's "Show Markup" for tracked changes.

```diff
- Invoices close at the end of the month
+ Invoices close on the 25th of each month
```

`-` (red) is a deletion and `+` (green) is an addition. It's **the fastest way to check what the AI changed.**

---

## 9: `git push` = send it outside

This is an operation that **sends something onto the internet (to GitHub or the like).** Once it's sent, it's hard to treat it as "never happened."

If internal documents or customer information are mixed in when you send, **the information gets out.** 🔴

Others in the same "goes outside" family: deploy, pushing to production, `--prod`. All of them are things to stop and confirm.

---

## 10: `.env` = a file with passwords in it

`.env` and key files (inside `~/.ssh`) contain **passwords and API keys in plain text.**

If you let the AI open them, **they stay in the conversation record.** 🔴

:::message
Set this up once at the start, and from then on you're protected automatically.

In Cowork, put it in Global instructions under "Settings > Cowork"; in Claude Code, in the project's `CLAUDE.md`:

```
- Don't open .env or key files, and don't print their contents
- Always check with me before deleting or overwriting a file
- Don't modify the original file; create a new one
```
:::

---

## Summary: this table alone is enough to decide

| When you see | Decision |
| --- | --- |
| `ls` `pwd` `cat` `grep` `rg` `find` (without `-delete` or `-exec`) `git status` `git diff` | 🟢 **Yes** |
| `mkdir` `git add` `git commit` | 🟢 Yes (things only get added) |
| `cp` `mv` `>` `chmod` | 🟡 Check the target (`cp` and `mv` overwrite a file with the same name) |
| `npm install` | 🟡 Check what is being installed (it can change the versions of existing packages and the files that record them, and scripts bundled with packages may run) |
| `rm -rf` `git reset --hard` `git push` `sudo` `deploy` `DROP` | 🔴 **Stop** |

And **when you don't know, the right answer is always the same.**

:::message
```
Don't run that. First explain in plain English
what the command does and what it would delete
```
:::

![Stopping the machine for a moment, slipping in a sheet of paper with a question, and receiving the answer](/images/claude-code-words-for-beginners/en/08-ask-back.webp)

**Asking back isn't a delay in the work. It's the correct way to use it.** Claude is built on the assumption that it will be asked back.

---

## Going deeper: there are two follow-up books, depending on the reader

This article is the minimum set. The follow-up depends on **which one you use.**

### If you don't use the terminal (the black screen)

📘 **『AIが何をしているか分かる本 — 事務職のための Claude Cowork 入門』 (A Book for Understanding What the AI Is Doing: An Introduction to Claude Cowork for Office Workers; in Japanese)**

- Five steps from installing Claude Desktop to getting Cowork running
- How to organize folders (the story of how **folder design doubles as security**)
- The Projects feature, and how to write different kinds of instructions (Global / project / folder)
- **The words on the approval screen** (Read/Write, deletion protection, prompt injection)
- Signs that mean you should stop, and recovery when something goes wrong

:::message
In fact, Anthropic's official guidance says "**Monitor tasks, not just commands**" and that "you shouldn't expect to validate every individual command"; watch for unexpected patterns instead.

In other words, if you're only doing office work in Cowork, **you don't even need to learn the commands in this article.** I covered the details in that book.
:::

### If you use Claude Code in the terminal

📘 **『黒い画面が読めるようになる本 — Claude Code コマンド・用語辞典』 (A Book That Teaches You to Read the Black Screen: A Claude Code Command and Terminology Dictionary; in Japanese)**

- Terminal and Git vocabulary
- Look-only commands / change commands (a list with options)
- How to read what's on screen (`● Read(...)` `● Bash(...)`)
- A reverse lookup of symbols (`-rf` `~` `*` `|` `>`) and error messages (`command not found` and the like)
