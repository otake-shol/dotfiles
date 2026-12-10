---
type: Reference
title: Claude Code の設定の構成と理由
description: このリポジトリで管理する Claude Code の hooks・パーミッション・MCP・プラグイン・エージェントについて、何を設定しているかとその理由の一覧。
tags: [claude-code, settings]
---

# 概要

`stow/claude/.claude/settings.json` と周辺ファイルが何を設定しているかと、そう決めた理由をまとめる。設定を変えるときと、挙動の原因を調べるときに参照する。全セッションで読まれる `stow/claude/.claude/environment.md` から 2026-11-29 に移した。設定値そのものは `settings.json` が正で、この文書は理由と確かめた挙動を持つ。

# Hooks・スクリプト

| Hook | イベント | 用途 |
|------|---------|------|
| auto-format.sh | PostToolUse (Edit\|Write) | Prettier/shfmtで自動フォーマット |
| notify.sh | Notification | macOS通知 |
| remote-session-check.sh | （フックからは外した。手動で `--status`） | claude.ai/code 側に溜まったリモートセッションの件数の確認。起動のたびに警告が出続けていたため、2026-12-10 に SessionStart から外した |
| Orca の agent hook | ほぼ全イベント | Orca へのエージェント状態の通知（Orca が自動で書き込む。手で編集しない） |
| プロンプト型 | PreCompact | コンパクション前に重要情報を要約 |

- 完了検証（verify）はグローバルの Stop hook では行わない。各リポジトリの `npm run verify` と CI、リポジトリ単位の Stop hook で担保する（`stow/claude/.claude/engineering-quality.md`）
- 手動の検証は `verify.sh`。型チェック、Lint、テスト、`make validate` を実行し、実行できたチェックが0件なら終了コード2で「検証していない」と返す

# パーミッション

`defaultMode: auto` にして、Bash は読み取り系だけを allow に入れ（git status/log/diff/show、grep、sed -n、ls、cat、head、tail、wc など）、deny と ask でゲートする。

- `Bash(*)` は入れていない。入れると CLI でも Bash が auto mode の判定を通らなくなるため
- SDK 経由のホスト（Orca など）では auto mode の判定が効かず、allow 外の Bash はすべて承認を求められる。読み取り系の allow はその対策（2026-11-03）
- deny: .env/credentials/SSH鍵の読み取り、.env の編集（`.env.tpl` を含む）、rm -rf、sudo、curl|sh
- ask: git push --force/-f、git reset --hard/rebase/clean、wget、npm publish（通常の git push は許可）
- curl は ask から外し、auto mode の判定に任せる（2026-11-14）
- ファイル操作の allow は `Edit(./**)`・`Write(./**)` だけ。`Read(*)`・`Glob(*)`・`Grep(*)` は既定の動き（作業フォルダ内は確認なし）と同じで、2.1.317 以降は起動時に警告が出るため外した。`Edit(*)`・`Write(*)` も同じ警告が出るため、作業フォルダ内に限る意図をパスで書いた（2026-12-10）
- 未接続の MCP（github / gws / hourei / tax-law）の allow は `bootstrap.sh` で復元したときのために残している

## 確かめた挙動

2026-11-29 に Write ツールで確かめた。

| 試したこと | 結果 |
|---|---|
| Read の deny だけがあるパス（`credentials*`）への Write | 拒否（「covered by a Read deny rule」） |
| Edit の deny だけがあるパス（存在しない `~/.bashrc`）への Write | 拒否（「in a directory that is denied」） |
| どの deny にも一致しないホーム直下の新規ファイルへの Write（対照） | 成功 |
| 作業ディレクトリ配下の `.env.*` への Write | 拒否 |
| 作業ディレクトリの外に置いた `.env.test` への Write | 成功 |

- Read の deny と Edit の deny はどちらも単独で Write を止める。`.env` 系には両方を入れている。片方を緩めても書き込みは止まる
- `**/.env.*` のように先頭に `/` や `~` の無いパターンは作業ディレクトリ配下にだけ効く。別の場所の `.env` を守るには `~/` か `//` で始まるパターンが要る

# MCPサーバー

- 定義は `~/.claude.json`（dotfiles 管理外）。復元手順の正は `bootstrap.sh` のセクション6（context7 / playwright / github / hourei / tax-law / mf-ca / gws を `claude mcp add --scope user` で一括登録）
- 現在このマシンで有効なのは context7（ドキュメント参照）と playwright（ブラウザ自動化・E2Eテスト）のみ
- Gmail / Google Calendar / Google Drive は claude.ai 側コネクタで接続済み（旧 gws MCP の代替）
- GitHub 操作は `gh` CLI を使う

# プラグイン・エージェント

- vercel（claude-plugins-official）: 2026-12-10 に無効化（`enabledPlugins` で false）。90日でスキルの利用が0回で、スキルの一覧が毎セッション読み込まれていたため。Vercel の操作は claude.ai の Vercel コネクタで足りている。必要になったら `/plugin` で有効に戻す
- エージェント: ビルトイン（Explore/Plan 等）と `stow/claude/.claude/agents/` のカスタムエージェント（coder-std / verifier。explore-lite・verify-lite は90日使われなかったため 2026-12-10 に削除）。使い分けは `stow/claude/.claude/CLAUDE.md` の「委譲ルーティング」

# 関連

- [Claude Code の課金とコストの目安](/claude-code-cost.md): プラグインやコンテキスト量がコストに効く理由
- [Claude Code の運用原則の背景](/claude-code-operating-principles.md): 権限確認を減らす方針の出どころ
