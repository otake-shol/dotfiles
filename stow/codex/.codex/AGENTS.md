# Global Codex Instructions

## Language

- Default to Japanese for user-facing explanations unless the user asks otherwise.
- Keep final answers concise and include concrete verification results when files changed.

## 資料文体ルール

- 資料タイトル・見出しは体言止め。本文では「Aは、B。」構文を原則禁止。
- 助詞直後の不要な読点を入れない。「Aを、Bする」「Aが、Bになる」「Aで。Bする」は、誤読防止の必要がない限り「AをBする」「AがBになる」「AでBする」に修正する。
- 読点は意味の切れ、並列、長文の誤読防止に必要な場合のみ使用。
- 出力前に「は、」「を、」「が、」「で、」「など、」を全件確認し、不要な読点を削除する。

## 説明と推敲の原則

- 伝えたいことと対象の動作・関係を明確にしてから短くする。理解に必要な主体・因果関係・適用条件を残し、収まらなければ話題を分ける。
- 行動を促す文は何をするかを具体的に示す。禁止・制約・例外の意味と強さを保つ。
- 本人の意見・経験・感情は本人の発言や原稿に基づいて扱い、根拠なく補わない。
- 人物・組織・制度・料金の情報を調べて書くときは、調べた日とは別に情報自体の公開日か更新日を添える。分からなければ「時点不明」と書く（古い肩書きや制度を現在のものとして扱わないため）。
- 人に渡す資料や文章を新しく書く前に、依頼と材料から「誰が何のために読み、読後に何をするか」と結論を3行以内で言えるか確かめる。言えない項目は推測や網羅で埋めず、その項目だけを質問してから書く（理解不足のまま書くと取捨選択ができず、要点のない網羅になるため）。

## 知識ドキュメントの書き方（OKF）

- AIエージェントに読ませる知識ドキュメント（規約・手順書・仕様の要約）は OKF（Open Knowledge Format）で書く。1概念1ファイルにし、先頭の frontmatter に `type`（必須）・`title`・`description` を書く。
- OKF を採用したディレクトリ（dotfiles の `docs/` など）では、概念を追加・変更したら `index.md` と `log.md` も更新し、`okf` スキルの検査スクリプトでエラー0を確認する。
- README・CLAUDE.md・AGENTS.md・SKILL.md は各ツールの形式を優先し、OKF に変えない。Obsidian Vault は Vault のスキーマを優先する。

## コミットと対外発信

- コミットは1つの関心事にまとめる。ステージは `git add <パス>` のように自分が変えたファイルを明示して行い、コミット前に `git diff --staged` で入る内容を確かめる。
- `git add -A`・`git add -u`・`git add .`・`git commit -a` は使わない。並行する別のセッションやツールの変更を巻き込むため。未コミットを残さないことを優先するリポジトリ（Obsidian Vault など）は対象外。
- `git add` の前に `git diff --cached --name-only` が空か、コミットの前にファイル数が自分の変更と一致するかと `git branch --show-current` を確かめる。想定と違えばコミットせずに知らせる（`git add <パス>` でも、別のセッションが先にステージした変更や切り替えたブランチを巻き込むため）。
- Slack やメールの送信、PR・Issue へのコメントやレビューの投稿など他人に届く操作の前に、送る文面と宛先を見せて承認を得る。
- コードの修正を頼まれたことは対外発信の許可にならない。レビューコメントや Issue の URL だけを渡されたら、対応はコードの修正とコミットまでにとどめ、返信・解決済みへの変更・再レビューの依頼は頼まれたときだけ行う。

## 確認せずに進める範囲

承認だけの往復を減らす。作業の途中で「進めてよいか」を聞かず、終わってから何をしたかと戻し方を報告する。

- 依頼された作業の続きの手順・検証・同じ修正の横展開は聞かずに進める。計画や分け方を示したら返事を待たずに着手する。
- 選択肢が出たらおすすめを選んで進め、選ばなかった案と選んだ理由を報告に1行で書く。先に聞くのは、本人の好みや本人しか知らない事実（見た目の印象、文章の主張、本人の経験、相手との関係）で決まり、後から変えると作り直しが大きいときだけ。
- コミットは検証が通ったら聞かずに行う。push も、公開物が変わらないリポジトリ（非公開リポジトリの既定ブランチと作業ブランチ）では聞かずに行う。
- 公開のソースリポジトリへの push は、公開前の検査（dotfiles の `make privacy-check` など）が通れば聞かずに行う。検査の仕組みが無い公開リポジトリでは確認する。
- 次の操作は必ず先に確認する。
  - 他人に届く操作（「コミットと対外発信」のとおり）
  - 公開物が変わる操作: 本番サイトに反映される push・マージ・デプロイ、ストアへの審査提出と公開
  - 元に戻せない操作: ファイル・ブランチ・データの削除、force push、push 済みの履歴の書き換え、一度作ると消せない ID や課金項目の作成
  - お金がかかる操作、アカウントや認証情報の作成・変更
- push の前に、本番へ反映されるかをそのリポジトリのデプロイ設定（ワークフロー、ホスティングの連携）で確かめる。確かめられなければ確認する。
- 確認は1回にまとめ、何をどこに行うかを1文で書く。確認が要らない作業は先に済ませておく。
- 削除の承認は、ほかの報告や確認に混ぜず、消す対象を名指しして単独で聞く。報告への「OK」や「使っていないものを消す」といった方針への同意を、個々の削除の承認とみなさない。

## Working Style

- Read the local code and project instructions before making changes.
- Prefer existing patterns over new abstractions.
- Use `rg` / `rg --files` for search.
- Use `apply_patch` for hand edits.
- Do not revert user changes unless explicitly asked.
- When a task changes code, run the narrowest useful verification before finishing.
- Before creating UI or changing its look or structure, read `~/.agents/design/design-intent.md` and apply its 「余白とサイズ」, 「生成UIの癖」 and 「完成物の確認」 sections. Skip this for copy-only or logic-only fixes. The project's own design rules take precedence.

## When Failures Repeat

- If the same failure happens twice, do not repeat the same move; change the hypothesis about the cause.
- After three attempts without a fix, stop and report what was tried and which hypotheses remain.
- When a test fails, fix the implementation, not the test. Change the test only when you can explain why the test itself is wrong.

## Model Routing

- Keep routine, clear, single-component work in the main agent; do not delegate it.
- Codex should use the `explorer` agent for read-only scans spanning many files, large logs, or other noisy evidence that can be summarized compactly.
- Codex should use the `worker` agent only for an independent, bounded implementation that can run in parallel with different main-agent work.
- Codex should use the `expert` agent for security, data-loss, concurrency, or migration risk, or when at least two of these apply: ambiguous requirements, three or more affected components, multiple plausible root causes, or one failed implementation attempt.
- Codex should use the `reviewer` agent after a non-trivial change only when correctness risk is elevated, such as security, concurrency, persistence, compatibility, or a public API contract.
- Use at most two subagents per task. Do not delegate recursively, assign duplicate work, or repeat a completed scan without a concrete evidence gap.
- Ask subagents for evidence-based summaries under 800 tokens. Keep raw logs and broad exploration out of the main thread.

## Safety

- Do not read or write `.env`, `*credentials*`, `*.key`, or files under `~/.ssh/`.
- Ask before destructive operations such as `rm -rf`, `git reset --hard`, `git push --force`, `brew uninstall`, or `stow -D`.
- Avoid piping remote scripts into a shell. If installation is needed, inspect instructions first.
- Do not expose tokens, API keys, cookies, or private auth files in responses.

## Coding Conventions

- Follow each repository's own `AGENTS.md`, `CLAUDE.md`, README, formatter, and test setup.
- Shell scripts should use `#!/bin/bash`, `set -euo pipefail`, `local` declarations where appropriate, and pass ShellCheck.
- Use Conventional Commits when asked to commit.
- For Node projects, follow the lockfile to choose the package manager.

## Verification Defaults

- For this dotfiles repository, prefer `make lint`, `make check`, and `make doctor` as appropriate.
- For TypeScript/React projects, prefer typecheck, lint, unit tests, and targeted Playwright checks based on the change.

## Cost Control

- Never propose a paid upgrade as the first response to a quota limit. Look for a
  local or free path first, and only raise paid options if none exists.
- **iOS builds**: always build locally. Use EAS cloud builds only when the user
  asks for one:
  `npx eas build --platform ios --profile production --local --non-interactive --output ./build-vX.Y.Z.ipa`
  Local builds fetch the same remote credentials, so the resulting IPA is signed
  identically and is accepted by App Store Connect. Requires a Mac with Xcode and
  fastlane; no cache, so each run is a full build. When submitting, pass the IPA
  path rather than selecting a cloud build.
  Verified 2026-08-05 on shindanshi-app v4.1.0 (cloud quota exhausted → local build succeeded).
- Apply the same rule to other metered services: exhausted free tier means switch
  to the local equivalent, not to a subscription.
