#!/bin/bash
# 毎日1回、headless Claude Code で Zenn 記事の下書き+挿絵を自動生成する。
# launchd (RunAtLoad + StartCalendarInterval) から呼ばれる。1日1回ガード付き。
set -u

REPO="/Users/akimitu/Documents/my-zenn"
STATE_DIR="$HOME/.local/state/zenn-daily"
STAMP="$STATE_DIR/last-run"
LOG_DIR="$STATE_DIR/logs"
mkdir -p "$LOG_DIR"

TODAY=$(date +%Y-%m-%d)
# 成功した日はもう走らない
if [ -f "$STAMP" ] && [ "$(cat "$STAMP")" = "$TODAY" ]; then
  exit 0
fi

# 失敗時は再試行するが、無限に叩かないよう1日3回まで。
# （スリープでプロセスが殺されるケースがあるため。成功時のみスタンプを書く方式）
ATTEMPTS="$STATE_DIR/attempts-$TODAY"
N=$(cat "$ATTEMPTS" 2>/dev/null || echo 0)
if [ "$N" -ge 3 ]; then
  exit 0
fi
echo $((N + 1)) > "$ATTEMPTS"
find "$STATE_DIR" -name 'attempts-*' ! -name "attempts-$TODAY" -delete 2>/dev/null

# launchd の環境は素なので PATH を明示する（claude / codex の実パスに合わせる）
export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin"

command -v claude >/dev/null || { echo "claude not found" >> "$LOG_DIR/$TODAY.log"; exit 1; }
command -v codex  >/dev/null || { echo "codex not found"  >> "$LOG_DIR/$TODAY.log"; exit 1; }

cd "$REPO" || exit 1

# 成功判定に使う。実行前からある記事は「今日できた下書き」に数えない
ARTICLES_BEFORE=$(ls articles/*.md 2>/dev/null | sort)

# 無人実行 + Web由来のテキストを読む構成なので、Bash はプロンプトインジェクション経路になる。
# ブラックリストは `git -C ... push` / `sh -c ...` / curl 外部送信などで簡単に回り込めるため、
# 挿絵生成に実際に必要なコマンドだけのホワイトリストにする。
# 許可外の Bash は拒否されるだけで実行自体は続くので、最悪でも「挿絵が減る」で済む。
# caffeinate -is: 実行中（約20分）のアイドルスリープ／システムスリープを抑止する。
# ただしフタを閉じたスリープは userland では止められない → その場合は上のリトライで拾う。
# ファイルの書き込みも同じ理由でホワイトリストにする。acceptEdits はリポジトリ全体の書き込みを
# 自動承認するので、automation/ や .claude/settings.json（フック）を書き換えられ、翌朝その中身が
# 権限の外で実行されてしまう。Edit(...) のパス規則は Write にも効く（Write(...) は参照されない）。
# --setting-sources user: .claude/settings.local.json の対話用の許可（python3 * や rtk git * など）が
# ここに合流すると、上のホワイトリストが意味をなさなくなるため読ませない。
# --settings: 上の理由で settings.local.json を読ませないので、記事作業に使わないプラグイン・MCP・
# コネクタ・スキルの無効化だけを別ファイルで渡し、毎回読み込まれる固定コンテキストを減らす。
# このファイルには無効化だけを書く（permissions は書かない）。
# --add-dir: 作業ディレクトリ外の generated_images からの cp は、これがないと拒否される。
# rtk の PreToolUse フックが ls / find を `rtk ls` / `rtk find` に書き換えるので、両方の形を許可する。
caffeinate -is claude -p "$(cat "$REPO/automation/daily-article-prompt.md")" \
  --setting-sources user \
  --settings "$REPO/automation/daily-settings.json" \
  --add-dir /Users/akimitu/.codex/generated_images \
  --allowedTools \
    "WebSearch" "WebFetch" "Read" "Glob" "Grep" "Skill" \
    "Edit(/articles/**)" "Edit(/images/**)" \
    "Edit(/i18n/en/**)" "Edit(/i18n/zh/**)" \
    "Bash(automation/codex-image.sh:*)" \
    "Bash(automation/codex-image-edit.sh:*)" \
    "Bash(automation/webp.sh:*)" \
    "Bash(codex features list)" \
    "Bash(command -v codex)" \
    "Bash(find /Users/akimitu/.codex/generated_images:*)" \
    "Bash(rtk find /Users/akimitu/.codex/generated_images:*)" \
    "Bash(cp /Users/akimitu/.codex/generated_images/* images/*)" \
    "Bash(mkdir -p images/*)" \
    "Bash(ls:*)" "Bash(rtk ls:*)" \
  --disallowedTools "Bash(git:*)" "Bash(curl:*)" "Bash(rm:*)" \
  >> "$LOG_DIR/$TODAY.log" 2>&1

RC=$?
echo "exit=$RC attempt=$((N + 1)) finished=$(date +%H:%M:%S)" >> "$LOG_DIR/$TODAY.log"

# 成功の判定は終了コードだけに任せない。モデルが「書けなかった」と報告して正常終了しても 0 になるため、
# 実行前に無かった記事ファイルのうち `draft: true` を持つものが1本以上できたときだけ成功とする。
NEW_DRAFTS=0
for f in $(comm -13 <(echo "$ARTICLES_BEFORE") <(ls articles/*.md 2>/dev/null | sort)); do
  grep -q '^draft: true$' "$f" && NEW_DRAFTS=$((NEW_DRAFTS + 1))
done
echo "new_drafts=$NEW_DRAFTS" >> "$LOG_DIR/$TODAY.log"

# 成功したときだけ「今日はもう実行済み」を記録する。失敗なら次の起動で再試行される（1日3回まで）
if [ "$RC" -eq 0 ] && [ "$NEW_DRAFTS" -ge 1 ]; then
  echo "$TODAY" > "$STAMP"
fi
