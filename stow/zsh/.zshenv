# .zshenv - すべての zsh 起動（対話・非対話・スクリプト）で最初に読まれる
#
# Claude Code 等の Bash ツールはシェルスナップショットから関数のみ復元し、
# .zshrc 由来の export は引き継がれない。全シェルへ確実に届けたい
# 環境変数はここに置く。

# .nvmrc の「22」のような大まかな指定を、入れてある版のうち最新で解決する（~/.asdfrc の legacy_version_file と組で使う）。
# 入っていない系列は asdf install nodejs <版> で入れる。
export ASDF_NODEJS_LEGACY_FILE_DYNAMIC_STRATEGY=latest_installed

# zoxide doctor 警告を抑止。init はキャッシュ経由（tools.zsh）かつ .zshrc 末尾でないため誤検知する。
export _ZO_DOCTOR=0
