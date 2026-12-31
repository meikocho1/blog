---
title: "pstack のコマンドを場面別に訳した"
emoji: "🗂️"
type: "idea"
topics: ["ai", "claudecode", "エージェント", "スキル"]
published: true
published_at: "2026-12-07"
source: blog-essay
audience: engineer
---

12月1日に「[pstack の手引きと README を読み比べた](/articles/pstack-what-it-is)」を書いたとき、各スキルの SKILL.md は読んでいませんでした。今回は読みました。pstack のコマンドを、日本語で引けるようにするためです。

README には36個のコマンドの表があります。その表のすぐ上で、入口のコマンド `/poteto-mode` についてこう書いています。

> runs most of these for you when a step needs them (`why`, `architect`, `arena`, `swarm`, `interrogate`, `unslop`, `no-comments`, `technical-writing`, `tdd`, and the principles). the table below is for when you want one directly
>
> （手順が必要としたときに、これらのほとんどを代わりに実行する（why、architect、arena、swarm、interrogate、unslop、no-comments、technical-writing、tdd、そして原則）。下の表は、どれかを直接使いたいときのためのものだ。）

先に結論だけ書くと、こうです。

> 36個のうち13個は、`/poteto-mode` が作業の途中で直接呼ぶコマンドです。名前を覚えて自分で打つのは、主に残りの23個で、こちらは場面別に並べれば引けます。README の表にはこの区別の列が無いので、訳すときに足しました。利用者の言葉をきっかけに AI が自分で読み込むコマンドは、`/setup-pstack` の1個だけです。

---

## ざっくり言うと

pstack は、AI にプログラムを書かせるときの進め方を束ねた道具箱です。Cursor という会社のエンジニア、poteto さんが作りました。道具は、`/` で始まる短い呼び出しの言葉（コマンド）で使います。数えると36個あり、説明はすべて英語です。

36個を上から覚える必要はありません。そのうち13個は、入口のコマンドである `/poteto-mode`（丁寧に進めてほしい作業の頭に付ける一言）が、作業の途中で必要になったときに自分で使います。残りの23個は、主に人が名前を覚えて打つものです。説明書の一覧表は、この2種類を分けずに並べています。

この記事では、36個の説明を日本語に訳し、「`/poteto-mode` が使うもの」と「人が打つもの」に分けて、使う場面ごとに並べ直しました。pstack の文書によると、人の頼みごとの文面をきっかけに、AI が自分からコマンドの手順書を開いて使うのは、最初の設定用の1個だけです。ほかは、人が名前を打ったときか、`/poteto-mode` が途中で開いたときに使われます。だから、名前と使いどころを日本語で引ける表が要ります。

## この記事について

読んだのは、`cursor/plugins` リポジトリの pstack です。版は v0.15.51、2026年12月7日に取得した main の先頭（コミット dc596cc）。スキルは60個あり、うち24個は `principle-` で始まる原則で、残りの36個が README の表に載っているコマンドです。

README、`/poteto-mode` と `/poteto-help` の SKILL.md、ガイドの2ページ目と10ページ目、Claude Code 用の対応表（リポジトリではアダプタと呼ばれている文書）は全文を読みました。60個の SKILL.md は、全部について冒頭の設定欄（frontmatter）を読み、本文は語を検索しただけです。22個のプレイブック（作業の型ごとの手順書）も、スキル名が出てくる行を拾っただけで、通読はしていません。ガイドの残り8ページは読んでいません。

pstack は、いまは手元の Claude Code に入っています（12月1日の記事では「入れていません」と書きました）。ただ、入っている版は確かめていません。この記事のためにコマンドを実行してもいません。以下は、文書とファイルを読んで数えた範囲の話です。数は自分で数えたもので、数え方はそのつど書きます。

コマンド名は Cursor での形（`/how`）で書きます。Claude Code では前に `pstack:` が付き、`/pstack:how` になります。

## 36個のうち13個は /poteto-mode が呼ぶ

README の括弧書きに出てくるコマンドは9個です。`/poteto-mode` の SKILL.md を読むと、「こういうときはこのスキル」という対応が並んでいます。

> Code → name the data shape first. Across a function boundary → **architect**. Fan-out → **swarm**. Bakeoff → **arena**. Contested design → **interrogate**.
>
> （コードなら、まずデータの形に名前を付ける。関数の境界をまたぐなら architect。手分けするなら swarm。比べて選ぶなら arena。設計に異論があるなら interrogate。）

同じ並びには、README の括弧に無い名前もあります。測った数字が出たら `benchmark-checklist`、長い作業や人が見ていない作業なら `show-me-your-work`。合うプレイブックが無い作業は `figure-it-out` に回す、とも書いてあります。22個のプレイブックの中では、Bug fix が `why` と `tdd` を、Autopilot-full が報告のところで `ketchup` を呼びます。

SKILL.md とプレイブックの両方から名前を拾うと、13個になりました。README の括弧の9個に、`benchmark-checklist`、`show-me-your-work`、`figure-it-out`、`ketchup` の4個が加わります。

| コマンド | README の説明の訳 | `/poteto-mode` が呼ぶ場面 |
| --- | --- | --- |
| `/architect` | 関数の境界をまたぐコードを書く前に、呼び出し側の使い方・型・モジュールの形を先に決めたいとき。 | 関数の境界をまたぐコードを書くとき |
| `/arena` | 同じことを N 個の並列の試みにやらせて、それぞれのいちばん良い部分を取りたいとき。 | 候補を比べて選ぶとき |
| `/swarm` | 別々の区分や競争に N 個の並列ワーカーを割り当てて、1つにまとめた報告が欲しいとき。 | 手分けして並列に進めるとき |
| `/interrogate` | 差分があって、違うモデルたちにそれを壊しにかからせ、実行で証明された指摘だけを残したいとき。 | 設計に異論があるとき |
| `/unslop` | 文章を整えるとき。AI らしい癖を取り除く。 | 文章を書くとき（返信も含む） |
| `/technical-writing` | 文書・RFC・README・PR の説明・コミットメッセージのための、層になった文書の基準（Diátaxis + Google developer style + STE + Global English）。 | 文書、PR の説明、コミットメッセージを書くとき |
| `/no-comments` | レビューの前にコメントを剥がす。Comment Sicko を起動し、受け入れた指摘を直し、コメントが主張している制約にはコードでの表し方を提案する。 | レビューに出す前 |
| `/benchmark-checklist` | ベンチマークを走らせた、または高速化や劣化を測ったとき。報告したりそれをもとに動いたりする前に、その数字を吟味する（上限を決めているもの、チューニング、エラー、繰り返しの実行、端から端までで意味があるか）。 | 自分で測った数字が出たとき |
| `/show-me-your-work` | あとで見直せる判断の記録が欲しいとき。判断を、コミットできる TSV に記録する。 | 長い作業、人が見ていない作業 |
| `/figure-it-out` | 付属のプレイブックがどれも合わないとき。その作業のために、厳密で監査できるプレイブックを設計する。 | 大きい作業、横断的な作業、人が見ていない作業、合うプレイブックが無い作業 |
| `/why` | なぜこう作られたのかを知りたいとき。コードではなく記録から答える。それを入れたコミットと PR の議論、その後の変更をたどり、跡が薄ければほかの情報源も使う。作者が書いたことを引用し、自分の推測には印を付け、記録からは答えられないことを言う。 | Bug fix で原因を絞るとき（過去の変更の履歴）、Investigation で動機を問われたとき |
| `/tdd` | バグを直していて、安く回せるローカルのテストがあるとき。先に落ちるテストを書き、それから直す。 | Bug fix で、安く回せるローカルのテストがあるとき |
| `/ketchup` | このチャットで、自分の最後のメッセージ以降に何が変わったかを、平易な言葉と小さな図で知りたいとき。自分の判断を待っている項目をすべて並べ、返信だけで決められるようにする。そのぶん返信が長くなっても。 | Autopilot-full の報告 |

3列目は、`/poteto-mode` の SKILL.md とプレイブックから私が拾ったものです。README の表にこの列はありません。

13個は、直接打つこともできます。README も `/interrogate review this pr.` のような例を載せています。ただ、ガイドの10ページ目は、`/poteto-mode` に頼むときにスキルの名前を並べることを、落とし穴の1つ目に挙げています。

> "use /architect then /arena then /interrogate" reorders steps the playbook already sequences. State the goal and constraints. Name a skill only to override a default.
>
> （「/architect を使って、次に /arena、次に /interrogate」と書くと、プレイブックがすでに並べている手順の順番を入れ替えてしまう。目標と制約を述べること。スキルの名前を出すのは、既定を上書きしたいときだけ。）

例に出てくる3つは、どれも13個の側です。

![机の上に、赤字で「36」と書かれたカードの束がある。束から橙の矢印が「13」と書かれた箱へ、青の矢印がすみの手元の「23」へ伸びている。箱からは、じゃがいも形の小さなロボットが自分でカードを取り出している。すみは扇のように持ったカードから、自分の手で1枚を抜いている](/images/pstack-commands-in-japanese/01-two-trays.png)

## 自分で打つ23個は場面で引く

残りの23個は、`/poteto-mode` の SKILL.md にもプレイブックにも、呼び出し先としては出てきません（`/setup-pstack` だけは、設定を書くコマンドとして名前が出ます）。使いたければ、基本的には自分で打ちます。

ただし、数えたのは `/poteto-mode` の SKILL.md とプレイブックが直接名指しするものだけです。呼ばれた先が、さらに別のスキルを使うことはあります。`/interrogate` は意図の言い直しに `in-your-own-words` を使い、`/teach` は how と why を走らせます。原則の type-system-discipline は、TypeScript の構文については `typescript-best-practices` を見るよう案内しています。その先までは追っていません。

README の表は36個を1列に並べているので、場面で分け直しました。分け方は私のものです。説明は README の「use it when」の列を、省かずに訳しています。

### 入口と設定

| コマンド | README の説明の訳 |
| --- | --- |
| `/poteto-mode` | 自明でない作業すべての、既定の入口。 |
| `/poteto-help` | pstack が初めてのとき、またはどのスキル・プレイブック・原則が合うか分からないとき。やろうとしていることを聞き出し、その部分に答え、打ち込むプロンプトを渡す。`/poteto-help` と打ったときだけ動く。 |
| `/setup-pstack` | 役割ごとに pstack が使うモデルを選びたいとき。使えるモデルを検出して、設定用のルールを書く。 |

### 頼む前に、頼みごとの言葉を整える

| コマンド | README の説明の訳 |
| --- | --- |
| `/in-your-own-words` | 始める前に、エージェントに自分の目標と問題を言い直させたいとき。`/in-your-own-words` と打ったときだけ動く。 |
| `/sharpen` | 送る前のプロンプトを、大きくではなく深くしたいとき。一流の専門家なら頼まれなくてもやること、出発点にする生の材料、その手法と道具、結果が正しいことを外から確かめる手段を挙げる。書き直したプロンプトを返す。そのプロンプトは、実験で決着がつく選択は試作するようエージェントに求め、製品や好みの選択は自分に残す。作業そのものはしない。`/sharpen` と打ったときだけ動く。 |
| `/reframe` | 作っているものの名前が分からず、エージェントにはっきり頼めないとき。自分のファイルと自分の言葉から始める。それが複数の問題を指しうるなら、ありうる2〜3個を、見分けるしるしと一緒に並べ、いちばんありそうなものを選ぶ。次に専門用語を8〜12個、作るものをどれだけ変えるかの順に出す。それぞれを、自分の説明のどの部分を指すかと、リンクを確かめた実在のプロジェクトに結びつける。同じ問題を別の名前で解いた隣の分野2〜3個からも用語を借り、たとえがどこで破れるかを言い、最後に新しい言葉で説明を書き直す。`/reframe` と打ったときだけ動く。 |

### コードを理解する

| コマンド | README の説明の訳 |
| --- | --- |
| `/how` | サブシステムがどう動くかを、順に案内してほしいとき。 |
| `/teach` | 変更やサブシステムを、要約してもらうのではなく本当に理解したいとき。how と why を走らせ、図を1枚ずつ積み上げながら、平易な1つの説明にまとめる。 |

理由を聞く `/why` は13個の側にありますが、単独で打つ例（`/why is this feature flag not on yet?`）も README に載っています。

### 離れていた作業に追いつく

| コマンド | README の説明の訳 |
| --- | --- |
| `/recall` | 作業を始める、または再開するとき。ある話題についての直近の文脈を、自分のチャット履歴と共有の記録から組み立て直し、今の状態の短いまとめとして受け取る。 |
| `/ketchup-video` | `/ketchup` の報告を、字幕つきの短いスライド動画で受け取りたいとき。自分の判断を待っている項目は、動画の下に文字で出る。 |
| `/bro` | 直前のメッセージを、専門用語なしのふつうの言葉で言い直してほしいとき。 |

### 変更を点検する

| コマンド | README の説明の訳 |
| --- | --- |
| `/blast-radius` | 小さく見える変更が、ほかに何を壊しうるか知りたいとき。その変更が安全だと言える根拠の1点を、主張するのではなくコードを実行して証明する。 |
| `/typescript-best-practices` | TypeScript を読む、編集するとき。type-system-discipline の原則を、構文のレベルに落とす。 |

### 検証の仕組みを作る、保つ

| コマンド | README の説明の訳 |
| --- | --- |
| `/create-verification-skill` | プロジェクトに、アプリの振る舞いを証明するスクリプト化された手段が無いとき。機能マップつきの、プロジェクト専用の検証スキルを生成する。言語やプラットフォームは問わない。 |
| `/maintain-verification-skill` | 検証スキルの機能マップが、アプリとずれてきたとき。ソースを読む一巡と、実物を通す1回の確認を行い、証明できた修正を多くても1つの PR にまとめる。 |
| `/create-formal-verification-skill` | 競合、リトライ、状態機械、パーサ、unsafe なコードを壊すケースに、テストが届かないとき。合った道具で性質を1つ検証し、変更のたびに確かめ直すプロジェクト専用のスキルを生成する。 |
| `/maintain-formal-verification-skill` | 形式検証の対象になっているコードが、前回の確認のあとで変わったとき。モデル・ハーネス・性質をコードに合わせて更新し、もう一度走らせ、失敗のそれぞれが検証側のずれなのか、コードのバグなのかを言う。 |
| `/statechart` | 振る舞いや証明の持ち主が、仕様を読むのではなく目で見る必要があるとき。TLA+ のモデルか Lean 4 の証明を検査し、Mermaid の図にして、規則の破れや未証明の穴に印を付け、それぞれへの最短経路を示す。 |

`/poteto-help` の SKILL.md によると、create の2つは、プロジェクトにまだ無ければ `/setup-pstack` が最後に1回ずつ「作りますか」と持ちかけてきます。

### 自分用に育てる

| コマンド | README の説明の訳 |
| --- | --- |
| `/automate-me` | 自分の実際の働き方から下書きした、自分専用の `-mode` スキルが欲しいとき。 |
| `/reflect` | 長い作業が片付いて、そのやり方をスキルの編集として残したいとき。 |
| `/correct` | 同じ間違いでエージェントを何度も直しているとき。履歴から間違いの型を掘り出し、それぞれを、効く中でいちばん上の層（まずアーキテクチャ、次に型・lint・CI、次にテスト、文書は最後）で直し、規則と、それを強制しているものを対にした表を保つ。 |
| `/no-prose` | エージェント向けの markdown の膨らみを削りたいとき。文書・ルール・スキルを棚卸しし、強制できる主張はコード・型・lint・テストに置き換え、死んだ文章を消し、残った文のうち目隠しのアブレーション（訳注: その文を抜いた版と、どちらがどちらか伏せて比べる試験）に落ちたものを捨てる。 |

### それ以外

| コマンド | README の説明の訳 |
| --- | --- |
| `/make-bot-ui` | ボタンを押すと webhook 経由で Grok Bot を起こすページやダッシュボードが欲しいとき。送信キーの受け渡しと Tailscale も扱う。 |

## 紛らわしい6組

名前が似ているもの、役割が隣り合うものは、`/poteto-help` の SKILL.md が「Close calls」（きわどい使い分け）として6組まとめています。訳します。

- `/how` はコードが何をするかを説明する。`/why` は理由を説明する。`/teach` は片方か両方を走らせ、結果を平易に説明する。
- `/arena` は全ワーカーに同じ依頼を渡し、いちばん良い部分を合わせる。`/swarm` は仕事を区分か競争に分け、1つの報告を返す。
- `/interrogate` は差分をレビューする。`/blast-radius` は差分の外で壊れるものを探し、その変更が安全だと言える1点を証明する。
- `/recall` は最近の複数のチャットをまたいで文脈を組み立て直す。`/ketchup` が扱うのは、このチャットの、自分の最後のメッセージ以降だけ。特定のチャットやブランチの再開は、Session pickup のプレイブック。
- `/figure-it-out` は厳密な実行を1つ設計する。Autonomous run のプレイブックは、1つの作業を終了条件まで走らせる。
- `/correct` は繰り返されるエージェントの間違いから始めて、直し方を仕組みに埋め込む。`/no-prose` は既存の文書・ルール・スキルを上から監査し、目隠しのアブレーションに落ちた文章を消す。

![すみが、同じ形の2つの扉のあいだに後ろ向きで立ち、左の取っ手を握ったまま右の扉にも手を伸ばしている。左の扉の上には青字で「/how」、中には歯車とベルトの仕掛け。右の扉の上には橙字で「/why」、中にはカレンダーと積み上がった書類。足元の黒猫は右の扉を見ている](/images/pstack-commands-in-japanese/02-how-or-why.png)

## プレイブックにはコマンドが無い

22個のプレイブックは、スキルではありません。`/poteto-help` の SKILL.md の説明です。

> Playbooks are step lists inside `/poteto-mode`, not skills, so they have no slash command.
>
> （プレイブックは `/poteto-mode` の中にある手順のリストで、スキルではない。だからスラッシュコマンドが無い。）

`/poteto-mode` のあとに作業を説明すれば、合うものが選ばれます。名指しする言い方も、同じ文書に載っています。英語の決まり文句なので、原文のまま並べます。

| 言い方 | 選ばれるプレイブック |
| --- | --- |
| "babysit this pr"、"check on pr 123" | Babysit |
| "land the stack" | Shipping |
| "take over this branch" | Session pickup |
| "pause safely" | Pause safely |
| "full autopilot on this queue" | Autopilot-full |
| "autopilot, don't merge" | Autopilot-stack |
| "run the eval playbook" | Eval |

Babysit は PR をマージできる状態まで持っていって、そこで止まります。merge、land、ship のどれかを頼まない限り、マージはしません。同じ文書は、`/poteto-mode` を付けずに "babysit this pr" と言うと、同じ用途の Cursor 自身のスキルが始まることがある、とも注意しています。日本語で同じ意味のことを言って同じプレイブックが選ばれるかは、試していないので分かりません。

22個の一覧は、README の表の訳です。

| プレイブック | README の説明の訳 |
| --- | --- |
| investigation | 読むだけの問い。x はどう動くのか、y はなぜこう作られたのか、本当にそうなのか。 |
| bug fix | 不具合を再現し、根本原因を突き止め、実行時の証拠つきで直す。 |
| perf | 測定された遅さをたどり、基準値に対して改善する。 |
| hillclimb | 1つの指標を、目標に向けて科学的に上げ続ける。仮説を回して前後を測り、採用した改善ごとに1コミット。 |
| runtime forensics | 動いている最中の症状（リーク、アイドル時の CPU の空回り、表示の乱れ）を、計装から診断する。 |
| trace forensics | 採取済みのプロファイル（cpuprofile、trace、spindump、ヒープスナップショット）を診断する。 |
| feature | 新しい振る舞い、または振る舞いの変更。名前を付けたデータの形から組み立てる。 |
| refactoring | 振る舞いを保ったまま、構造や形を変える。 |
| prototype | 設計や振る舞いの判断を安く下すため、または経験的な分かれ道を観察で決着させるための、使い捨ての試作。 |
| visual parity | 2つの実装のあいだで、UI をピクセル単位で一致させる。 |
| authoring a skill | SKILL.md を書く、編集する。 |
| eval | スキルやプロンプトの変更がエージェントの振る舞いをどう変えるかを、目隠しで試す。 |
| babysit | PR やスタックを、マージできる状態まで持っていく。コンフリクト、レビューのスレッド、CI。 |
| shipping | グリーンのスタックを独立に検証し、検証済みで連続している範囲を下から順に取り込む。既定は GitHub 経由、使えるなら origin 経由。 |
| autonomous run | 長い作業を、止まらずに完了まで走らせる。 |
| autopilot-full | 独立した PR 群を、PR ごとに担当を1つ置いてマージまで走らせる。コードが仕上がった時点の先頭を swarm が検証し、その後パッチが変わるたびに新しく確認する。 |
| autopilot-stack | マージ抜きの autopilot-full。PR を作って検証し、レビューと取り込みは人がする。PR を別の PR の上に積むのは、その PR を土台にしているときだけ。 |
| session pickup | 前のエージェントのやりかけの作業を、再開する、または引き継ぐ。 |
| pause safely | やりかけの作業を、あとで再開できるようにきれいに中断する。 |
| multi-phase plan | 複数のフェーズや、積み重ねた PR にまたがる作業。 |
| worktree cleanup | マージ済みや放棄された worktree と、古い iOS シミュレータを片付けて、ディスクを空ける。安全確認つき。 |
| opening a pr | 小さく順序立てたコミットから、Conventional Commits 形式のタイトルとブリーフィング形式の本文で、レビューに出せる PR を開く。ほかのすべてのプレイブックの最後に呼ばれる。 |

## 原則は打たずに名前で呼ぶ

24個の原則も SKILL.md を1つずつ持っていて、`/principle-prove-it-works` のように打てば読み込めます。ただ、`/poteto-help` の SKILL.md は、利用者が原則を直接呼ぶことはまれで、名前で舵を取る、と書いています。例は "apply prove it works. show me the real output." です。

名前を言うには、名前を知っている必要があります。24個を README の表から訳しておきます。グループ分けも README のものです。

| 原則 | グループ | README の規則の訳 |
| --- | --- | --- |
| laziness-protocol | core（中核） | 消す方向と、問題を解く最小の変更に寄せる。 |
| foundational-thinking | core | ロジックを書く前に使う。中心になる型とデータ構造を選ぶとき、土台作りと機能作りの順番を決めるとき、並行して動くもの同士が何を共有するかを問うとき。データ構造を正しくして、その先のコードが自明になるようにする。 |
| redesign-from-first-principles | core | その要求が初日からの前提だったかのように設計し直す。あとから継ぎ足さない。 |
| attack-the-premise | core | 同じ前提に立つ修正が2つ以上、同じ関門で失敗したときに使う。その前提を書き出し、それを仮定する次の修正を書く前に、直接試す。 |
| subtract-before-you-add | core | まず死んだ重り、重複した検証、スタブへの参照を取り除き、単純になった土台の上に作る。 |
| minimize-reader-load | core | 問いと答えのあいだの層の数と、読み手が頭に抱える隠れた状態を数える。呼び出し元が1つだけのラッパーは畳み、可変な範囲を縮める。 |
| outcome-oriented-execution | core | フェーズの境界がはっきりした、計画的な書き直しや移行で使う。目標のアーキテクチャに収束させる。使い捨ての互換コードで、途中の状態をなめらかに保とうとしない。 |
| experience-first | core | 実装の都合より、使う人の喜びを選ぶ。粗い機能を多く出すより、磨いた機能を少なく出す。 |
| exhaust-the-design-space | core | 決める前に、競合する試作を2〜3個作って、並べて比べる。 |
| build-the-lever | core | まとまった量の作業に限らず、自明でない作業すべてに使う（編集、移行、分析、確認）。手でやる代わりに、それを行う、または証明する道具（codemod、スクリプト、ジェネレータ、サブエージェントが従うスキル）を作る。その道具が、レビュアーがもう一度走らせられる成果物になる。 |
| model-the-domain | architecture（設計） | 散らばった条件分岐ではなく、構造でドメインを表す。 |
| boundary-discipline | architecture | 検査はシステムの境界（CLI、設定、ネットワーク、外部 API）に集める。内側の型は信頼し、業務ロジックは純粋関数に保つ。 |
| type-system-discipline | architecture | 不正な状態を表現できなくする。意味を持つプリミティブにはブランドを付け、外部のデータは境界でパースし、場合分けは網羅し、型は正となるスキーマから導く。 |
| make-operations-idempotent | architecture | 前回の実行が途中まで進んでいても、同じ最終状態に収束させる。 |
| migrate-callers-then-delete-legacy-apis | architecture | 互換レイヤを残さず、呼び出し元の移行と古い API の削除を同じ波で行う。 |
| separate-before-serializing-shared-state | architecture | まず共有そのものを無くす。構造的に直列化するのは、書き手が1つであることが本当の不変条件であるときだけ。 |
| prove-it-works | verification（検証） | 作業を終えたあと、完了と言う前に使う。代わりのものや自己申告や「コンパイルは通る」ではなく、本物で確かめる（機能を動かす、実際の値を読む、差分を見る）。 |
| fix-root-causes | verification | 症状のそれぞれを、システムが最初におかしくなった場所までさかのぼり、そこで直す。ガードが修正と言えるのは、それが扱う状態が正当なときだけ。 |
| sequence-verifiable-units | verification | 複数の手順にまたがる作業（一斉の書き換え、移行、似た編集の連続）と、コミットや PR の積み方に使う。作業を、それぞれ検証できる状態で終わる小さな単位に分け、次へ進む前に1つずつ確かめ、並び順そのものがレビュアーへの証明になるように届ける。 |
| test-behavior-not-implementation | verification | テストを書く、変える、残すときに使う。コードを使う側から観察できることを検証する。そうすれば、その振る舞いが壊れたときに落ち、内部だけが変わったときは通り続ける。 |
| explain-the-number | verification | 自分で測った数字（高速化、劣化、スループット、レイテンシ、eval の結果）を、信じる、報告する、それをもとに動く前に使う。何がその数字の上限を決めているかを突き止め、思っているのとは別の仕事を測っていた可能性をつぶす。 |
| guard-the-context-window | delegation（委任） | かさばるものはサブエージェントに回す。メインのスレッドには、生の中身ではなく要約を置く。 |
| never-block-on-the-human | delegation | 進めて、結果を見せ、人にはあとから軌道修正してもらう。確認を取るのは、取り返しのつかない操作だけ。 |
| encode-lessons-in-structure | meta（メタ） | 規則を、文章を足すのではなく、lint・メタデータのフラグ・実行時チェック・スクリプトとして埋め込む。 |

## 頼みごとの言葉から読み込まれるのは1個だけ

60個の SKILL.md の設定欄を数えると、59個に `disable-model-invocation: true`（AI からの起動を止める指定）があります。無いのは `setup-pstack` だけです。`/poteto-help` の SKILL.md も同じことを書いています。

> Installing changes nothing until the user invokes a skill. Only `/setup-pstack` loads from the user's words.
>
> （インストールしても、利用者がスキルを呼び出すまでは何も変わらない。利用者の言葉から読み込まれるのは `/setup-pstack` だけだ。）

同じ文書の別の箇所には、ほかのスキルは利用者が打ったときか `/poteto-mode` が実行したときに読み込まれ、`/poteto-mode` も全部のスキルを実行するわけではない、とあります。

この記事の下書きは Claude Code に手伝わせました。そのセッションで AI に渡っていたスキルの一覧のうち、pstack のものは `pstack:setup-pstack` の1行だけでした（AI 自身の報告です）。ほかの59個は、一覧に出てきません。

1つだけ、確かめられなかったことがあります。`typescript-best-practices` の設定欄には、`disable-model-invocation: true` のほかに `paths`（対象ファイルの指定。`.ts` と `.tsx`）があります。TypeScript のファイルを触ったときにこれがどう働くのかは、分かりません。

では `/poteto-mode` は、どうやって13個を呼ぶのか。Claude Code 用の対応表は、別の pstack スキルを実行する手順を「その SKILL.md を Read して従う」としていて、理由をこう添えています。

> The `Skill` tool refuses most pstack skills.
>
> （`Skill` ツールは、pstack のスキルのほとんどを拒否する。）

人が `/pstack:poteto-mode` と打って初めて入口の文書が読み込まれ、その文書の指示で、ほかのスキルのファイルが順に読まれていく、という順番です。

Claude Code に入るのは、リポジトリの `harness/pstack/claude-code/` にある生成物です（マーケットプレイスの定義がそこを指しています）。元の `pstack/skills/` と1ファイルずつ比べると、36個のコマンドのうち22個には「先に対応表を読むこと」という1行が足されていて、14個は1文字も変わっていませんでした。変わっていない14個は、`benchmark-checklist`、`blast-radius`、`bro`、`correct`、`in-your-own-words`、`ketchup`、`ketchup-video`、`reframe`、`sharpen`、`statechart`、`tdd`、`typescript-best-practices`、`unslop`、`why` です。

生成スクリプトがこの1行を足すのは、Cursor のツール名・モデル名・パスなどの語か、ほかの pstack スキルへの名指しを含むスキルです。だから14個は、スクリプトが追っている Cursor 固有の語を1つも含まないスキル、ということになります。Claude Code でそのまま動く、とまでは言えません。たとえば `/statechart` は TLA+ のモデルや Lean 4 の証明を検査するスキルなので、その道具は別に要るはずです。

Cursor にしか無い機能の扱いも、対応表に書いてあります。Cursor Automations を使う手順は、返信に1行の断り書きを残して飛ばす。Bugbot のコメントは、ふつうのレビューのスレッドとして扱う。サブエージェントを起動するときの `environment: "cloud"` という指定は、worktree（作業用に切り出した別のフォルダ）での隔離に読み替える。クラウドエージェントそのもの（その管理画面の状態や、専用のマシン）が要る手順は飛ばす。生成スクリプトと同じ検索語でスキルのフォルダを調べると、当たったのは `/make-bot-ui`（webhook の宛先が Cursor Automations の URL）と、プレイブック3つ（Babysit は Bugbot、Shipping と Autopilot-full は Cursor のクラウドエージェント）、Bugbot の指摘の扱い方を書いた `/poteto-mode` の参照文書、それに説明として触れている `/poteto-help` でした。`/swarm` はワーカーを `environment: "cloud"` で起動する指示になっているので、worktree に読み替えられる側です。

モデルも読み替えられます。README によれば、レビューの合議の既定は Fable 5.2、Opus 5.5、Gemini 4 Neon の3席です。対応表は Gemini の席を「モデルを指定しない」、つまりセッションのモデルで動かす、に読み替えます。私の `~/.claude/rules/pstack-models.md` でも、`arena runners` と `interrogate reviewers` の3席目は `inherit-parent`（親のモデルを引き継ぐ）になっていました。README は `/interrogate` を「違うモデルたちに壊しにかからせる」と説明していますが、セッションのモデルが Anthropic のものなら、Claude Code では3席とも Anthropic のモデルになります。

![たくさんの押しボタンが並んだ台に透明なドームがかぶせてあり、赤字で「59」と書いてある。すみはドームの丸い穴から腕を入れて、中のボタンを1つ押している。ドームの外には覆いの無いボタンが1個だけあり、横に青字で「1」。小さなロボットがそのボタンを指さしている](/images/pstack-commands-in-japanese/03-one-open-button.png)

## 私の見解

README の表が引きにくいのは、英語だからというより、列が足りないからだと私は考えています。

表は36行が同じ重さで並んでいます。括弧書きを読めば「ほとんどは `/poteto-mode` が実行する」と分かりますが、どの行がそうなのかは、行を見ても分かりません。括弧の9個も全部ではなく、SKILL.md まで読むと13個でした。括弧は例を挙げただけなのかもしれません。それでも、表だけを訳して渡された人は、36個すべてを「自分が選んで打つもの」として読むはずです。そうなると、`/poteto-mode` のプロンプトに13個の名前を並べて、ガイドが1つ目に挙げる落とし穴に入りかねません。

だから日本語にするとき、訳文より先に「誰が呼ぶか」の列を足しました。13個の表は、実用上は「`/poteto-mode` に頼むときに書かなくていい名前の一覧」です。

もう1つ。pstack の説明文（description）を読むのは、AI ではなく人です。

ふつうのスキルは、説明文を AI が読んで、使うかどうかを自分で決めます。pstack は59個でそれを止めています。`architect` の説明文には「Use for /architect, 'architect this', 'design this', or non-trivial work where jumping to code would lock in the wrong shape.」と、起動の言い回しと使いどころが書いてありますが、少なくとも私の Claude Code のセッションでは、AI はその説明文を一覧として受け取っていません。「design this」と言っても、それだけでは architect は読み込まれないはずです（`/poteto-mode` の中なら、関数の境界をまたぐところで呼ばれます）。説明文を読むのは、`/` のメニューを開いた人と、道案内役の `/poteto-help` です。

これは日本語で使う人に効いてきます。AI が説明文を読んで拾ってくれる作りなら、日本語で頼んでも、AI が英語の説明文と突き合わせてくれます。pstack では、名前を知らないコマンドは使われないままになりやすい。`/poteto-help` に日本語で聞けば、合う名前を返してくれるのかもしれません。これは試していません。それでも、`/poteto-help` という名前だけは知っていないと打てません。訳した一覧の値打ちは、ふつうのプラグインより大きいと思います。この記事を書いた理由はそこにあります。

私はこの作りを支持します。「入れただけでは何も変わらない」は、36個のスキルが勝手に割り込んでこないという約束なので。その代わり、地図は利用者が持つことになります。

最後に、前の記事の続きです。利用者の言葉から読み込まれうる唯一のコマンド `/setup-pstack` は、Claude Code では `~/.claude/rules/pstack-models.md` を書きます。対応表によれば、Claude Code はこのフォルダの `.md` を新しいセッションすべてに読み込みます。私の環境にはこのファイルがあり、`feature, refactoring: opus xhigh` という行があります。一方、私自身のルールは「Opus を high より上げたくなったら、xhigh にする前に Fable 5.2 の high を試す」です。12月1日の記事で「pstack を丸ごと入れれば、この2つの方針が同じ環境に並ぶことになります」と書いたとおりになっていて、この記事を手伝わせたセッションにも両方が読み込まれていました。いまの私のルールには「pstack の役割は例外で、`pstack-models.md` の指定に従う」と書いてあり、どちらを優先するかは決まっています。

## 1つだけ持ち帰るなら

`/poteto-mode` に頼むときは、13個の名前を並べない。名指しするのは、既定を上書きしたいときだけ。23個のほうは、場面の表から名前を引いて自分で打つ。名前が出てこなければ `/poteto-help` に聞く。

出典: poteto「[pstack](https://github.com/cursor/plugins/tree/main/pstack)」（cursor/plugins、v0.15.51、コミット dc596cc、MIT ライセンス）の README、`skills/poteto-mode/SKILL.md`、`skills/poteto-help/SKILL.md`、`docs/guide/` の02と10、`docs/harness/claude-code.md`、リポジトリ直下の `scripts/generate-pstack-harness-trees.mjs`。表の訳は私のものです。ほかの SKILL.md の本文とプレイブックは通読していません。コマンドは実行していません。
