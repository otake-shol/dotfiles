# lazy.zsh - asdf の JAVA_HOME と atuin の初期化

# --- asdf ---
# asdf 0.16 以降は asdf.sh がなく、shims（path.zsh で PATH の先頭に置く）だけで動く。
# 以前の node・npm などの遅延読み込み用ラッパーは JAVA_HOME の設定以外していなかったため外した（2026-12-10）。
# JAVA_HOME は maven・gradle 用（asdf where は数ミリ秒）。
if command -v asdf &>/dev/null; then
  _java_home="$(asdf where java 2>/dev/null)" && export JAVA_HOME="$_java_home"
  unset _java_home
fi

# --- atuin ---
if command -v atuin &>/dev/null; then
  _atuin_cache="${XDG_CACHE_HOME:-$HOME/.cache}/atuin-init.zsh"
  if ! _cache_valid "$_atuin_cache"; then
    _cache_update "$_atuin_cache" atuin init zsh
  fi
  source "$_atuin_cache"
  unset _atuin_cache
fi

