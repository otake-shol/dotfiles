#!/bin/bash
# Claude Code のクラウド環境の Setup script 欄に登録するランチャー。
#
# 公開している dotfiles から展開スクリプトを取得し、ユーザー設定（指示・エージェント・
# コマンド・スキル）を ~/.claude へ置く。中身を直すときは dotfiles に push すればよく、
# この欄を貼り直す必要はない。登録の手順と確かめ方は docs/claude-code-cloud-setup.md を参照。
#
# Setup script が 0 以外で終わるとセッションが起動に失敗する。展開に失敗しても 0 で
# 終わり、失敗した事実を ~/.claude/CLAUDE.md に書いてセッション側から気づけるようにする。

set -uo pipefail

RAW_BASE="${DOTFILES_RAW_BASE:-https://raw.githubusercontent.com/otake-shol/dotfiles/master}"
HOME_DIR="${HOME:-/root}"
SETUP_SCRIPT="$(mktemp "${TMPDIR:-/tmp}/setup-cloud-claude.XXXXXX")" || SETUP_SCRIPT=""

# 失敗を ~/.claude/CLAUDE.md に残す。既に指示があれば上書きしない
note_failure() {
    local reason="$1"
    echo "⚠ dotfiles のクラウド展開に失敗: $reason" >&2
    mkdir -p "$HOME_DIR/.claude" 2>/dev/null || return 0
    [ -e "$HOME_DIR/.claude/CLAUDE.md" ] && return 0
    {
        echo "# dotfiles のクラウド展開に失敗"
        echo
        echo "Setup script が dotfiles のユーザー設定を展開できなかった。理由: $reason"
        echo
        echo "このセッションにはグローバルの指示・エージェント・コマンド・スキルが入っていない。"
        echo "作業を始める前に、このことを利用者へ知らせること。"
    } > "$HOME_DIR/.claude/CLAUDE.md" 2>/dev/null || true
}

main() {
    if [ -z "$SETUP_SCRIPT" ]; then
        note_failure "一時ファイルを作れない"
        return 0
    fi
    if ! command -v curl >/dev/null 2>&1; then
        note_failure "curl が見つからない"
        return 0
    fi
    if ! curl --fail --silent --show-error --location --retry 2 \
        --output "$SETUP_SCRIPT" "$RAW_BASE/bin/setup-cloud-claude"; then
        note_failure "展開スクリプトを取得できない（${RAW_BASE}）"
        return 0
    fi
    if ! HOME="$HOME_DIR" bash "$SETUP_SCRIPT" --from-raw --raw-base "$RAW_BASE"; then
        note_failure "展開スクリプトが失敗した（Setup script のログを参照）"
    fi
    return 0
}

main
[ -n "$SETUP_SCRIPT" ] && rm -f -- "$SETUP_SCRIPT"
exit 0
