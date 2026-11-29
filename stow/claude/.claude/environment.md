# 環境・技術設定

CLAUDE.md から分離した技術スタックと開発環境の前提。

## 技術スタック

- React / Next.js / TypeScript（厳格モード推奨）
- Node.js / Java（API開発）
- パッケージマネージャー: プロジェクトのlock fileに従う
- Gitフロー: git-flow基本、個人開発はmasterへの直接プッシュもOK

## コードスタイル

- 命名規則・型定義: プロジェクトの既存ルールに従う
- コメント: 関数やコンポーネントにはJSDocを書く
- コミットメッセージ: **Conventional Commits**（feat, fix, docs, refactor, test, chore等）
- シェルスクリプト: `#!/bin/bash` + `set -euo pipefail`、`local`宣言、ShellCheck準拠

## テスト

- **Vitest**（推奨）/ Jest / React Testing Library / Playwright（E2E）
- 意味のないアサーション禁止、ハードコード禁止、`if (testMode)` 禁止
- Red-Green-Refactor で進める

## ツールと検証

- 完了検証はグローバルの Stop hook では行わず、各リポジトリの `npm run verify` ＋ CI ＋リポジトリ単位の Stop hook で担保（engineering-quality.md 参照）。手動は `~/.claude/hooks/verify.sh`
- GitHub 操作は `gh` CLI を使用。Gmail / Google Calendar / Google Drive は claude.ai 側コネクタ。MCP は context7（ドキュメント参照）と playwright（ブラウザ自動化・E2Eテスト）
- パーミッションは `defaultMode: auto` ＋読み取り系 Bash の allow ＋ deny/ask。`.env`・credentials・SSH鍵は読み書き禁止
- hooks・パーミッション・MCP・プラグインの設定内容と理由は dotfiles の `docs/claude-code-settings.md` を参照（設定を変えるときと挙動の原因を調べるときに読む）
- dotfiles リポジトリの構成と開発コマンドは dotfiles の `AGENTS.md` を参照
