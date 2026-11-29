---
type: Reference
title: Claude Code の課金とコストの目安
description: Claude Code の effort・fast mode・prompt cache・料金について、コストを判断するときに参照する値と注意点の一覧。
tags: [claude-code, cost]
---

# 概要

Claude Code を従量課金で使うときにコストへ効く設定と料金の目安をまとめる。モデルと effort の使い分けの方針は `stow/claude/.claude/CLAUDE.md` の「モデル・effort の使い分け」にあり、この文書はその根拠になる数値と注意点を持つ。料金や課金の話題のときだけ参照する。

値は 2026-11 時点で CLAUDE.md に書かれていたものを移した。料金は改定されるため、金額を根拠に判断するときは公式の料金表で確かめる。

# effort

- 切替は `/model <alias>` と `/effort <level>`
- 未対応の effort 値はそのモデルの上限に自動で fallback する（例: Opus 4.6 で xhigh → high）
- thinking は output トークンとして課金される。コスト優先のセッションは `/effort low〜medium` に落とす

# fast mode

- fast mode（`/fast`）は Opus のみで料金は2倍
- ライブデバッグなどの対話作業向け。バッチや長時間タスクでは使わない
- セッション途中で ON にすると履歴分も fast 料金になる。使うならセッション開始時に ON にする

# prompt cache

- TTL は5分または1時間。セッションによって異なり、overage 時は5分に落ちる
- 実際の残り時間は statusline のキャッシュ表示（`あとNm` / `❄cold`）で確認する
- 冷えてから再開すると全コンテキストを再書き込みする。cache write は5分 TTL で1.25倍、1時間 TTL で2倍、cache read は0.1倍
- 長い CLAUDE.md や巨大なコンテキストほど再開コストが増える

# 料金の目安

input / output の100万トークンあたりの料金。

| モデル | input | output |
|--------|-------|--------|
| Opus 4.8 | $5 | $25 |
| Sonnet 5 | $3 | $15 |
| Haiku 4.5 | $1 | $5 |
