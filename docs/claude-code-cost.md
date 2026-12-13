---
type: Reference
title: Claude Code の課金とコストの目安
description: Claude Code の effort・fast mode・prompt cache・料金について、コストを判断するときに参照する値と注意点の一覧。
tags: [claude-code, cost]
---

# 概要

Claude Code を従量課金で使うときにコストへ効く設定と料金の目安をまとめる。モデルと effort の使い分けの方針は `stow/claude/.claude/CLAUDE.md` の「モデル・effort の使い分け」にあり、この文書はその根拠になる数値と注意点を持つ。料金や課金の話題のときだけ参照する。

料金・fast mode とモデル・effort の切替は 2026-12-14 に公式の文書で確かめた（末尾の出典）。そのほかの項目は 2026-11 に CLAUDE.md から移したもの。料金は改定されるため、金額を根拠に判断するときは公式の料金表で確かめる。

# effort

- 切替は `/model <alias>` と `/effort <level>`。どちらも選んだ値を既定として settings.json に保存する（モデルは `model`、effort はモデルごとに `modelSettings`）。`~/.claude` は dotfiles へのリンクのため、保存した値は dotfiles の差分になる
- そのセッションだけ変えるときは `/model` か `/effort` で一覧を開き、Enter の代わりに `s` を押す（v2.1.257 以降）。`claude --model <alias>` で起動しても既定は変わらない。`/effort max` はそのセッションだけに効く
- 既定の effort は Fable 5.2・Opus 5.5・Sonnet 5.5・Haiku 5.5 が medium、Opus 4.7 が xhigh、ほかのモデルが high。ユーザー設定の最上位の `effortLevel` は Fable 5.2・Opus 5.5・Sonnet 5.5・Haiku 5.5 とそれ以降のモデルでは無視されるため、settings.json に置かない
- 未対応の effort 値はそのモデルの上限に自動で fallback する（例: Opus 4.6 で xhigh → high）
- thinking は output トークンとして課金される。コスト優先のセッションは effort を low〜medium に落とす（一覧で選んで `s` を押す）

# fast mode

- fast mode（`/fast`）は Fable 5.2 と Opus 5.5 で使える（Opus 5 は research preview）。料金は通常の2倍（Fable 5.2 は input $16・output $80、Opus 5.5 は input $8・output $40）
- サブスクリプション（Pro・Max など）ではプランの利用枠に残りがあっても利用クレジットから引かれる。利用クレジットを有効にしていないと使えない
- ライブデバッグなどの対話作業向け。バッチや長時間タスクでは使わない
- 会話の途中で初めて ON にすると、それまでの会話が fast mode の料金のキャッシュ書き込みとして課金される。通常速度とはキャッシュが別のため、切り替えるたびに会話の一部か全部がまた課金される。使うならセッション開始時に ON にする

# prompt cache

- TTL は5分または1時間。セッションによって異なり、overage 時は5分に落ちる
- 実際の残り時間は statusline のキャッシュ表示（`あとNm` / `❄cold`）で確認する
- 冷えてから再開すると全コンテキストを再書き込みする。cache write は input の1.25倍（5分 TTL）か2倍（1時間 TTL）。cache read は Fable 5.2 が0.025倍、Opus 5.5 と Sonnet 5.5 が0.05倍、Haiku 5.5 などほかのモデルが0.1倍
- 長い CLAUDE.md や巨大なコンテキストほど再開コストが増える

# 料金の目安

100万トークンあたりの API の定価。

| モデル | input | output | cache write（5分） | cache write（1時間） | cache read |
|--------|-------|--------|-------------------|---------------------|------------|
| Fable 5.2 | $8 | $40 | $10 | $16 | $0.20 |
| Opus 5.5 | $4 | $20 | $5 | $8 | $0.20 |
| Sonnet 5.5 | $2 | $10 | $2.50 | $4 | $0.10 |
| Haiku 5.5 | $0.10 | $0.50 | $0.125 | $0.20 | $0.01 |

Haiku 5.5 は10万トークン以下のプロンプトの値。10万トークンを超えるプロンプトではどの項目も5倍になる。

# 出典

2026-12-14 に確認。

- 料金: https://platform.claude.com/docs/en/about-claude/pricing
- fast mode: https://code.claude.com/docs/en/fast-mode
- effort とモデルの切替: https://code.claude.com/docs/en/model-config
