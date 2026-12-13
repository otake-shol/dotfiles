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

- 切替は `/model <alias>` と `/effort <level>`。どちらも選んだ値を既定として settings.json に保存する（モデルは `model`、effort はモデルごとに `modelSettings`）。`~/.claude` は dotfiles へのリンクのため、保存した値は dotfiles の差分になる
- そのセッションだけ変えるときは `/model` か `/effort` で一覧を開き、Enter の代わりに `s` を押す（v2.1.257 以降）。`claude --model <alias>` で起動しても既定は変わらない。`/effort max` はそのセッションだけに効く
- 既定の effort は Fable 5.2・Opus 5.5・Sonnet 5.5・Haiku 5.5 が medium、Opus 4.7 が xhigh、ほかのモデルが high。ユーザー設定の最上位の `effortLevel` は Fable 5.2・Opus 5.5・Sonnet 5.5・Haiku 5.5 とそれ以降のモデルでは無視されるため、settings.json に置かない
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

# 出典

2026-12-14 に確認。

- effort とモデルの切替: https://code.claude.com/docs/en/model-config
