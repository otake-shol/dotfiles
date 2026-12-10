# core.zsh - エイリアス
#
# 2026-12-10 にシェル履歴（2026-06〜）で実際に使っているものだけに絞った。
# ls・cat・cp・mv・grep などの標準コマンドは上書きしない。Claude Code や Codex が実行する
# コマンドにもエイリアスが効くため、cp -i の確認で止まる・ls の出力形式が変わるといった
# 問題が起きていた。

# ディレクトリ移動
alias ..="cd .."

# 1行1ファイルの一覧（eza）
alias l="eza -1"

# Claude Code
alias c="claude"                # 基本起動
alias cc="claude --continue"    # 最新セッション再開

# Codex CLI
alias cx="codex"                # 基本起動（c と対称）
