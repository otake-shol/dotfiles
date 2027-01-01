---
type: Guide
title: Claude Code のクラウド環境へのユーザー設定の展開
description: クラウドのセッションに引き継がれないグローバルの指示・エージェント・コマンド・スキルを、Setup script から公開 dotfiles を取得して ~/.claude へ置く仕組みと、登録手順、確かめ方、未検証の範囲。
tags: [claude-code, operations, cloud]
---

# 概要

Claude Code のクラウド環境（claude.ai/code）のセッションには、手元の `~/.claude` が引き継がれない。グローバルの `CLAUDE.md`、`coder-std` と `verifier`、`/factory` などが無い状態で動くため、手元と同じ手順で作業を任せられない。

クラウド環境の Setup script に短いランチャーを1回登録しておくと、セッションの起動前にこのリポジトリの公開分が `~/.claude` へ展開される。2027-01-02 に追加した。

手元の Mac で検証済みなのは、展開スクリプトとランチャーの動作（`make test-cloud`、Ubuntu 24.04 のコンテナでの実行）まで。クラウドの実セッションでの確認はまだ行っていない（「未検証の範囲」を参照）。

# 仕組み

1. クラウド環境の Setup script 欄に `templates/claude-cloud-launcher.sh` の中身を登録する
2. ランチャーが `raw.githubusercontent.com` から `bin/setup-cloud-claude` を取得して `--from-raw` で実行する
3. `bin/setup-cloud-claude` が `templates/claude-cloud-manifest.tsv`（取得元と配置先の一覧）を取得し、一覧のファイルを1つずつ取得して `~/.claude` と `~/.agents/design` へ置く
4. 展開の記録を `~/.claude/.dotfiles-cloud-setup` に書く

中身を直すときは dotfiles に push すればよく、Setup script 欄を貼り直す必要はない。

# 展開するものとしないもの

| 対象 | 扱い | 理由 |
|---|---|---|
| `CLAUDE.md`、`environment.md`、`engineering-quality.md` | 展開する | 手元と同じ指示で動かすため |
| `agents/`（`coder-std`、`verifier`） | 展開する | `/factory` の実装と独立検証に使うため |
| `commands/` | `release-ios` 以外を展開する | iOS のリリースは Xcode が要りクラウドでは動かない |
| スキル | このリポジトリに実体がある19個を展開する | Orca が入れるスキルと `mac-memory-relief` は Mac でしか使えない |
| `~/.agents/design/` | 展開する | `engineering-quality.md` が UI 作業の前に読むよう指示している |
| `settings.json`、`hooks/` | 展開しない | 通知や権限設定が Mac を前提にしている |
| Git 管理外のファイル（`profile.local.md`、個人用スキル） | 展開しない | 公開していない内容をクラウドへ持ち込まないため |

`settings.json` を展開しないため、`.env` や認証情報の読み書きを拒否するグローバルの deny ルールはクラウドでは効かない。作業対象のリポジトリの `.claude/settings.json` に書いた deny と ask は、そのリポジトリだけを付けたセッションで読み込まれる。

# 登録手順

1. claude.ai/code で、自分用の環境の設定を開く（共有の環境には登録しない。Setup script は環境の利用者全員が読める）
2. Setup script 欄に `templates/claude-cloud-launcher.sh` の中身を貼る
3. ネットワークアクセスが `raw.githubusercontent.com` を許可していることを確かめる（既定の許可リストと「Package managers only」に含まれる。「None」では取得できない）
4. 新しいセッションを、作業対象のリポジトリだけを付けて始める

dotfiles をセッションに付ける必要はない。付けると複数リポジトリのセッションになり、作業対象のリポジトリの `.claude/settings.json`（hooks、deny、ask）と `.mcp.json` が読み込まれなくなる。

# 確かめ方

新しいセッションで次を順に確かめる。

1. `cat ~/.claude/.dotfiles-cloud-setup` で展開の記録が出る（`files: 182` のように件数が入る）
2. `/context` の Memory files に `~/.claude/CLAUDE.md` が出る
3. `/factory` がコマンドの候補に出る。`/agents` に `coder-std` と `verifier` が出る
4. スキルの一覧に `okf` や `quality-bootstrap` が出る

1 で記録が無く、`~/.claude/CLAUDE.md` が「dotfiles のクラウド展開に失敗」で始まっていれば、取得か展開に失敗している。理由はそのファイルと Setup script のログに出る。

# 設計の理由

- **clone ではなく raw から取得する**: クラウドの GitHub プロキシは、セッションに付けていないリポジトリへの API とアーカイブ取得を公開リポジトリでも 403 にする。`raw.githubusercontent.com` は既定の許可リストにあり、公開リポジトリのコミット済みファイルを取得できると公式の文書が明記している
- **一覧をコミットしておく**: raw ではディレクトリの中身を一覧できない。`make cloud-manifest` で一覧を作り直し、`make test-cloud`（`make validate` に含まれる）がコミット済みの一覧とのずれを検出する
- **リンクではなくファイルを置く**: クラウドは Setup script の結果をスナップショットに保存して使い回す。リンク先のチェックアウトが後のセッションで同じパスにある保証が無い
- **全部そろってから置く**: 一部だけ届いた状態で `CLAUDE.md` が置かれると、失敗にセッション側から気づけない。作業用ディレクトリに全ファイルを取得してから展開先へ置く
- **ランチャーは必ず 0 で終わる**: Setup script が 0 以外で終わるとセッションが起動に失敗する。展開に失敗したときは `~/.claude/CLAUDE.md` に失敗を知らせる文面を書き、セッション側から利用者へ伝わるようにする
- **一覧のパスを検査する**: 取得した一覧の配置先が `.claude/` と `.agents/` の外を指していたら何も書かずに止まる
- **macOS の `$HOME` には展開しない**: Stow のリンク越しにリポジトリのファイルを書き換えてしまうため

# 反映のタイミング

Setup script の結果はスナップショットに保存され、以降のセッションでは Setup script が実行されない。スナップショットが作り直されるのは、Setup script か許可するネットワーク先を変えたときと、保存から約2日が過ぎたとき。dotfiles への push は最長で約2日遅れて反映される。すぐに反映したいときは Setup script 欄を編集して保存し直す。

スキルやコマンドのファイルを増減したら `make cloud-manifest` で一覧を作り直してコミットする。

# 未検証の範囲

- **`~/.claude` の agents・commands・skills が読み込まれるか**: 公式の文書が Setup script での配置を案内しているのは `~/.claude/CLAUDE.md` だけ。ほかは「リポジトリの `.claude/` にコミットする」と案内されている。実セッションで「確かめ方」の 3 と 4 を確認する。読み込まれなければ、必要なエージェントとコマンドを各リポジトリの `.claude/` にコミットする方式へ切り替える
- **Setup script の実行時に `curl` と外向きの通信が使えるか**: 公式の文書にパッケージ導入の例があるため使える見込みだが、実セッションでは未確認
- **グローバルの `CLAUDE.md` の中の Mac 前提の記述**: `@~/.claude/profile.local.md` の読み込みや Orca への言及はクラウドでは対象が無い。害は確認していない

# 出典

公式の文書は 2027-01-02 に取得した。ページに公開日と更新日の表記は無く、情報の時点は不明。

- クラウド環境（Setup script、引き継がれる設定、GitHub プロキシ、スナップショット）: https://code.claude.com/docs/en/cloud-environments.md
- 着想元の記事「今度こそクラウド環境に移行しよう」（2026-12-29 公開）: https://zenn.dev/kotosearch/articles/57131cd72a43f8

# 関連

- [Issue から PR までを流すファクトリーライン](/software-factory-line.md): クラウドで動かしたい `/factory` の工程
- [Claude Code の設定の構成と理由](/claude-code-settings.md): 展開しない `settings.json` の中身
