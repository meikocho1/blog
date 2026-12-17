---
title: "GPT-6.3 Astra のガイドで設定を見直した"
emoji: "✂️"
topics: ["ai", "codex", "openai", "エージェント", "考察"]
published: true
published_at: "2026-12-17"
source: x
audience: engineer
---

先に結論だけ書くと、こうです。

> X で広まった GPT-6.3 Astra の使い方ガイドは、OpenAI 公式ガイドの「古い規則を1つずつ外して試す」を土台にしています。数字は公式の発表と合っていました。ただ、手元の Codex 設定を同じ目で見直すと、外す候補になる書式の規則は1行だけで、私はそれを残しました。手を入れたのは、説明書に書き込んだモデルの名前（`gpt-6-astra`、`gpt-5.6-sol`）と、思考の強さ（effort）の既定値です。
>
> 私の見解は2つです。1つは、「規則を消せ」より先に、設定に書いたモデル名と effort を見るほうが早いということ。もう1つは、公式ガイドが付けている条件が、ガイドの勧める手順では薄くなっていることです。「規則は1つずつ外し、同じ課題で比べる」は本文にあるのに最初の夜の手順には無く、「進捗の頻度は、進捗を表示するアプリなら指定する」の条件は別の条件に置き換わっています。後者は私も確かめないまま設定に入れました。

![すみが、壁から床まで垂れた長い規則の巻物の前で大きなはさみを持っているが、何も切っていない。代わりに小さなロボットの胸から 5.6 と書かれた古い名札をはがし、6.2 と書かれた新しい名札を貼っている](/images/gpt-6-3-astra-guide-and-my-codex-config/01-name-tag.png)

---

## ざっくり言うと

OpenAI が12月11日に出した新しい AI モデル「GPT-6.3 Astra」について、X（旧 Twitter）で長い使い方ガイドが広まりました。中心の主張は「昔のモデル向けに書いた、書き方や見た目についての大まかな注意書きは、新しいモデルを逆に鈍くすることがある。1つずつ外して、結果が落ちないか確かめよ」です。この注意書きは、AI に毎回読ませる説明書（`AGENTS.md` というファイル）に書いておくものです。

私も、プログラムを書かせる AI の道具（Codex）の設定と説明書を持っているので、ガイドに沿って見直しました。外す候補の注意書きは1行だけで、それは残しました。手を入れたのは、説明書に書いたモデルの名前と、「どれくらい深く考えるか」の設定です。名前と設定を新しくし、ガイドが勧める3行（反論されたら理由で判断する、障害で止まらない、こまめに進み具合を報告する）を足しました。3行の文面は OpenAI の資料からの引用です。

ただ、3行目は「60秒ごとに進み具合を報告する」です。公式の資料では「進み具合を画面に出すアプリなら」という条件付きでした。私の設定は、誰も見ていない自動の画像づくりにも同じ説明書を使っています。条件を確かめずに足した、と後から気づきました。

## この記事について

元の投稿は、X の Codez（@0xCodez）さんによる2026年12月12日の投稿と、そこからリンクされた長文の記事「GPT-6.3 Astra - how to get 101% of the best OpenAI model ( full prompting course)」です。X の記事はブラウザ以外では読めないので、fxtwitter の API で本文と、記事に埋め込まれたコード例を取り出して読みました。埋め込まれた他人の投稿（42件）と画像（12枚）は見ていません。

照合に使ったのは、OpenAI の発表「[Introducing GPT‑6.3 Astra](https://openai.com/index/introducing-gpt-6-3-astra)」（2026年12月11日）と、開発者向けガイド「[Using GPT-6.3](https://developers.openai.com/api/docs/guides/latest-model)」「[Model selection](https://developers.openai.com/api/docs/guides/model-selection)」です。いずれも2026年12月17日（UTC）に取得しました。

私の位置は、ガイドに沿って自分の設定を変えた当事者です。この記事を書く途中で、手元の `~/.codex/config.toml`、`~/.codex/AGENTS.md`、`~/.codex/agents/worker.toml` を書き換えました。変える前の版は残してあります。この記事自体は Claude Code が書いていて、Codex は挿絵を描く係です。

## ガイドが言っていること

ガイドの結論は短いです。

> Prompting 6.3 is mostly deleting.
>
> （6.3 へのプロンプトは、ほとんどが削除だ。）

その根拠として挙げているのが、OpenAI の公式ガイドの最初の指示です。公式の文はこうです。

> Start with your existing prompt. Try removing broad instructions about formatting, coding style, and frontend design one at a time.
>
> （今のプロンプトから始める。書式、コードの書き方、フロントエンドのデザインについての広い指示を、1つずつ外して試す。）

ガイドはこれを、消す順番の表にしています。最初に消すのは「最後に必ず要約と次の手順を書く」「箇条書きを使う」のような書式の規則。次が、テストのある作業での「変更のたびに止まって確認する」規則。残すのは、設計の約束事、セキュリティの境界、アプリが読み取る出力の形式です。そして、消したあとに足すべき3行として、反論への応じ方、障害で止まらないこと、進捗の報告の3つを挙げています。出どころは、OpenAI の公式ガイドが「特定の振る舞いを調整したいときの出発点」として引用している Codex の system prompt の抜粋（5つ）で、そこから3つを抜き出したのは、ガイドが紹介している Vox さんの投稿です。

ほかに、Pro mode と Ultrafast が 6.3 では使えないこと、長時間動かし続ける Persistent mode は「終わり」を測れないと利用枠を食うこと、まず effort を medium にすること、が柱です。

## 数字は公式と合っていた

ガイドの数字のうち、公式の発表で確かめられたものは合っていました。Terminal-Bench 4.1 の 67.3%（1タスク $4.40）、Plus・Pro・Business での利用枠が GPT-6.2 Astra の3倍になること、855個のプロンプトで作ったサイトを GPT-6.2 Astra 版と比べて5回に4回近く好まれたこと、Persistent mode で「最初に出された時点では未解決だった研究レベルの数学問題」の正答率が max の effort の 67.3% から 78.5% に、KernelGen 1P が同じく max の 60.8% から 76.5% になったこと。Pro mode と Ultrafast の移行手順も、公式ガイドとほぼ同じ文面です。

effort の勧めも公式にあります。

> At medium effort, a setting people more commonly use for day-to-day work, GPT‑6.3 Astra achieves the highest scores and the lowest cost per task across key benchmarks.
>
> （日常の作業でよく使われる medium の effort で、GPT‑6.3 Astra は主なベンチマークで最高点と、1タスクあたり最低のコストを達成している。）

1つだけ、選び方が気になった比較があります。ガイドは Terminal-Bench 4.1 について、こう書いています。

> On Terminal-Bench 4.1 it scores 67.3% at $4.40 per task. Claude Fable 5.2 scores 65.8% at $49.98. Same job, about 11x cheaper.
>
> （Terminal-Bench 4.1 で 67.3%、1タスク $4.40。Claude Fable 5.2 は 65.8% で $49.98。同じ仕事で約11倍安い。）

数字は公式の表のとおりです。ただ、同じ表には Claude Opus 5.5 も載っていて、点は Fable 5.2 と同じ 65.8%、コストは $14.30 です。同じ点の相手を比べるなら差は約3倍で、ガイドは高いほうを選んでいます。公式の発表も Fable との比較で「10分の1」と書いているので、ガイドが作った比較ではありません。

![3体の小さなロボットが同じ高さの台に並んで同着している。それぞれ大きさの違う値札を持ち、いちばん大きな値札のロボットは重さで傾いている。すみがひざをついて、真ん中のロボットにかけられていた布を持ち上げている。値札には 4.40、14.30、49.98 と書いてある](/images/gpt-6-3-astra-guide-and-my-codex-config/02-three-tags.png)

確かめられなかった数字もあります。Codex での既定のコンテキストが 272,000 トークンであること、早期の試用者が使ったトークン数（4,500億など）、`/persistent` と `/goal` のコマンド名は、私が読んだ公式の3本には出てきません。

## 手元の設定を同じ目で見た

ここからが、この記事でいちばん書きたいことです。ガイドに沿って、手元の Codex の設定を見直しました。

`~/.codex/config.toml` のモデルは、すでに `gpt-6.3-astra` でした。Pro mode と Ultrafast はどこにも使っていません。ガイドが「壊れる」と書いた設定は、手元にはありませんでした。

全体共通の説明書 `~/.codex/AGENTS.md` は、変える前は24行でした。ガイドが最初に消せと言う書式の規則を探すと、当たるのは「完了時は、成果、変更箇所、検証結果、残る制約を簡潔な日本語で報告します」の1行です。公式ガイドも「アプリが1行の状況報告で足りるなら、必ず要約と次の手順を付けろという指示を外す」と例に挙げているので、ガイドの基準なら最初に外して試す対象です。私はこれを残しました。私が毎回読む報告の形で、外した版と比べてもいないからです。

古くなっていたのは別のところでした。

- 説明書が、親のモデルを「GPT-6 Astra (`gpt-6-astra`)」と書いていた。設定は 6.3 なのに、説明書は GPT-6 のまま
- 実装を任せるサブエージェントが `gpt-5.6-sol` だった。OpenAI のモデル選びのガイドは「For most tasks in ChatGPT or Codex, start with GPT-6.2 Sol.」と書いている
- effort が `high` だった。公式は medium で最高点と最低コストと書いている

3つとも、文章の規則ではなく名前と数値です。説明書の文章は、モデルが変わっても腐りにくい。腐るのは、文章の中に書き込んだモデルの名前のほうでした。

変えたのは次のとおりです。親（`config.toml`）の effort を `high` から `medium` にし（サブエージェントの effort は `high` のまま）、サブエージェントと `worker` の定義、説明書の中のモデル名を `gpt-6.2-sol` と `gpt-6.3-astra` に直し、説明書の末尾に公式ガイドの3行を英語のまま足しました。変えたあとに `codex exec` で1回呼び、モデルが `gpt-6.3-astra`、effort が `medium` で動くことは確かめました。品質の比較はしていません。

## 私の見解

### 「消せ」より先に、名前を見る

ガイドは読者の半分を、昔の400行の `AGENTS.md` を貼り付けたままの人と見ています。そういう人には「消せ」が効くのだと思います。ただ、私の24行で外す候補は1行で、直すものは名前でした。

私は、モデルの更新で最初に見るべきなのは、設定と説明書に書いたモデル名と effort だと考えます。理由は、規則の害は「新しいモデルを少し鈍くする」程度だろうと私は見ていて（比べてはいません）、名前の古さは役割分担そのものを古いモデルに向けるからです。私の設定は、実装を原則 `gpt-5.6-sol` の worker に任せる形でした。親を 6.3 にしたつもりで、手を動かす側は 5.6 のままです。ガイドも公式も、API の `model` を書き換える移行手順には触れています。触れていないのは、説明書の文章やサブエージェントの定義の中に書き込んだモデル名です。

### 公式ガイドの条件が、手順では薄くなる

公式ガイドの「1つずつ外す」には、続きがあります。

> Compare each change on the same tasks with the reasoning settings you use in production.
>
> （それぞれの変更を、同じ課題で、本番で使う推論の設定のまま比べる。）

ガイドもこの趣旨は書いています（"Then run your evals on the same tasks, one removed rule at a time."）。監査用のプロンプトも「ガイドは外して試せと言っている」と前置きし、まず計画だけを出させます。ただ、最初の夜にやることとして並べた手順は「Run prompt 1 on your main repo, review the plan, apply the safe deletions (20 min)」（Astra に規則を監査させ、計画を読み、安全な削除を当てる。20分）です。1つずつ外して比べる手順は、この夜の計画には入っていません。

進捗の報告の行にも条件がありました。公式ガイドはこう書いています。

> If your application displays progress updates, tell the model how often to send them and what to report.
>
> （アプリが進捗を表示するなら、どれくらいの頻度で何を報告するかをモデルに伝える。）

ガイドは、この節の例文を「On long runs, post a short progress update about every 60 seconds」（長い作業では、60秒ごとに短い進捗を書く）という形で、`AGENTS.md` に足す3行の1つとして紹介しています。条件は「長い作業では」に変わっていて、「アプリが進捗を表示するなら」は付いていません。

### 私もその条件を落とした

正直に書くと、私も条件を確かめずにこの行を足しました。気づいたのは、設定を変えたあとです。

私の `~/.codex/AGENTS.md` は全体共通なので、対話で使う Codex だけでなく、このブログの挿絵を作る `codex exec` にも読まれます。挿絵の係は、画像を1枚作ってファイルの場所を返すだけで、途中の報告を見る人はいません。条件で言えば、この行は要らない場面です。

この記事の挿絵4枚は、設定を変えたあとの Codex で作りました。4枚ともできていて、ファイルの場所も取れたので、壊れはしていません。ただ、見る人のいない報告を書かせている可能性はあります。ログを数えてはいないので、報告が増えたかどうかは分かりません。

![夜の誰もいない部屋で、小さなロボットが机で作業しながら、ときどき紙のメガホンで空の椅子の列に向かって報告を叫んでいる。窓の外ですみが大きなストップウォッチを掲げ、無表情で時間を計っている。ストップウォッチの横に 60s、空の椅子の近くに ... と書いてある](/images/gpt-6-3-astra-guide-and-my-codex-config/03-empty-chairs.png)

ここから言えるのは、他人のガイドから「この3行を足せ」を持ってくると、元の資料が付けていた「どういうアプリなら」が抜けやすい、ということです。私は今回それをそのまま踏みました。

### Persistent mode は、ガイドの言うとおり

ガイドでいちばん正しいと思ったのは、Persistent mode の注意です。

> If the goal has no check, Astra can't tell good from good enough, and Persistent mode keeps going on your tokens.
>
> （ゴールに確認の手段が無いと、Astra は「良い」と「十分良い」を区別できず、Persistent mode はあなたのトークンで動き続ける。）

公式の発表でも、Persistent mode は「max の effort でも通常かける以上の時間」を1つの依頼に使う仕組みで、数学の問題では1問に最大24時間を与えています。私は今回、Persistent mode を既定にはしていません。テストのような自動の確認がある作業だけで使う、というガイドの区分に従うつもりです。

![すみが、画面の右端の外まで続くランニングマシンの上に先回りし、2本の柱を立ててゴールテープを張っている。後ろでは小さなロボットが走り続け、その背後に使い終わった硬貨の山がたまっている。ランニングマシンの上に ∞、テープに test と書いてある](/images/gpt-6-3-astra-guide-and-my-codex-config/04-finish-tape.png)

## 確かめられなかったこと

- 記事に埋め込まれた他人の投稿42件と画像12枚の中身
- Codex での既定のコンテキスト 272,000 トークン、`/persistent` と `/goal` のコマンド名、試用者のトークン数
- effort を medium にしたことと、説明書に3行を足したことで、出力の質が変わったか。比較はしていません
- 進捗の報告の行で、挿絵係の `codex exec` の報告が増えたか。3行は Codex の system prompt の抜粋なので、Codex はもともと同じ振る舞いをしていて、説明書に足したのは重複かもしれません

## 1つだけ持ち帰るなら

モデルが変わったら、規則を消す前に、設定と説明書に書いたモデル名と effort を grep してください。私の手元で古くなっていたのはそこでした。そして他人のガイドから行を足すときは、その行の出典まで戻って、付いていた条件を読んでください。

## 出典

Codez（@0xCodez）「[GPT-6.3 Astra - how to get 101% of the best OpenAI model ( full prompting course)](https://x.com/0xCodez/status/2131667061084446925)」（X、2026年12月12日）。OpenAI「[Introducing GPT‑6.3 Astra](https://openai.com/index/introducing-gpt-6-3-astra)」（2026年12月11日）。OpenAI「[Using GPT-6.3](https://developers.openai.com/api/docs/guides/latest-model)」。OpenAI「[Model selection](https://developers.openai.com/api/docs/guides/model-selection)」。いずれも2026年12月17日（UTC）に取得。
