# 環境・技術設定

CLAUDE.md から分離した技術スタック、ツール設定、開発環境の詳細。

---

## 技術スタック

- React / Next.js / TypeScript（厳格モード推奨）
- Node.js / Java（API開発）
- パッケージマネージャー: プロジェクトのlock fileに従う
- Gitフロー: git-flow基本、個人開発はmasterへの直接プッシュもOK

---

## コードスタイル

- 命名規則・型定義: プロジェクトの既存ルールに従う
- コメント: 関数やコンポーネントにはJSDocを書く
- コミットメッセージ: **Conventional Commits**（feat, fix, docs, refactor, test, chore等）
- シェルスクリプト: `#!/bin/bash` + `set -euo pipefail`、`local`宣言、ShellCheck準拠

---

## テスト

- **Vitest**（推奨）/ Jest / React Testing Library / Playwright（E2E）
- 意味のないアサーション禁止、ハードコード禁止、`if (testMode)` 禁止
- Red-Green-Refactor で進める

---

## Hooks・スクリプト

| Hook | イベント | 用途 |
|------|---------|------|
| auto-format.sh | PostToolUse (Edit\|Write) | Prettier/shfmtで自動フォーマット |
| notify.sh | Notification | cmux/macOS通知 |
| cmux claude-hook | SessionStart / Stop | cmuxへのセッション開始・終了通知 |
| remote-session-check.sh | SessionStart (startup) | claude.ai/code 側に溜まったリモートセッションの検知 |
| Orca の agent hook | ほぼ全イベント | Orca へのエージェント状態の通知（Orca が自動で書き込む。手で編集しない） |
| プロンプト型 | PreCompact | コンパクション前に重要情報を要約 |

完了検証（verify）はグローバルの Stop hook では行わず、各リポジトリの `npm run verify` ＋ CI ＋リポジトリ単位の Stop hook で担保（engineering-quality.md 参照）。

手動: `verify.sh`（型+Lint+テスト+`make validate`。実行できたチェックが0件なら終了コード2で「検証していない」と返す）

---

## パーミッション

`defaultMode: auto` ＋ Bash は**読み取り系だけ allow**（git status/log/diff/show、grep、sed -n、ls、cat、head、tail、wc など）＋ deny/ask でゲート。詳細は `settings.json` を参照。

- `Bash(*)` は入れていない。入れると CLI でも Bash が auto mode の判定を通らなくなるため
- SDK 経由のホスト（Orca など）では auto mode の判定が効かず、allow 外の Bash はすべて承認を求められる。読み取り系の allow はその対策（2026-11-03）

- **deny**: .env/credentials/SSH鍵の読み取り、.env の編集（`.env.tpl` を含む）、rm -rf、sudo、curl|sh
- **ask**: git push --force/-f、git reset --hard/rebase/clean、wget、npm publish（通常の git push は許可）
- curl は ask から外し、auto mode の判定に任せる（2026-11-14）
- 2026-11-29 に Write ツールで確かめた挙動:
  - Read の deny に一致するパスは Write でも書けない（`credentials*` で確認。エラーは「covered by a Read deny rule」）。`.env` 系は Read の deny だけで書き込みも止まるため、Edit の deny は明示のための重複
  - `**/.env.*` のような先頭に `/` や `~` の無いパターンは作業ディレクトリ配下でだけ拒否された。作業ディレクトリの外に置いた `.env.test` は書き込めた
  - Edit の deny だけで Write が止まるかは切り分けていない（同じパスに Read の deny もあるため）
- 未接続の MCP（github / gws / hourei / tax-law）の allow は `bootstrap.sh` で復元したときのために残している

---

## MCPサーバー

定義は `~/.claude.json`（dotfiles 管理外）。**復元手順の正は `bootstrap.sh` セクション6**（context7 / playwright / github / hourei / tax-law / mf-ca / gws を `claude mcp add --scope user` で一括登録）。

現在このマシンで有効なのは **context7**（ドキュメント参照）と **playwright**（ブラウザ自動化・E2Eテスト）のみ。

Gmail / Google Calendar / Google Drive は claude.ai 側コネクタで接続済み（旧 gws MCP の代替）。
GitHub 操作は `gh` CLI を使用。

---

## プラグイン・エージェント

- **vercel**（claude-plugins-official）: Next.js/Vercel 関連スキル約30個。スキルのメタデータは毎セッション読み込まれるため、従量課金では固定コスト要因。不要になったら `/plugin` で無効化を検討
- エージェント: ビルトイン（Explore/Plan 等）＋ `~/.claude/agents/` のカスタムエージェント（explore-lite / verify-lite / coder-std / verifier）。使い分けは CLAUDE.md の「委譲ルーティング」

dotfiles リポジトリの構成と開発コマンドは dotfiles の `AGENTS.md` を参照。
