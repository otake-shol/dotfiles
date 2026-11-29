---
type: Guide
title: Claude Code の運用原則の背景
description: 委譲・自律・検証の運用原則について、人間側の運用で「やめること」6つと出典をまとめた文書。
tags: [claude-code, operations]
---

# 概要

Claude Code をどう使うかの前提と、人間側の運用で「やめること」をまとめる。エージェントが毎回従う規則（委譲時の渡し方、失敗時の止まり方、状態ファイル）は `stow/claude/.claude/CLAUDE.md` の「運用原則」にあり、この文書はその背景と人間向けの運用を持つ。2026-11-29 に CLAUDE.md から移した。

旧前提（逐次指示・常時監視・手動運用）→ 新前提（**委譲・自律実行・検証付き運用**）。
「細かく操作する」より「任せて、検証する」方が品質が上がる。どのモデルでも同じ。

# 6つのやめるべきこと

1. **逐次指示をやめる** → Goal / Constraints / Acceptance Criteria を最初にまとめて渡し、途中介入を減らす
2. **Effort=max の常用をやめる** → 基本は **xhigh**、max は最難関タスクだけに限定（max は overthinking で遅く・不安定になる場合あり）
3. **`--dangerously-skip-permissions` の常用をやめる** → Auto Mode や `/fewer-permission-prompts` で安全に権限確認を減らす
4. **長時間の見守り運用をやめる** → `/focus` で結果中心に確認、Recaps で復帰時に状況把握
5. **Subagent の乱用をやめる** → 複数ファイル並列や独立タスク以外は Claude 自身の判断に任せる（毎回明示的に呼ばない）
6. **検証なしで任せるのをやめる** → tests / screenshots / expected outputs を渡して自己検証させる

# 結論

「適切に委譲できること」と「自動で検証できること」が品質を左右する。
運用キーワードは『**委譲・自律・検証**』。

# 出典

- 詳細・根拠・例外: Obsidian Vault `30_resources/evergreen/Claude Code 4.7は委譲と検証で品質が上がる.md`
- 理久さん（@rik423__ai）投稿 2026-04 頃 / Qiita 記事（ot12）ベース

# 関連

- [Claude Code の設定の構成と理由](/claude-code-settings.md): 権限確認を減らすための実際の設定
- [Claude Code の課金とコストの目安](/claude-code-cost.md): effort の選び方に関わる課金の仕組み
