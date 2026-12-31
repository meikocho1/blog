---
title: "Writing my own TypeScript content mapper"
emoji: "🚩"
topics: ["typescript", "nodejs", "astro", "セキュリティ", "考察"]
published_at: "2026-12-24"
---

Here is the conclusion up front.

> Content Mappers, new in TypeScript 7.1, are the official way to give types to files whose extension TypeScript does not know. Mine took about 40 lines. But `tsc` guarantees **only that what the mapper claims is consistent**. I could build an example where the config file says `off`, type checking passes, and running it gives `dark`. If you use one, I think you should own at least one test that compares the values the mapper wrote with the values that appear at runtime.

---

## In plain words

TypeScript is a tool that finds mistakes such as "there is text where a number should go" before a program runs. Until now it could read only certain kinds of files. Special formats for building parts of a screen, such as `.vue` and `.astro`, were not readable as they were.

Version 7.1, released in December, lets you place an interpreter in between. The interpreter is a separate program. TypeScript hands it an unfamiliar file, the interpreter translates it into TypeScript's language, and TypeScript checks the translation. Where the interpreter has noted "this part of the translation is that part of the original," mistakes are reported by their line in the original file.

I wrote a small interpreter and got type checking to work. But what TypeScript checks is the translation. If the translation differs from the original yet makes sense on its own, it passes. And since the interpreter is a program that runs on your computer, it matters who wrote it.

## About this article

I read the Content Mappers section of the [TypeScript 7.1 announcement](https://devblogs.microsoft.com/typescript/announcing-typescript-7-1/), the official handbook pages [Content mappers](https://www.typescriptlang.org/docs/handbook/content-mappers/introduction.html) and [Implementing content mappers](https://www.typescriptlang.org/docs/handbook/content-mappers/implementation.html) (both showing a last update of December 21), and Colin McDonnell's [TypeScript's new Content Mapper API is a big deal](https://colinhacks.com/essays/typescript-content-mappers) (December 20).

I ran `typescript@7.1.2` with Node.js v25.6.1 on the macOS command line. I did not try editor behavior, or the mappers for Vue, Astro and others listed in the announcement.

## Forty lines gave `.flags` types

As a subject I made up this config file, with the extension `.flags`:

```text
dark_mode = on
max_items = 20
```

A content mapper is a child process that TypeScript starts. It speaks JSON-RPC (a convention for exchanging requests and replies as JSON) over standard input and output. It answers four requests: `initialize`, `openProject`, `transform` and `closeProject`. The central one is `transform`, which takes the original text and returns TypeScript text plus a table of matching positions.

My mapper translates the two lines above into this:

```ts
export const dark_mode: boolean = true;
export const max_items: number = 20;
```

The package's `package.json` says how to start it, and the consumer's `tsconfig.json` names the package.

```json
{
  "name": "flags-mapper",
  "version": "1.0.0",
  "typescript": {
    "contentMapper": { "exec": ["node", "mapper.js"], "extensions": [".flags"] }
  }
}
```

If `index.ts` puts `max_items` into a `string`, it complains as it should:

```text
$ tsc -p app --runExternalCode
app/src/index.ts(3,7): error TS2322: Type 'number' is not assignable to type 'string'.
```

I was happier with what happens when the mistake is in the original file. With `max_items = lots`:

```text
app/src/ui.flags(2,13): error TS2304: Cannot find name 'lots'.
```

Line 2, character 13 of the `.flags` file: the place where I mistyped, not somewhere in the translation. This works because my mapper copies the value `lots` into the translation as is and returns the matching position. That is also why the error does not say "not a number": once copied, `lots` is read as a variable name.

One thing I could not find in the handbook was how messages are delimited. In what I read it was not described. I learned from the [sample by Daniel Rosenwasser of the TypeScript team](https://github.com/DanielRosenwasser/content-mapper-sample) that each message carries a `Content-Length` header. Editors and language servers talk the same way (LSP), so anyone who has written for LSP could probably guess it.

![Sumi turns a hand-cranked machine that takes in a .flags sheet and sends the resulting .ts sheet under a magnifying glass](/images/typescript-content-mapper-flags/en/01-crank-mapper.webp)

## Permission is given on the command line, every time

Content Mappers also means starting someone else's program each time you type-check. The announcement is plain about it:

> Content mappers are effectively arbitrary executables that TypeScript dispatches to, so the --runExternalCode flag makes that explicit.

What if you leave the flag out? The handbook says:

> you’ll also need to pass the option --runExternalCode, otherwise TypeScript will ignore content mappers

In 7.1.2 I got an error, not silence:

```text
$ tsc -p app
app/tsconfig.json(1,99): error TS18068: Content mappers require the '--runExternalCode' command line flag to be enabled.
```

The exit code was 2, and the mapper did not start. If you forget the flag, you do not get a roundabout "cannot find `.flags`" error. It stops and names the cause. The implementation is kinder than the documentation.

I also tried two ways around it.

- Writing `"runExternalCode": true` in `compilerOptions` in `tsconfig.json` → `error TS6266: Option 'runExternalCode' can only be specified on command line.`
- Putting the mapper setting in a shared config package pulled in through `extends` → without the flag, the same TS18068

In the two cases I tried, `tsconfig.json` could not grant permission to run. That is well designed.

But there is only one flag. Once I passed it, a mapper specified by the package in `extends` started as well. No mapper name appears anywhere in my own `tsconfig.json`. In the output of `tsc --all`, I found no option for choosing which mappers to allow. And a running mapper can see the environment variables of the environment that ran `tsc`. I set one marker variable and confirmed that the mapper could read it.

From the day you write `tsc --runExternalCode` in the scripts of `package.json`, permission is given every time. If a dependency whose config you `extends` later adds a mapper, the flag will not ask you anything.

![Sumi reaches past a short-armed tsconfig sheet and presses the --runExternalCode button in person](/images/typescript-content-mapper-flags/en/02-press-by-hand.webp)

## I wrote `off` and got `dark`

The mapper's translation is not emitted as JavaScript. Run the type-checked `index.ts` in Node.js and you get:

```text
TypeError [ERR_UNKNOWN_FILE_EXTENSION]: Unknown file extension ".flags"
```

To run it, you need another part that reads `.flags`, either a bundler plugin or a Node.js loader. McDonnell's essay also says you need that pairing at runtime. So I wrote a deliberately naive loader that hands over every value as a string, and set `dark_mode = off`.

```ts
import { dark_mode, max_items } from "./ui.flags";
const next: number = max_items + 1;
console.log(dark_mode ? "dark" : "light", next);
```

```text
$ tsc -p app --runExternalCode   # exit code 0, no errors
$ node --import ./loader.mjs app/src/index.ts
dark 201
```

The string `"off"` counts as true, hence `dark`. `"20" + 1` is `201`. According to the types, they are a boolean and a number.

I built this example to go wrong. It says nothing about how often such accidents happen in practice. It shows only that `tsc` has no means of noticing this mismatch.

![Sumi holds an off switch and an rc=0 inspection slip while a black blind comes down over the window, making it dark](/images/typescript-content-mapper-flags/en/03-off-but-dark.webp)

## Clearly better than a wildcard declaration

This kind of mismatch is not new. Add one type declaration file with `declare module "*.flags"`, and TypeScript believes it without looking at the contents. So what did Content Mappers change? I compared the two on the same subject.

I deleted the `max_items` line from `ui.flags` and left `index.ts` still using `max_items`.

| Method | Result |
| --- | --- |
| Handwritten declaration file | No errors |
| Mapper | `error TS2305: Module '"./ui.flags"' has no exported member 'max_items'.` |

The declaration file is a one-time promise that "`.flags` files look like this." The mapper reads the file as it is now, every time. That is clear progress. Tools that generate `.d.ts` files can also follow the contents, but they come with generated files to keep somewhere and the chore of regenerating them.

## I fixed the mapper, and the result did not change

Here is something that could trip you up during development. I enabled `incremental` (which reuses earlier results) and changed only the mapper's code, so that it translated `max_items` as a `string`.

There were no errors. The debug output (`TS_CONTENT_MAPPER_DEBUG`) shows that the mapper was called and returned the new translation with `string` in it. The exit code was still 0. Without `incremental`, the same state gives TS2322. Raising the mapper's `version` to 1.0.1 made the error appear with `incremental` too.

The handbook has a note on this. A mapper that does not read configuration from outside is treated as the same mapper even if its implementation changes. So when testing with `--incremental` or `--build`, it says, bump the version or use `--force` or `--clean`. In 7.1.2, however, `tsc -p app --incremental --force` was rejected with `error TS5093: Compiler option '--force' may only be used with '--build'.` The same goes for `--clean`. If you run with `-p`, bumping the version is the reliable way. If you know, it is nothing. If you do not, you will keep suspecting the mapper you already fixed.

## My view

Colin McDonnell calls this feature "a true, first-party plugin system built directly into the TypeScript compiler." I think it is easier to use well if you take it as something smaller. As far as types go, it felt less like a plugin system than like **declaration-file generation moved inside the compiler**. Errors that point into the original file are a benefit that generating declaration files alone could hardly give you. Even so, the limits of the types are the same as with generation. If the generator is right, the types are right. If the generator is wrong, the types are wrong with confidence.

How do you guard against that? McDonnell's essay has half the answer: ship the type side and the runtime side in one package, on top of the same parser, so that types and runtime do not drift apart. For `.flags`, that means one function that decides "`off` is false," called by both the mapper and the loader. My example broke because I had written that rule separately in two places.

The other half is on the user's side. Even with a shared parser, the two will read a file differently if type checking and runtime use different versions of it. And from the outside it is hard to see whether they share one. So I would not settle for "they should be sharing it." I want a way to check.

Concretely, I would add one test. Pass a sample file through both the mapper and the loader, and compare the values written in the translation with the values that come out at runtime. It also keeps watch when you upgrade the mapper. The exit code of `tsc` does not include this comparison.

One more thing: I would think before making `--runExternalCode` a permanent part of your scripts. This blog is built with Astro, and an Astro mapper is on the announcement's list (which includes prototypes and pre-releases). If I adopted it, I would put it in a CI job that does nothing but type-check, and give that job no publishing keys. It looks like a task that only reads types, but it runs programs from your dependencies. Even if you have turned off install scripts, this flag is a separate way in.

## What I have not verified

- Editor behavior. According to the announcement, VS Code requires both workspace trust and permission for content mappers
- Overall behavior when a mapper crashes. One crash gave `error TS18069: The content mapper 'flags-mapper' failed to transform this file.` and exit code 2. The handbook says the file is then treated as an empty TypeScript file, and that after five failures in a single project the mapper is no longer called. I did not test that part
- Speed on a large project

## Sources

- [Announcing TypeScript 7.1](https://devblogs.microsoft.com/typescript/announcing-typescript-7-1/) (Microsoft, 2026-12-17)
- [Content mappers](https://www.typescriptlang.org/docs/handbook/content-mappers/introduction.html) / [Implementing content mappers](https://www.typescriptlang.org/docs/handbook/content-mappers/implementation.html) (TypeScript Handbook)
- [TypeScript's new Content Mapper API is a big deal](https://colinhacks.com/essays/typescript-content-mappers) (Colin McDonnell, 2026-12-20)
- [Implementation PR #4712](https://github.com/microsoft/typescript-go/pull/4712) (Andrew Branch, merged 2026-08-19)
- [content-mapper-sample](https://github.com/DanielRosenwasser/content-mapper-sample) (Daniel Rosenwasser)
