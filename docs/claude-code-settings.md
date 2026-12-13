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
| auto-format.sh | PostToolUse (Edit\|Write) | プロジェクトの Prettier・ESLint で自動フォーマット（シェルは対象外） |
| notify.sh | Notification | macOS通知 |
| Orca の agent hook | ほぼ全イベント | Orca へのエージェント状態の通知（Orca が自動で書き込む。手で編集しない） |
| pre-compact.sh | PreCompact | コンパクションの要約に残す項目を指示（制約の原文・失敗した手・検証結果・STATE.md） |

- 完了検証（verify）はグローバルの Stop hook では行わない。各リポジトリの `npm run verify` と CI、リポジトリ単位の Stop hook で担保する（`stow/claude/.claude/engineering-quality.md`）
- 手動の検証は `verify.sh`。型チェック、Lint、テスト、`make validate` を実行し、実行できたチェックが0件なら終了コード2で「検証していない」と返す
- PreCompact が対応する型は command・http・mcp_tool だけ。2026-12-13 まで prompt 型を置いていたが、直近90日のコンパクション181回に対して実行記録は0件だった。command 型は終了コード0のときの標準出力が要約への指示になる（上限10,000字。終了コード2はコンパクションを止める）。`/compact` を実行し、デバッグログの `PreCompact:manual … completed with status 0` と、要約に指示の4項目が入ることを確かめた（2026-12-13）
- 型とイベントの対応、参照するスクリプトの有無は `make test-hooks` が検査する（対応表の出典は公式の hooks リファレンス）
- 実行時の失敗は `make doctor` が会話ログの `hook_non_blocking_error` から数える。設定を最後に変えてから（最長24時間）に3セッション以上で失敗していれば fail、1〜2セッションなら警告。ログの残る 2026-09-15 から 12-08 までに cmux のフックが約4,000回失敗し続けたのに気づけなかったため（2026-12-13）

# パーミッション

`defaultMode: auto` にして、Bash は読み取り系だけを allow に入れ（git status/log/diff/show、grep、sed -n、ls、cat、head、tail、wc など）、deny と ask でゲートする。

- `Bash(*)` は入れていない。入れると CLI でも Bash が auto mode の判定を通らなくなるため
- SDK 経由のホスト（Orca など）では auto mode の判定が効かず、allow 外の Bash はすべて承認を求められる。読み取り系の allow はその対策（2026-11-03）
- deny: .env/credentials/SSH鍵の読み取り、.env の編集（`.env.tpl` を含む）、rm -rf、sudo、curl|sh
- ask: git push --force/-f、git reset --hard/rebase/clean、wget、npm publish（通常の git push は許可）
- `git push --no-verify` も ask に入れた（2026-12-14）。dotfiles と talks の push 前の検査（公開してよい内容かの確認）を黙って飛ばせないようにするため。`git push origin master --no-verify` のように後ろに付けた形も止める
- 他人に届く操作も ask に入れた（2026-12-13）: Slack の送信・予約送信、Gmail の送信・返信・転送、`gh pr comment`・`gh issue comment`・`gh pr review`。ask に一致した操作は auto mode の分類器が自動で通せない。分類器がコネクタの送信をどう扱うかは公式ドキュメントに書かれていないため、ルールで決めた。ログの残る約90日で Slack・Gmail の送信は0回、`gh` のコメントとレビューは4回で、確認が増える場面はほとんど無い。下書きの作成（`slack_send_message_draft`・`create_draft`）は送信ではないので入れていない
- curl は ask から外し、auto mode の判定に任せる（2026-11-14）
- ファイル操作の allow は `Edit(./**)`・`Write(./**)` だけ。`Read(*)`・`Glob(*)`・`Grep(*)` は既定の動き（作業フォルダ内は確認なし）と同じで、2.1.317 以降は起動時に警告が出るため外した。`Edit(*)`・`Write(*)` も同じ警告が出るため、作業フォルダ内に限る意図をパスで書いた（2026-12-10）

## dotfiles だけのルール（プロジェクト設定）

リポジトリ直下の `.claude/settings.json` がまとめてステージを拒否する（2026-12-13）。対象は `git add -A`・`--all`・`-u`・`--update`・`.` と `git commit -a`・`--all`。

- `~/.claude` がこのリポジトリへのリンクで、他のセッションやアプリの変更が作業ツリーに混ざる。2026-12-13 に別のセッションの `git add -u` が無関係な未コミットの変更を1つのコミットに巻き込んだ
- 全リポジトリには入れていない。ログの残る約90日のステージ約1,300回のうち約480回がまとめてステージで、最多の Obsidian Vault（205回）は未コミットを残さないことを優先している。ほかのリポジトリはグローバルの `CLAUDE.md`「コミットと対外発信」の決まりで扱う
- プロジェクト設定はセッションを開いたリポジトリで決まる。dotfiles で開いたセッションはほかのリポジトリへ `cd` や `git -C` で移っても拒否される。ほかのリポジトリで開いたセッションが dotfiles にコミットする場合は拒否されない
- プロジェクト設定には制限（deny・ask）だけを書く。公開リポジトリなので、clone して Claude Code で開いた人にもそのまま適用されるため
- ルールの照合は安全の境界ではない（`sh -c` などを挟むと一致しない）。習慣を直すための仕組みとして使う
- 決めたルールが消えていないかは `make test-permissions` が検査する

## 確かめた挙動

2026-12-13 に dotfiles のセッションで Bash ツールから確かめた（ステージは `-n` のドライラン、または使い捨てのリポジトリで実行）。

| 試したこと | 結果 |
|---|---|
| `git add -A -n`・`git add --all -n`・`cd <dir> && git add -u -n` | 拒否 |
| `git -C <dir> add -A -n`・`git add .`・`git commit -a --dry-run` | 拒否 |
| `git add -n .gitignore`・`git add -n ./b.txt`（対照: パスを書く） | 成功 |
| `git commit --amend --dry-run --no-edit`（対照: `-a` で始まらない） | 成功 |
| 非対話の子セッション（`claude -p`、allow に `Bash(gh pr *)`）で `gh pr view --help` | 成功 |
| 同じ子セッションで `gh pr comment --help`（ask に一致） | 拒否（確認できる相手がいないため） |

- プロジェクト設定の deny はファイルを置いた直後から実行中のセッションに効いた
- ask は allow より先に効く。確認できない非対話の実行では拒否になる
- Slack と Gmail の ask は実際の送信で試していない。ツール名はセッションのツール一覧と照合した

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

## auto モードの環境記述とキーバインド

- `autoMode.environment` は分類器がユーザーレベルの設定からだけ読み、全プロジェクトに効く。dotfiles 専用の記述だったため、github.com/otake-shol 配下の自分のリポジトリ全体を信頼先とし、公開の dotfiles・talks への push だけを公開扱いにした。既定の項目を失わないよう先頭に `"$defaults"` を入れた（2026-12-12）。talks は 2026-12-13 に非公開にしたが、main への push で各デッキが talks.otake-shol.com に配信されるため公開扱いを続ける
- `keybindings.json` のアクション名は `名前空間:動作` か `command:<名前>`。`clear`・`retry` など一覧に無い名前は読み飛ばされていたため外し、`ctrl+shift+c` を `command:copy` にした（2026-12-12）
- auto-format.sh の shfmt は未導入で動いていなかった。導入すると既存スクリプトが一斉に整形されるため、分岐を外した（2026-12-12）

# MCPサーバー

- 定義は `~/.claude.json`（dotfiles 管理外）。復元手順の正は `bootstrap.sh` のセクション6（context7 / playwright を `claude mcp add --scope user` で登録）。github / hourei / tax-law / mf-ca / gws は90日の利用が0回のため、2026-12-11 に登録と allow から外した
- 現在このマシンで有効なのは context7（ドキュメント参照）と playwright（ブラウザ自動化・E2Eテスト）のみ
- Gmail / Google Calendar / Google Drive は claude.ai 側コネクタで接続済み（旧 gws MCP の代替）
- GitHub 操作は `gh` CLI を使う

# プラグイン・エージェント

- vercel（claude-plugins-official）: 2026-12-10 に無効化し、2026-12-11 にアンインストールした。90日でスキルの利用が0回で、スキルの一覧が毎セッション読み込まれていたため。Vercel の操作は claude.ai の Vercel コネクタで足りている。必要になったら `/plugin` で入れ直す
- エージェント: ビルトイン（Explore/Plan 等）と `stow/claude/.claude/agents/` のカスタムエージェント（coder-std / verifier。explore-lite・verify-lite は90日使われなかったため 2026-12-10 に削除）。使い分けは `stow/claude/.claude/CLAUDE.md` の「委譲ルーティング」

# 関連

- [Claude Code の課金とコストの目安](/claude-code-cost.md): プラグインやコンテキスト量がコストに効く理由
- [Claude Code の運用原則の背景](/claude-code-operating-principles.md): 権限確認を減らす方針の出どころ
