# core.zsh - エイリアス
#
# 2026-12-10 にシェル履歴（2026-06〜）で使っていないものを外した。
# cat・cp・mv・grep などの上書きは外した（Claude Code や Codex が実行するコマンドにも
# エイリアスが効き、cp -i の確認で止まっていた）。ls 系の eza は本人の指示で残す。

# ディレクトリ移動
alias ..="cd .."

# 一覧（eza）
alias ls="eza"                    # モダンなls
alias ll="eza -l --git"           # 詳細表示+Git状態
alias la="eza -la --git"          # 隠しファイル含む
alias l="eza -1"                  # 1行1ファイル
alias lsd="eza -lD"               # ディレクトリのみ
alias lt="eza -T --git-ignore"    # ツリー表示
alias lta="eza -Ta"               # ツリー（全ファイル）

# Claude Code
alias c="claude"                # 基本起動
alias cc="claude --continue"    # 最新セッション再開

# Codex CLI
alias cx="codex"                # 基本起動（c と対称）
