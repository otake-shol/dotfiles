# lazy.zsh - 遅延読み込み設定
# asdf と atuin を遅延読み込みして起動を高速化

# --- asdf ---
typeset -g _asdf_loaded=false
# 名前を _ で始めない: Claude Code の shell snapshot は _ 始まりの関数を保存しないため、
# スタブから呼ぶと `!` 実行時に command not found になる
asdf_lazy_init() {
  if [[ "${_asdf_loaded:-false}" = false ]]; then
    _asdf_loaded=true
    # HOMEBREW_PREFIXを使用（brew shellenvで設定済み、未設定時はアーキテクチャから推測）
    local brew_prefix="${HOMEBREW_PREFIX:-$([[ $(uname -m) == "arm64" ]] && echo /opt/homebrew || echo /usr/local)}"
    local asdf_path="${brew_prefix}/opt/asdf/libexec/asdf.sh"
    [[ -f "$asdf_path" ]] && source "$asdf_path"
    # JAVA_HOME をasdf管理のJavaに設定（maven/gradle用）
    local java_home
    java_home="$(asdf where java 2>/dev/null)" && export JAVA_HOME="$java_home"
  fi
}

# asdfコマンドのラッパー（遅延読み込み）
asdf() {
  asdf_lazy_init
  command asdf "$@"
}

# asdf管理ランタイム使用時に自動初期化（evalを避けて直接定義）
node() { asdf_lazy_init; unset -f node; command node "$@"; }
npm() { asdf_lazy_init; unset -f npm; command npm "$@"; }
npx() { asdf_lazy_init; unset -f npx; command npx "$@"; }
python3() { asdf_lazy_init; unset -f python3; command python3 "$@"; }
pip3() { asdf_lazy_init; unset -f pip3; command pip3 "$@"; }
java() { asdf_lazy_init; unset -f java; command java "$@"; }
javac() { asdf_lazy_init; unset -f javac; command javac "$@"; }
mvn() { asdf_lazy_init; unset -f mvn; command mvn "$@"; }
gradle() { asdf_lazy_init; unset -f gradle; command gradle "$@"; }
gws() { asdf_lazy_init; unset -f gws; command gws "$@"; }
vercel() { asdf_lazy_init; unset -f vercel; command vercel "$@"; }
terraform() { asdf_lazy_init; unset -f terraform; command terraform "$@"; }

# --- atuin ---
if command -v atuin &>/dev/null; then
  _atuin_cache="${XDG_CACHE_HOME:-$HOME/.cache}/atuin-init.zsh"
  if ! _cache_valid "$_atuin_cache"; then
    _cache_update "$_atuin_cache" atuin init zsh
  fi
  source "$_atuin_cache"
  unset _atuin_cache
fi

