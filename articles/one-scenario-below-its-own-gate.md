---
title: "Spotifyのshuntのベンチマークを読む"
emoji: "🚰"
type: "idea"
topics: ["ai", "llm", "claudecode", "エージェント", "コンテキストエンジニアリング"]
published: true
published_at: "2026-09-10"
source: blog-essay
audience: engineer
---

先に結論だけ書くと、こうです。

> 見出しの90%は、社内の Java モノレポで大きなファイルを読ませた3シナリオの平均です。内訳は README に表で載っています。一方、リポジトリに入っている再現用のシナリオは別物で、ずっと小さく、うち1つは **92行** しかありません。プラグインが門を閉じるのは **350行** からなので、手元で再現を回しても、90%を確かめたことにはなりません。

**訂正（2026年12月25日）：** 公開時は「92行のシナリオが90%の平均に入っている」と書いていました。誤りです。README にある実測の表を見落とし、再現用の `benchmarks.json` を90%の出どころと取り違えていました。関係する節を書き直しました。

## ざっくり言うと

プログラムを書く手伝いをする人工知能（AI）の Claude Code は、大きなファイルを読むと、そのぶん、AI が扱う文章量の単位（トークン）を多く使います。Spotify の技術ブログには、安い別の AI に読ませて要約だけを受け取る追加機能で、この量を約90%減らした、という製品担当者の記事が載りました。

公開されている説明の表では、90%は千行を超える読み込み3件の削減率の平均でした。一方、手元で試し直すために公開された一式は別物で、ずっと小さく、うち1件は92行です。この機能が大きなファイルの読み込みを止めて代わりに働くのは、既定では350行を超えてからなので、この一式を動かしても90%を確かめたことにはなりません。私は機能を動かさず、公開された記事とファイルを読みました。

節約の割合を見かけたら、何を何行読ませた数字なのかを確かめると、取り違えずに済みます。

## この記事について

元記事は Spotify Engineering の [Portal by Spotify cut my Claude Code token usage by 90%](https://engineering.atspotify.com/2026/9/portal-by-spotify-cut-my-claude-code-token-usage-by-90)（2026年9月3日）。[Hacker News で277ポイント、176コメント](https://news.ycombinator.com/item?id=49571465)。

先に3つ、伝わり方を戻しておきます。

**書いたのはエンジニアではありません。** 著者は Dimitri Mazmanov、肩書きは Principal Product Manager です。私が読んだ英語の解説2本はどちらも「a Spotify engineer」と書いていましたが、記事の署名はそうなっていません。原題も "cut **my** Claude Code token usage" と一人称です。会社のアーキテクチャの発表ではなく、**PMが自分の使い方を直した記録**が、エンジニアリングブログに載っている、という形です。

**「Spotifyのエージェント・アーキテクチャ」でもありません。** これは Portal という社内基盤の上に載せた Claude Code プラグイン1本（`shunt`）の話です。Honk や Fleet Management とは別の記事系列です。

**正直な開示。** 私は Portal を持っていないので、プラグインを動かしていません。以下はすべて元記事と、公開リポジトリ [spotify/portal-ai-plugins](https://github.com/spotify/portal-ai-plugins) に**コミットされているファイル**を読んだ結果です。ベンチマークを再実行してはいません。

## 何をするものか、先に3層だけ

構造は素直です。

| 層 | 中身 | 性格 |
| --- | --- | --- |
| Hooks | `PreToolUse` で `Read` を監視。既定350行超で**ブロック** | 強制 |
| Scripts | `bulk-read` / `code-write`。Portal CLI 経由で安いモデルを呼ぶ | 配管 |
| Skills | いつどう呼ぶかを Claude に教える | 助言 |

安いモデル側は Gemini 2.5 Flash、temperature 0.2、`bulk-reader`（読む）と `code-writer`（書く）の2つ。大きなファイルは worker が読んで、Claude には**要約だけ**が返る。原文の表現を借りると、本体は worker に行って **Claude のコンテキストには一度も入らない**。

著者は効かない場所も自分で3つ挙げています。編集は委譲できない（要約に行番号が乗らない）、推論は委譲できない（worker はスレッドセーフのバグを見逃した）、レイテンシは1回10〜30秒で Portal 側の上限が30秒。ここは誠実です。

## 90%の内訳は README にある

元記事にはベンチマークの表がありません。あるのはこの一文だけです。

> Tested against a Java monorepo across four scenarios ... Mean bulk-read savings were around a whopping 90%.

表は、リポジトリの `plugins/shunt/README.md` にあります。16万2千行の Java モノレポで測ったものです。

| シナリオ | 行数 | shunt なし | shunt あり | 削減 |
| --- | --- | --- | --- | --- |
| Single large file | 4,014 | 33,684 トークン | 5,737 トークン | 82% |
| Source + test pair | 7,408 | 75,990 トークン | 4,148 トークン | 94% |
| Multi-file cross-service | 1,281 | 16,221 トークン | 821 トークン | 94% |
| Code-write | 3,667 | 40,614 トークン＋生成分 | 833行をディスクへ | - |

削減率が出ているのは上の3つだけです。だから「4シナリオで平均90%」ではなく、**読む仕事3つの平均**です。82・94・94を足して3で割ると90になります。

率の平均は、小さいケースも大きいケースも同じ重みで数えます。そこで3つのトークン数を合計して計算し直すと、125,895が10,706になり、削減は約91.5%でした。**平均の取り方で盛った数字ではありません。**

ただし、3つとも千行を超える読み込みです。90%は「大きく読むとき」の数字で、ふだんの作業全体が9割安くなるという意味ではありません。

## 手元で再現できるのは、別の小さなセット

リポジトリには `plugins/shunt/evals/benchmarks.json` もあり、`evals/run.sh --benchmark` で回せます（portal-cli の認証が要ります）。名前は似ていますが、中身は README の表と違います。

| # | 名前 | 種類 | 読むファイル | 行数 |
| --- | --- | --- | --- | --- |
| 1 | single-large-file | bulk-read | websocket-handler.ts | 603 |
| 2 | multi-file-cross-read | bulk-read | 上記＋2本 | 695 |
| 3 | source-plus-test | bulk-read | user-service.ts + order-service.test.ts | **92** |
| 4 | code-generation | code-write | — | — |

ファイルは3本とも TypeScript で、リポジトリ全体を検索しても `.java` は1つもありません。社内モノレポを公開できるわけがないので、公開用に作り直したセットと考えるのが自然です。悪意のある話ではありません。

気をつけたいのは3番です。README の「Source + test pair」は7,408行、こちらは36行と56行で合わせて92行。このプラグインが `Read` をブロックし始めるのは既定で350行からなので、**92行を読んでも hook は何も起きません。** 著者自身がその理由を書いています。

> The line threshold exists for this reason, below it the overhead of delegation exceeds the savings.

しきい値より下では、委譲のオーバーヘッドが節約を上回る。このルールに従えば、3番は普段なら委譲しないケースです。`hook-evals.json` の17ケースの1番目も `small-file` という名前で、小さいファイルは通すことをテストで確かめています。

![92行の紙束が350行と書かれた門の下をくぐっていく。門は開いたまま、閂は上がりきっている](/images/one-scenario-below-its-own-gate/01-under-its-own-gate.png)

だから、手元で `--benchmark` を回して90%と違う数字が出ても、元記事の反証にはなりません。近い数字が出ても裏付けにはなりません。**測っている対象が違うからです。** 90%を自分の環境で確かめたいなら、自分の千行超のファイルで測るのが早いと思います。

## v1 も router だった。変わったのは執行力

ここが記事の一番おもしろい部分だと思っています。元記事によれば、**最初のバージョンは CLAUDE.md に書いたルーティングルールでした**。

> It sort of worked: Claude would read the instructions and self-route to Portal. But it had problems. The rules were advisory, not enforced. Claude could ignore them.

「まあまあ効いた」。つまり v1 の時点で router はもう存在していた。v2 で変わったのは**ルーティングの賢さではなく、無視できるかどうか**です。お願いが、閂になった。

これは、少し前に読んだ Anthropic 公式の話と同じ場所を指しています（[私の記事](https://meikocho1.github.io/blog/claude-official-cost-down)）。あちらは、モデルの世代が上がると古い指示が合わなくなる、という話でした。こちらは、指示は無視されうるという問題に、**指示をやめて hook にした**という答えを出しています。原因は違いますが、どちらも「書いた指示がそのまま効き続けるとは限らない」と言っています。

![CLAUDE.mdと書かれた紙の貼り紙の横に、実際に落ちてくる門。紙のほうはめくれている](/images/one-scenario-below-its-own-gate/03-a-note-and-a-latch.png)

## 「これ subagent では」への答えが、7月の issue にある

HN のコメントには、こういう反応がありました。

> This does seem to just be a subagents implementation.

> Pretty sure claude code already delegates reading a large codebase to haiku subagents.

私も最初そう思いました。ただ同じスレッドに、確認できる反証がありました。`anthropics/claude-code` の [issue #72940](https://github.com/anthropics/claude-code/issues/72940)（2026年7月1日、クローズ済み）のタイトルはこうです。

> [DOCS] Sub-agents page still says the built-in Explore agent uses Haiku; v2.1.198 has it inherit the main model

**組み込みの Explore サブエージェントは、もう Haiku ではありません。** v2.1.198 から親モデルを継承します（上限は Opus）。ドキュメントだけが Haiku のままだった、という報告です。

つまり「Claude Code はもう安いモデルに委譲している」は、**7月の時点で成り立たなくなっていた**。Opus で走らせていれば Explore も Opus で走る。読むだけの仕事に、フロンティアモデルの値段を払っている。shunt が埋めているのはこの穴です。

そしてこれは、HN の別のコメントが書いていたとおり、Explore エージェントを安いモデルに固定するだけでも埋まります。プラグイン1本を入れるより先に、そこを見たほうがいい人は多いはずです。

## 私の見解

この記事の価値は 90% ではなく、**「読む」と「決める」を別々の予算にした**ことだと思っています。

これまでコンテキスト削減の話は、だいたい「入れる量を減らす」でした。Uber が MCP ツール1,000個をコンテキストから追い出した話も、`/compact` の話もそうです。今回のは違って、**量は減らしていません**。README の例なら、33,684トークン分のファイルはどこかで読まれています。読んだ場所が変わっただけです。高い机の上から、安い机の上に移った。

だから効果は「どれだけ減らしたか」ではなく、**高い机の上に何を残したか**で測るべきだと思います。元記事が「編集は委譲できない、推論は委譲できない」と早めに線を引いているのは、たぶん著者が同じことを考えたからです。あの3つの制限は失敗談ではなく、**高い机に残すものの定義**です。

![窓口の向こうへ大きな紙束を押し込み、戻ってくるのは小さなカード1枚](/images/one-scenario-below-its-own-gate/04-a-bale-in-a-card-out.png)

もう1つ。momo5502 の監査を思い出しました（[私の記事](https://meikocho1.github.io/blog/subagent-isolation-costs-duplication)）。あちらは、サブエージェントが隔離されているせいで同じファイルを何度も読み直し、結局トークンを損した、という2GBのログの分析でした。今回の元記事の「編集は委譲できない。編集が要るなら該当箇所を自分で読み直す」は、**まさにその重複読みの請求書**です。著者はそれを認めて、targeted read を通す穴を hook に空けている。同じ問題に、片方は「切った」、片方は「穴を空けた」。

## 1つだけ持ち帰るなら

**パーセントで報告された節約を見たら、何を何行読ませたときの数字かを確かめてください。** 今回の90%は、千行を超える読み込み3件の平均でした。公開されている再現用のセットは、それとは大きさも言語も違います。私は最初その2つを取り違えました。同じリポジトリに置いてあっても、同じ測定とは限りません。

## 出典

- Dimitri Mazmanov（Principal Product Manager）, [Portal by Spotify cut my Claude Code token usage by 90%](https://engineering.atspotify.com/2026/9/portal-by-spotify-cut-my-claude-code-token-usage-by-90), Spotify Engineering、2026年9月3日
- [spotify/portal-ai-plugins](https://github.com/spotify/portal-ai-plugins) — `plugins/shunt/` の README、`evals/benchmarks.json`、`evals/hook-evals.json`、`evals/run.sh`、`evals/fixtures/`
- [Hacker News のスレッド](https://news.ycombinator.com/item?id=49571465)（277ポイント / 176コメント、2026年9月4日）
- [anthropics/claude-code issue #72940](https://github.com/anthropics/claude-code/issues/72940)（2026年7月1日）

再現用セットの行数は、上記リポジトリの `main` ブランチのファイルを2026年9月10日に取得して数えたものです。README の表は2026年12月25日に確認しました。元記事は「エンジニアリングリーダーの4分の1が、開発者1人あたり月$200〜$500をトークンに使っている」「2028年にはAIコーディング費用が開発者の平均年収を超える見込み」とも書いていますが、私は裏を取っていないので使っていません。
