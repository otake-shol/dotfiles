# AGENTS.md

dotfiles リポジトリ。Orcaを主要エディタ・IDEとするmacOS開発環境をGNU Stow + Homebrewで再現する個人設定。

## 構成

```
dotfiles/
├── bootstrap.sh       # 初回セットアップ
├── Makefile           # Stow 操作（install/check/lint/doctor）
├── Brewfile           # Homebrew パッケージ定義
└── stow/              # Stow パッケージ（claude/git/zsh など）
```

各 `stow/<pkg>/` 配下の構造は `$HOME` にミラーされる。`stow/claude/.claude/` → `~/.claude/`。

## 開発コマンド

```bash
make lint        # ShellCheck 実行
make check       # Stow ドライラン
make install     # 全パッケージインストール
make doctor      # stow 同期＋壊れリンク検出＋実機とのずれ（フックの失敗・Brewfile・Orca）
make validate    # lint＋README整合＋構文＋絶対パス/local-state混入検査
```

編集中は変更に対応する最小の検証を使う。OVSでは `make design-test DESIGN_TESTS=stow/design/.config/otake/visual-system/test/contrast.test.mjs` のように対象を絞れる。検査器の判定やテストを変更した場合は `make design-mutation` も実行する。
コミット前は対象を絞らず `make validate` を通す。必須チェックが成功した後は新しい変更・失敗・未解決の懸念がない限り再実行しない。スキップは成功と区別して報告する。
`make doctor` が「⚠ doctor pass」で終わったら、作業と無関係でも警告の内容を報告する。

## 規約

- **シェルスクリプト**: `#!/bin/bash` + `set -euo pipefail`、`local` 宣言、ShellCheck 準拠
- **コミット**: Conventional Commits（`feat`, `fix`, `docs`, `refactor`, `chore` 等）。日本語本文OK
- **ステージ**: 対象のパスを書く。`git add -A`・`git add -u`・`git add .`・`git commit -a` は使わない。`~/.claude` がこのリポジトリへのリンクで、他のセッションやアプリの変更が作業ツリーに混ざるため（Claude Code ではリポジトリ直下の `.claude/settings.json` が拒否する）
- **ブランチ**: `master` 直接コミット可（個人リポジトリ）
- **フォーマッタ**: Prettier（JSON/MD。プロジェクトに入っている場合）。シェルは ShellCheck で検査し、自動整形はしない
- **スキル**: 新規作成・手順や判断基準の改修の前に [docs/skill-design.md](docs/skill-design.md) を読む
- **docs/**: OKF バンドル。新しい文書は1概念1ファイルで frontmatter に `type` を書き、`docs/index.md` と `docs/log.md` も更新する（手順は `okf` スキル、検査は `make docs-check`）

## 変更時のルール（コミット前に必ず）

リポジトリに変更を加えたら、**コミット前に `make validate` を通す**。validate は lint・README整合・TOML/JSON/.mjs 構文・絶対パス混入・Codex local-state 混入をまとめて検査する。

- **修正対象だけ直して終わりにしない。** その変更が波及する派生物（README の件数、構文、リンク等）も同じコミットで揃える
- validate が落ちたら、出力に表示される**修復コマンドを実行してから**コミットする
  - 例: Brewfile のパッケージを増減 → `make readme-sync`（README のパッケージ件数を同期）
  - 例: stow パッケージを増減 → `make readme-sync`（同上）
  - 例: スキル・コマンド・エージェントのファイルを増減 → `make cloud-manifest`（クラウドへ展開する一覧を同期）
  - 例: グローバルの `CLAUDE.md` か Codex の `AGENTS.md` の共通節（資料文体ルールなど）を直した → もう片方にも同じ文面を入れる（確認は `make instructions-check`）
- 「変更 → validate → 落ちたら修復 → 再 validate → green を確認 → commit」を1セットとする

## 触ってはいけないもの

- `.env`, `*credentials*`, `*.key`, `~/.ssh/` 配下のファイルは読み書き禁止
- `1Password` 関連の設定（外部ツール管理）
- `stow/claude/.claude/settings.json` の `permissions` セクションは慎重に（hooks/MCP が壊れる）

## 危険な操作（実行前に必ず確認を取る）

- `rm -rf`, `git reset --hard`, `git push --force`
- `brew uninstall`（Brewfile の同期が崩れる）
- `stow -D`（シンボリックリンク削除）

## このリポジトリで多い作業

- Brewfile へのパッケージ追加／コメント整理
- `stow/<pkg>/` 配下の設定ファイル編集
- `Makefile` ターゲット追加
- Claude Code / Codex 用設定（hooks, MCP, AGENTS.md, CLAUDE.md）の調整

## 関連

- 詳細な開発者向け規約は `~/.claude/CLAUDE.md` および `~/.claude/environment.md` を参照（Claude Code 利用時の追加コンテキスト）
