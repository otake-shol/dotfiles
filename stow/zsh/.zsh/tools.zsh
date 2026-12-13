# tools.zsh - ツール設定（fzf・fastlane・PATH）

# --- fzf ---
# TokyoNightテーマ + プレビュー設定
export FZF_DEFAULT_OPTS="
  --height 60%
  --layout=reverse
  --border=rounded
  --info=inline
  --preview 'bat --color=always --style=numbers --line-range=:200 {} 2>/dev/null || cat {}'
  --preview-window=right:60%:wrap
  --bind 'ctrl-/:toggle-preview'
  --bind 'ctrl-y:execute-silent(echo -n {} | pbcopy)+abort'
  --color=fg:#c0caf5,bg:#1a1b26,hl:#bb9af7
  --color=fg+:#c0caf5,bg+:#292e42,hl+:#7dcfff
  --color=info:#7aa2f7,prompt:#7dcfff,pointer:#7dcfff
  --color=marker:#9ece6a,spinner:#9ece6a,header:#9ece6a
"

# Ctrl+T: ファイル検索（fdで高速化）
export FZF_CTRL_T_COMMAND="fd --type f --hidden --exclude .git"
export FZF_CTRL_T_OPTS="
  --preview 'bat --color=always --style=numbers --line-range=:200 {}'
  --bind 'ctrl-e:execute(${EDITOR:-vim} {})+abort'
"

# Alt+C: ディレクトリ移動（fdで高速化）
export FZF_ALT_C_COMMAND="fd --type d --hidden --exclude .git"
export FZF_ALT_C_OPTS="--preview 'eza --tree --color=always --level=2 {} | head -200'"

# fzfキーバインド有効化
# Ctrl+T: ファイル検索してコマンドラインに挿入
# Alt+C: ディレクトリ検索してcd
# 注: Ctrl+Rはatuinが担当（空にすると fzf は Ctrl+R を割り当てない）
export FZF_CTRL_R_COMMAND=""
# **<Tab>: fzf で補完（oh-my-zsh の fzf プラグインが読んでいたもの）
if [[ -f "${HOMEBREW_PREFIX:-/opt/homebrew}/opt/fzf/shell/completion.zsh" ]]; then
  source "${HOMEBREW_PREFIX:-/opt/homebrew}/opt/fzf/shell/completion.zsh"
fi
if [[ -f "${HOMEBREW_PREFIX:-/opt/homebrew}/opt/fzf/shell/key-bindings.zsh" ]]; then
  source "${HOMEBREW_PREFIX:-/opt/homebrew}/opt/fzf/shell/key-bindings.zsh"
fi

# --- zoxide ---
# --cmd cd: cd を zoxide に置き換え（cd foo でスマートジャンプ、cdi foo で fzf 選択、builtin cd で純粋な cd）
# 人が打つ端末だけで有効にする。Claude Code（CLAUDECODE）や Codex（CODEX_*）のシェルでは
# 標準の cd のままにして、AI が実行する cd が履歴ジャンプしないようにする。
if command -v zoxide &>/dev/null && [[ -z "${CLAUDECODE:-}" && -z "${CODEX_SANDBOX:-}${CODEX_MANAGED_BY_NPM:-}" ]]; then
  _zoxide_cache="${XDG_CACHE_HOME:-$HOME/.cache}/zoxide-init-cd.zsh"
  if ! _cache_valid "$_zoxide_cache"; then
    _cache_update "$_zoxide_cache" zoxide init zsh --cmd cd
  fi
  source "$_zoxide_cache"
  unset _zoxide_cache
fi

# --- rex ---
# rex CLI の補完（サブコマンド・セッション・ブロックID）。compinit（core.zsh）の後に読む
if command -v rex &>/dev/null; then
  _rex_cache="${XDG_CACHE_HOME:-$HOME/.cache}/rex-completion.zsh"
  if ! _cache_valid "$_rex_cache"; then
    _cache_update "$_rex_cache" rex completion zsh
  fi
  source "$_rex_cache"
  unset _rex_cache
fi



# --- fastlane ---
# fastlane用の環境変数（App Store Connect API Key等）を
# ローカルファイルから読み込む。
# 雛形: ~/dotfiles/templates/fastlane-env.example
# 実体ファイル(~/.config/fastlane/env)はgit管理外で各端末で個別に配置する。
[[ -f "$HOME/.config/fastlane/env" ]] && source "$HOME/.config/fastlane/env"

# 端末初期設定でenv未作成・プレースホルダー残のままを忘れないよう、
# 24時間に一度だけリマインダーを表示する。
_fastlane_env_reminder() {
  local env_file="$HOME/.config/fastlane/env"
  if [[ ! -f "$env_file" ]]; then
    echo "fastlane env 未作成。'cd ~/dotfiles && make setup-fastlane-env' でセットアップしてください。"
  elif grep -qE '^[^#]*"<[^"]+>"' "$env_file" 2>/dev/null; then
    local count
    count=$(grep -cE '^[^#]*"<[^"]+>"' "$env_file")
    echo "fastlane env にプレースホルダーが${count}個残っています。'cd ~/dotfiles && make setup-fastlane-env' で更新してください。"
  fi
}
_fastlane_reminder_cache="$HOME/.cache/fastlane-env-reminder"
if ! _cache_valid "$_fastlane_reminder_cache"; then
  _fastlane_env_reminder
  _cache_touch "$_fastlane_reminder_cache"
fi
unset _fastlane_reminder_cache

# --- Homebrew の自動更新 ---
# Homebrew で入れたものは brew upgrade を打たないと新しくならないため、
# シェル起動時にバックグラウンドで更新する。間隔は2段に分ける。
#   - 12時間ごと: 更新が速い CLI の cask（BREW_AUTOUPGRADE_FAST_CASKS）
#   - 7日ごと: brew upgrade 全体（--greedy なし。自己更新するアプリは対象外）
# 全体を毎日にしないのは、formula の更新で依存ツールが壊れたときに原因を追いやすくするため。
# 固定したい formula は brew pin <name> で外す。結果は ~/.cache/brew-autoupgrade.log に残す。
# 止めるときは ~/.zshrc.local などで BREW_AUTOUPGRADE=0 を設定する。
_brew_stamp_due() {
  local stamp="$1"
  local ttl_sec="$2"
  local mtime

  [[ -f "$stamp" ]] || return 0
  mtime=$(stat -f %m "$stamp" 2>/dev/null)
  [[ -z "$mtime" || $(( $(date +%s) - mtime )) -ge $ttl_sec ]]
}

_brew_autoupgrade() {
  local fast_stamp="$HOME/.cache/brew-autoupgrade-fast.stamp"
  local full_stamp="$HOME/.cache/brew-autoupgrade-full.stamp"
  local log="$HOME/.cache/brew-autoupgrade.log"
  local -a fast_casks=(${=BREW_AUTOUPGRADE_FAST_CASKS:-claude-code@latest codex})
  local -a cmd

  [[ "${BREW_AUTOUPGRADE:-1}" == "0" ]] && return 0
  (( $+commands[brew] )) || return 0

  # 両方の期限が来ているときは全体の更新だけを走らせる（fast の対象も含まれる）
  if _brew_stamp_due "$full_stamp" $(( 7 * 86400 )); then
    cmd=(brew upgrade)
    _cache_touch "$full_stamp"
  elif _brew_stamp_due "$fast_stamp" $(( 12 * 3600 )); then
    cmd=(brew upgrade --cask "${fast_casks[@]}")
  else
    return 0
  fi

  # 複数のシェルを同時に開いたときに二重に走らないよう、実行前に印を付ける
  _cache_touch "$fast_stamp"
  (
    print "=== $(date '+%Y-%m-%d %H:%M:%S') ${cmd[*]} ==="
    "${cmd[@]}"
    print "=== exit $? ==="
  ) >>"$log" 2>&1 </dev/null &!
}
_brew_autoupgrade

# --- asdf の shims を PATH の先頭へ（ほかの設定が PATH を足したあと、最後に読む） ---
[[ -f "${HOME}/.zsh/path.zsh" ]] && source "${HOME}/.zsh/path.zsh"
