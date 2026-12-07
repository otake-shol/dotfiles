---
type: Guide
title: Issue から PR までを流すファクトリーライン
description: factory ラベルの Issue を起点に、worktree・実装・ゲート・独立検証・PR 作成を1本につなぐ /factory コマンドの工程と担当、未整備の範囲の一覧。
tags: [claude-code, operations, quality]
---

# 概要

実装・検証・レビュー・出荷の部品（エージェント、コマンド、hook）は個別に揃っていたが、1件の作業を最初から最後まで流す手順が無く、人が工程ごとに起動していた。`/factory` コマンド（`stow/claude/.claude/commands/factory.md`）は GitHub Issue を起点にこれらを1本につなぐ。2026-12-07 に追加した。

手順そのものはコマンド側にあり、この文書は工程と担当の対応、設計の理由、未整備の範囲を持つ。

# 工程と担当

| 工程 | 担当 | 入力 | 出力 |
|---|---|---|---|
| 取り込み | メイン | `factory` ラベルの Issue | やること、受け入れ条件 |
| worktree 作成 | メイン | デフォルトブランチの最新 | `factory/issue-<番号>` ブランチと worktree |
| 実装 | `coder-std`（仕様確定時）またはメイン（設計判断を含むとき） | Goal / Constraints / Acceptance Criteria | コミット |
| ゲート実行 | メインまたは `verify-lite` | リポジトリのゲートコマンド | 各ステップの合否 |
| 独立検証 | `verifier` | 受け入れ条件と差分 | 合格 / 不合格 / 判定不能 |
| PR 作成 | メイン | 検証済みのブランチ | `Closes #<番号>` を含む PR |
| マージ | 人 | PR | デフォルトブランチへの反映 |

# 設計の理由

- **起点を Issue にする**: 受け入れ条件を実装の前に文章で固定できる。条件が無い Issue は流さない
- **worktree で分ける**: 本体の作業ツリーに作業中の変更があっても影響しない。複数の Issue を並行で流せる
- **ゲートはリポジトリ側の定義を使う**: `npm run verify`、`make validate`、CI の検証ステップの順に探す。ラインが独自の合格基準を持つと CI と食い違う
- **worktree で通らないゲートは CI と同じ条件で実行する**: dotfiles の `make validate` は Stow のドライランが `$HOME` のリンク先（本体チェックアウト）を前提にするため、worktree からは必ず失敗する。空の `HOME` と `CI=true` を指定すると CI と同じ経路で通る。2026-12-07 に最初の1件を流して確かめた
- **独立検証に実装側の説明を渡さない**: 実装者の「完了」の主張を根拠にしない。受け入れ条件と差分と実行結果だけで判定する
- **マージは人が行う**: 変更理由と構造を人が説明できる状態を完了条件に含めるため

# 未整備の範囲

- **無人の起動**: 現在は人が `/factory` を実行する。`factory` ラベルの Issue を定期的に集めて起動するには、`orca/automations/` に precheck 付きの定義を足す（`bin/orca-dev-triage-precheck` と同じ型）
- **流れの計測**: 何件流れ、どの工程で止まったかの記録は無い
- **PR 後の追従**: CI 失敗やレビューコメントへの対応はこのラインに含まない

# 関連

- [Claude Code の運用原則の背景](/claude-code-operating-principles.md): 委譲と検証を前提にする理由
- [Claude Code の設定の構成と理由](/claude-code-settings.md): エージェントと hook の構成
