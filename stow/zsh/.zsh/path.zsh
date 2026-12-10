# path.zsh - asdf の shims を PATH の先頭に置く
#
# Homebrew の node（/opt/homebrew/bin）が asdf より前にあると、プロジェクトの
# .tool-versions（例: nodejs 22.13.0）が効かず Homebrew の版が動く（2026-12-10 に確認）。
# 指定のない場所では ~/.tool-versions の `nodejs system` で Homebrew の node に戻る。
#
# 読み込む場所:
#   - .zshrc（対話シェル。Claude Code のシェルもここから作られる）
#   - ~/.zprofile（ログインシェル。Codex は zsh -lc で実行する）
#     macOS の /etc/zprofile が PATH を並べ直すため、.zshenv では効かない。
#     ~/.zprofile はインストーラが書き足すので dotfiles では管理せず、bootstrap.sh が1行足す。
_asdf_shims="${ASDF_DATA_DIR:-$HOME/.asdf}/shims"
if [[ -d "$_asdf_shims" ]]; then
  path=("$_asdf_shims" ${path:#$_asdf_shims})
fi
unset _asdf_shims
