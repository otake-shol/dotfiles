#!/bin/bash
# bin/setup-cloud-claude と templates/claude-cloud-launcher.sh のテスト

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SETUP="$REPO_DIR/bin/setup-cloud-claude"
LAUNCHER="$REPO_DIR/templates/claude-cloud-launcher.sh"
MANIFEST="$REPO_DIR/templates/claude-cloud-manifest.tsv"
CLAUDE_SRC="$REPO_DIR/stow/claude/.claude"
TEST_DIR="$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-cloud-test.XXXXXX")"
LOG="$TEST_DIR/run.log"

cleanup() {
    rm -r -- "$TEST_DIR"
}
trap cleanup EXIT

fail() {
    echo "✗ $*" >&2
    if [ -f "$LOG" ]; then
        cat "$LOG" >&2
    fi
    exit 1
}

make_executable() {
    local path="$1"
    shift
    printf '%s\n' "$@" > "$path"
    chmod +x "$path"
}

fake_uname_bin() {
    local dir="$1" os="$2"
    mkdir -p "$dir"
    make_executable "$dir/uname" '#!/bin/bash' "printf '%s\\n' '$os'"
}

# ---- 1. 展開される内容 ----
T1="$TEST_DIR/home1"
mkdir -p "$T1/.claude"
printf '{"marker":"keep"}\n' > "$T1/.claude/settings.json"
bash "$SETUP" --target "$T1" > "$LOG" 2>&1 || fail "展開が失敗しました"

for file in CLAUDE.md environment.md engineering-quality.md \
    agents/coder-std.md agents/verifier.md commands/factory.md; do
    cmp -s "$CLAUDE_SRC/$file" "$T1/.claude/$file" || fail "$file がリポジトリの内容と一致しません"
done
# リポジトリ内で実体を持つスキル、agents パッケージのスキル、design パッケージのスキル
for skill in quality-bootstrap okf create-story-slides; do
    [ -f "$T1/.claude/skills/$skill/SKILL.md" ] || fail "スキル $skill が展開されていません"
done
for dir in "$T1/.claude/skills"/*/; do
    [ -f "${dir}SKILL.md" ] || fail "SKILL.md の無いスキルが展開されました: $dir"
done
[ -f "$T1/.agents/design/design-intent.md" ] || fail "design-intent.md が展開されていません"
[ -f "$T1/.claude/.dotfiles-cloud-setup" ] || fail "展開の記録が書かれていません"

# ---- 2. 持ち込まないもの ----
[ ! -e "$T1/.claude/skills/mac-memory-relief" ] || fail "Mac 専用のスキルが展開されました"
[ ! -e "$T1/.claude/commands/release-ios.md" ] || fail "Mac 専用のコマンドが展開されました"
[ ! -e "$T1/.claude/hooks" ] || fail "hooks が展開されました"
[ ! -e "$T1/.claude/profile.local.md" ] || fail "個人用の指示が展開されました"
grep -q '"marker":"keep"' "$T1/.claude/settings.json" || fail "既存の settings.json が書き換えられました"
# Git 管理外のスキル（手元では個人用リポジトリへのリンク）は展開しない
for entry in "$CLAUDE_SRC/skills"/*; do
    name="$(basename "$entry")"
    if [ -z "$(git -C "$REPO_DIR" ls-files -- "stow/claude/.claude/skills/$name" | head -n 1)" ]; then
        [ ! -e "$T1/.claude/skills/$name" ] || fail "Git 管理外のスキル $name が展開されました"
    fi
done
[ -z "$(find "$T1" -type l)" ] || fail "展開先にリンクが残っています"

# ---- 3. 再実行しても同じ結果になる ----
bash "$SETUP" --target "$T1" > "$LOG" 2>&1 || fail "再実行が失敗しました"
cmp -s "$CLAUDE_SRC/CLAUDE.md" "$T1/.claude/CLAUDE.md" || fail "再実行で CLAUDE.md が変わりました"

# ---- 4. ドライランは書き込まない ----
T2="$TEST_DIR/home2"
bash "$SETUP" --target "$T2" -n > "$LOG" 2>&1 || fail "ドライランが失敗しました"
[ ! -e "$T2" ] || fail "ドライランで書き込みが発生しました"

# ---- 5. macOS の $HOME には展開しない ----
T3="$TEST_DIR/home3"
mkdir -p "$T3"
fake_uname_bin "$TEST_DIR/darwin-bin" Darwin
if HOME="$T3" PATH="$TEST_DIR/darwin-bin:$PATH" bash "$SETUP" > "$LOG" 2>&1; then
    fail "macOS の \$HOME への展開が成功扱いになりました"
fi
[ ! -e "$T3/.claude" ] || fail "macOS の \$HOME に書き込みが発生しました"

# ---- 6. Linux では $HOME へ展開する ----
T4="$TEST_DIR/home4"
mkdir -p "$T4"
fake_uname_bin "$TEST_DIR/linux-bin" Linux
HOME="$T4" PATH="$TEST_DIR/linux-bin:$PATH" bash "$SETUP" > "$LOG" 2>&1 \
    || fail "Linux の \$HOME への展開が失敗しました"
[ -f "$T4/.claude/agents/verifier.md" ] || fail "Linux の \$HOME に展開されていません"

# ---- 7. リンクで管理されたホームは上書きしない ----
T5="$TEST_DIR/home5"
mkdir -p "$T5/.claude" "$TEST_DIR/stowed"
printf 'original\n' > "$TEST_DIR/stowed/CLAUDE.md"
ln -s "$TEST_DIR/stowed/CLAUDE.md" "$T5/.claude/CLAUDE.md"
if bash "$SETUP" --target "$T5" > "$LOG" 2>&1; then
    fail "リンクで管理されたホームへの展開が成功扱いになりました"
fi
[ "$(cat "$TEST_DIR/stowed/CLAUDE.md")" = "original" ] || fail "リンク先のファイルが書き換えられました"
[ ! -e "$T5/.claude/agents" ] || fail "拒否したのに一部が展開されました"

# ---- 8. 一覧がコミット済みのものと一致する ----
bash "$SETUP" --manifest > "$TEST_DIR/manifest.tsv" 2> "$LOG" || fail "一覧の生成が失敗しました"
cmp -s "$TEST_DIR/manifest.tsv" "$MANIFEST" \
    || fail "templates/claude-cloud-manifest.tsv が古くなっています (修復: make cloud-manifest)"

# ---- 9. raw からの取得はチェックアウトからのコピーと同じ結果になる ----
T6="$TEST_DIR/home6"
bash "$SETUP" --from-raw --raw-base "file://$REPO_DIR" --target "$T6" > "$LOG" 2>&1 \
    || fail "raw からの取得が失敗しました"
diff -r -x .dotfiles-cloud-setup -x settings.json "$T1" "$T6" > "$LOG" 2>&1 \
    || fail "raw からの取得結果がチェックアウトからのコピーと違います"

# 不正な一覧と欠けたファイルを試すための取得元
make_raw_base() {
    local dir="$1"
    mkdir -p "$dir/templates" "$dir/stow/claude/.claude"
    printf 'instructions\n' > "$dir/stow/claude/.claude/CLAUDE.md"
}

# ---- 10. 一覧が $HOME の外を指していたら何も書かない ----
BAD="$TEST_DIR/raw-bad"
make_raw_base "$BAD"
printf 'stow/claude/.claude/CLAUDE.md\t.claude/../../escaped.md\n' > "$BAD/templates/claude-cloud-manifest.tsv"
T7="$TEST_DIR/home7"
if bash "$SETUP" --from-raw --raw-base "file://$BAD" --target "$T7" > "$LOG" 2>&1; then
    fail "配置先が不正な一覧が成功扱いになりました"
fi
[ ! -e "$TEST_DIR/escaped.md" ] || fail "展開先の外に書き込みが発生しました"
printf 'stow/claude/.claude/CLAUDE.md\t.ssh/authorized_keys\n' > "$BAD/templates/claude-cloud-manifest.tsv"
if bash "$SETUP" --from-raw --raw-base "file://$BAD" --target "$T7" > "$LOG" 2>&1; then
    fail ".claude と .agents の外を指す一覧が成功扱いになりました"
fi
[ ! -e "$T7/.ssh" ] || fail ".claude と .agents の外に書き込みが発生しました"

# ---- 11. 1ファイルでも取得できなければ展開先に何も置かない ----
PARTIAL="$TEST_DIR/raw-partial"
make_raw_base "$PARTIAL"
printf 'stow/claude/.claude/CLAUDE.md\t.claude/CLAUDE.md\nstow/claude/.claude/missing.md\t.claude/missing.md\n' \
    > "$PARTIAL/templates/claude-cloud-manifest.tsv"
T8="$TEST_DIR/home8"
if bash "$SETUP" --from-raw --raw-base "file://$PARTIAL" --target "$T8" > "$LOG" 2>&1; then
    fail "一部を取得できないのに成功扱いになりました"
fi
[ ! -e "$T8/.claude/CLAUDE.md" ] || fail "一部だけ取得した状態が展開先に残りました"

# ---- ランチャー ----
run_launcher() {
    local home="$1" base="$2"
    mkdir -p "$home"
    HOME="$home" DOTFILES_RAW_BASE="$base" PATH="$TEST_DIR/linux-bin:$PATH" \
        bash "$LAUNCHER" > "$LOG" 2>&1
}

# 12. 取得できれば展開する
L1="$TEST_DIR/lhome1"
run_launcher "$L1" "file://$REPO_DIR" || fail "ランチャーが 0 以外で終わりました"
cmp -s "$CLAUDE_SRC/CLAUDE.md" "$L1/.claude/CLAUDE.md" || fail "ランチャー経由で CLAUDE.md が展開されていません"
[ -f "$L1/.claude/agents/verifier.md" ] || fail "ランチャー経由で agents が展開されていません"

# 13. 展開スクリプトを取得できなくても 0 で終わり、失敗を CLAUDE.md に残す
L2="$TEST_DIR/lhome2"
run_launcher "$L2" "file://$TEST_DIR/no-such-base" || fail "取得失敗時にランチャーが 0 以外で終わりました"
grep -q "展開に失敗" "$L2/.claude/CLAUDE.md" || fail "失敗が CLAUDE.md に残っていません（取得失敗）"

# 14. 展開の途中で失敗しても 0 で終わり、失敗を CLAUDE.md に残す
L3="$TEST_DIR/lhome3"
mkdir -p "$PARTIAL/bin"
cp "$SETUP" "$PARTIAL/bin/setup-cloud-claude"
run_launcher "$L3" "file://$PARTIAL" || fail "展開失敗時にランチャーが 0 以外で終わりました"
grep -q "展開に失敗" "$L3/.claude/CLAUDE.md" || fail "失敗が CLAUDE.md に残っていません（展開失敗）"

echo "✓ cloud setup"
