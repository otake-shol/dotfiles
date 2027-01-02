---
okf_version: "0.2"
---

# dotfiles docs

このディレクトリは OKF（Open Knowledge Format）のバンドル。書き方は `okf` スキル（`stow/agents/.agents/skills/okf/SKILL.md`）、検査は `make docs-check`。

# 規約

* [自作スキルの設計規約](skill-design.md) - このリポジトリで管理する Agent Skills（Claude Code・Codex 共通）の作り方と改修の規約。

# 参照

* [Claude Code の課金とコストの目安](claude-code-cost.md) - Claude Code の effort・fast mode・prompt cache・料金について、コストを判断するときに参照する値と注意点の一覧。
* [Claude Code の設定の構成と理由](claude-code-settings.md) - このリポジトリで管理する Claude Code の hooks・パーミッション・MCP・プラグイン・エージェントについて、何を設定しているかとその理由の一覧。
* [Claude Code のクラウド環境へのユーザー設定の展開](claude-code-cloud-setup.md) - クラウドのセッションに引き継がれないグローバルの指示・エージェント・コマンド・スキルを、Setup script から公開 dotfiles を取得して ~/.claude へ置く仕組みと、登録手順、確かめ方、実セッションでの確認結果、未検証の範囲。
* [Claude Code の運用原則の背景](claude-code-operating-principles.md) - 委譲・自律・検証の運用原則について、人間側の運用で「やめること」6つと出典をまとめた文書。
* [Issue から PR までを流すファクトリーライン](software-factory-line.md) - factory ラベルの Issue を起点に、worktree・実装・ゲート・独立検証・PR 作成を1本につなぐ /factory コマンドの工程と担当、未整備の範囲の一覧。
* [無料イラスト素材の探し先](illustration-sources.md) - スライド・動画・提案資料でイラストや歴史資料の画像が必要になったときに見るサイトと、使う前に確かめる条件の一覧。

# 入口

* [プロジェクト管理ツールの入口](project-management/README.md) - 目的に応じて既存のスキル・テンプレート・リポジトリを選ぶための一覧。
* [Claude Projects で AI-PMO を運用する事例](project-management/ai-pmo-claude-projects.md) - Claude Projects に進捗確認・日報・延期判断・議事録反映を定期実行させる LT 事例の要約と、個人事業の案件へ当てはめる際の対応表。
* [考える仕事まで AI に回させる AIPM の事例](project-management/ai-pm-thinking-work.md) - 仮説・論点・やることを番号でつないだリストと、文章で書いたスキルと「守ること」で、PM の考える仕事を AI に回させる LT 事例の要約。
