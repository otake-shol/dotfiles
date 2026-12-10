# ========================================
# plugins.zsh - プロンプト・補完・プラグイン
# ========================================
# 2026-12-10 に oh-my-zsh をやめ、使っているものだけを直接読み込む形にした。
# oh-my-zsh の lib/ から移した設定は、このファイルの「oh-my-zsh から移した設定」にまとめている。
# プラグインは bootstrap.sh がタグを固定して $ZSH_PLUGIN_DIR に clone する。

# 共通ライブラリ読み込み
[[ -f "${HOME}/.zsh/lib/cache.zsh" ]] && source "${HOME}/.zsh/lib/cache.zsh"

ZSH_PLUGIN_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/plugins"
skip_global_compinit=1            # /etc/zshrc の compinit を無効化（下で1回だけ呼ぶ）

# --- 補完 ---
# zsh-completions: 追加の補完定義
fpath=("${ZSH_PLUGIN_DIR}/zsh-completions/src" $fpath)
# Homebrew で入れたコマンド（brew・gh・eza・rg など）の補完
[[ -d "${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh/site-functions" ]] \
  && fpath=("${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh/site-functions" $fpath)

autoload -Uz compinit
compinit -i -d "${XDG_CACHE_HOME:-$HOME/.cache}/zcompdump-${ZSH_VERSION}"

# ========================================
# oh-my-zsh から移した設定（lib/ のうち使っていたもの）
# ========================================
# キー操作は EDITOR=vim に合わせて vi 式（bindkey -e は本人の判断で入れない、2026-12-10）

# Home・End・Delete・Shift+Tab
bindkey '^[[H' beginning-of-line
bindkey '^[OH' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[OF' end-of-line
bindkey '^[[3~' delete-char
bindkey '^?' backward-delete-char
bindkey '^[[Z' reverse-menu-complete

setopt interactivecomments        # 打ったコマンドの # 以降をコメントとして扱う
setopt always_to_end              # 補完のあとカーソルを語末へ
unsetopt flowcontrol              # Ctrl+S で端末が止まらないようにする

# ls と補完候補の色（core.zsh の補完の色も LS_COLORS を使う）
export LSCOLORS="Gxfxcxdxbxegedabagacad"
export LS_COLORS="di=1;36:ln=35:so=32:pi=33:ex=31:bd=34;46:cd=34;43:su=30;41:sg=30;46:tw=30;42:ow=30;43"

# ターミナルのタブ名とウィンドウ名（待機中は場所、実行中はコマンド）
if [[ "$TERM" == (xterm*|screen*|tmux*) ]]; then
  autoload -Uz add-zsh-hook
  _term_title_precmd() { print -Pn '\e]1;%15<..<%~%<<\a\e]2;%n@%m:%~\a' }
  _term_title_preexec() { printf '\e]1;%s\a\e]2;%s\a' "${1[(w)1]}" "${1[1,100]}" }
  add-zsh-hook precmd _term_title_precmd
  add-zsh-hook preexec _term_title_preexec
fi

# ========================================
# プロンプトとプラグイン
# ========================================
[[ -f "${ZSH_PLUGIN_DIR}/powerlevel10k/powerlevel10k.zsh-theme" ]] \
  && source "${ZSH_PLUGIN_DIR}/powerlevel10k/powerlevel10k.zsh-theme"
[[ -f "${ZSH_PLUGIN_DIR}/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] \
  && source "${ZSH_PLUGIN_DIR}/zsh-autosuggestions/zsh-autosuggestions.zsh"
[[ -f "${ZSH_PLUGIN_DIR}/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] \
  && source "${ZSH_PLUGIN_DIR}/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

if [[ ! -d "${ZSH_PLUGIN_DIR}/powerlevel10k" ]]; then
  echo "zsh のプラグインが見つかりません: ${ZSH_PLUGIN_DIR}（bootstrap.sh で導入）" >&2
fi
