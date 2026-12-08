# ========================================
# fzf 拡張関数
# ========================================
# このファイルは必要な時にのみ読み込まれる（lazy.zshで遅延読み込み）
# 使用方法: source ~/.zsh/functions/fzf-functions.zsh

# fshow - コミット履歴をfzfで閲覧・詳細表示
fshow() {
  git log --graph --color=always \
    --format="%C(auto)%h%d %s %C(green)%cr %C(blue)<%an>" |
  fzf --ansi --no-sort --reverse \
    --preview 'echo {} | grep -o "[a-f0-9]\{7,\}" | head -1 | xargs git show --color=always' \
    --preview-window=right:60% \
    --bind 'enter:execute(echo {} | grep -o "[a-f0-9]\{7,\}" | head -1 | xargs git show --color=always | less -R)'
}

# fvim - ファイルをfzfで選択してエディタで開く
fvim() {
  local file
  file=$(fzf --preview 'bat --color=always --style=numbers --line-range=:300 {}' \
             --preview-window=right:60%) || return 0
  [[ -n "$file" ]] && "${EDITOR:-vim}" "$file"
}

# fp - ファイルをfzfでプレビュー
fp() {
  local file
  file=$(fzf --preview 'bat --color=always --style=numbers --line-range=:500 {}' \
             --preview-window=right:70% \
             --bind 'enter:execute(bat --paging=always {})') || return 0
}

# fkill - プロセスをfzfで選択してkill
fkill() {
  local pid
  pid=$(ps -ef | sed 1d | fzf --header='Select process to kill' \
    --preview 'echo {}' --preview-window=down:3:wrap | awk '{print $2}') || return 0
  [[ -n "$pid" ]] && kill "$pid" && echo "Killed process $pid (SIGTERM)"
}

# fcd - ディレクトリをfzfで選択して移動
fcd() {
  local dir search_dir
  search_dir="${1:-.}"
  dir=$(fd --type d --hidden --exclude .git . "$search_dir" 2>/dev/null | fzf --preview 'eza --tree --level=1 --color=always {}' \
        --preview-window=right:50%) || return 0
  cd "$dir" || return 1
}

# fstash - git stashをfzfで選択して適用
fstash() {
  local stash stash_ref
  stash=$(git stash list 2>/dev/null | fzf --preview 'echo {} | cut -d: -f1 | xargs git stash show -p --color=always') || return 0
  [[ -n "$stash" ]] && {
    stash_ref=$(echo "$stash" | cut -d: -f1)
    git stash apply "$stash_ref"
  }
}

# fenv - 環境変数をfzfで検索
fenv() {
  local var
  var=$(env | fzf --preview 'echo {}' --preview-window=down:3:wrap) || return 0
  [[ -n "$var" ]] && echo "$var"
}

# fhistory は削除済み（atuin Ctrl+R で代替）

# fman - manページをfzfで検索
fman() {
  local page
  page=$(man -k . | fzf --preview 'echo {} | awk "{print \$1}" | xargs man' | awk '{print $1}') || return 0
  [[ -n "$page" ]] && man "$page"
}

# fdiff - 変更ファイルをfzfで選択して差分表示
fdiff() {
  local file
  file=$(git diff --name-only | fzf --preview 'git diff --color=always {}') || return 0
  [[ -n "$file" ]] && git diff "$file"
}

# fgst - git statusをfzfでインタラクティブに
fgst() {
  local selected file
  selected=$(git status -s | fzf --preview 'echo {} | awk "{print \$2}" | xargs git diff --color=always') || return 0
  [[ -n "$selected" ]] && {
    file=$(echo "$selected" | awk '{print $2}')
    "${EDITOR:-vim}" "$file"
  }
}
