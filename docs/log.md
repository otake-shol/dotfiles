# docs の更新履歴

## 2027-01-02

* **Creation** claude-code-cloud-setup.md を追加した。クラウドのセッションに手元の `~/.claude` が引き継がれず、`/factory` や `verifier` を使えなかったため。Setup script から公開 dotfiles を取得して展開する仕組みと、実セッションで未検証の範囲を書いた。
* **Update** claude-code-cloud-setup.md に実セッションでの確認結果を足し、未検証の範囲を残りの3点に絞った。ランチャーを既定の環境に登録し、`~/.claude` に置いたエージェント・コマンド・スキルがクラウドでも読み込まれることを確かめたため。
* **Update** claude-code-cloud-setup.md に、リポジトリを付けたセッションでの確認結果と `gh` の制限を足した。クラウドでは GraphQL が拒否されて `gh issue` と `gh pr` が使えず、`/factory` に `gh api` への読み替えを足したため。

## 2026-12-26

* **Creation** illustration-sources.md を追加した。無料イラスト素材は取り込まず、必要になったときの探し先と確認事項だけを残すため。
* **Update** software-factory-line.md の設計の理由に、合格を検証したコミットに紐づける規則を足した。合格後や PR 作成後の修正が、検証されないまま合格扱いになるのを防ぐため。

## 2026-12-14

* **Update** claude-code-settings.md の ask に `git push --no-verify` を足した理由を書いた。push 前の検査を黙って飛ばせないようにするため。
* **Update** claude-code-cost.md の effort の節に、`/model` と `/effort` が選んだ値を settings.json に保存すること、そのセッションだけ変える方法、モデルごとの既定の effort を足した。settings.json から `"effortLevel": "xhigh"` を外したため（ユーザー設定の最上位の `effortLevel` は Fable 5.2・Opus 5.5 などの現行モデルでは無視される）。
* **Update** claude-code-cost.md の料金表を Fable 5.2・Opus 5.5・Sonnet 5.5・Haiku 5.5 の値にし、cache write と cache read の列を足した。cache read の倍率がモデルで違うこと、fast mode が Fable 5.2 でも使えることとサブスクリプションでの課金を反映し、出典の節に公式の文書を足した。
* **Update** claude-code-cost.md のコスト優先のセッションの手順を「一覧で選んで `s` を押す」に替えた。`/effort <level>` と打つと既定として保存されるため。CLAUDE.md の「モデル・effort の使い分け」も同じように直した。

## 2026-12-13

* **Update** claude-code-settings.md に、他人に届く操作（Slack・Gmail の送信、`gh` のコメントとレビュー）を ask に入れた理由と、dotfiles だけまとめてステージを deny にするプロジェクト設定の節を足した。確かめた挙動の表に 2026-12-13 の結果を追記した。
* **Update** claude-code-settings.md の Hooks の表で PreCompact を pre-compact.sh（command 型）に替えた。prompt 型が一度も実行されていなかった経緯と、フックの検査（`make test-hooks`・`make doctor`）を追記した。
* **Update** claude-code-settings.md に talks の扱いを追記した。talks を非公開にして配信を talks.otake-shol.com へ移したが、main への push は配信になるため auto モードでは公開扱いを続ける。

## 2026-12-12

* **Update** claude-code-settings.md に auto モードの環境記述・キーバインド・自動フォーマットの変更と理由を足した。
* **Update** project-management/README.md の表から archify の行を外した。スキル本体を削除し、スライドが使うロゴ一覧だけを create-story-slides へ移したため。

## 2026-12-11

* **Update** claude-code-settings.md を更新した。bootstrap の MCP 登録を context7・playwright だけにし、使っていない MCP の allow を外した。Vercel プラグインをアンインストールし、remote-session-check.sh を削除した（いずれも90日の利用が0回）。
* **Update** project-management/README.md の表から機能仕様（source-command-spec）の行を外した。/spec と /test のコマンドと Codex 版のスキルを削除したため（90日の利用が0回）。

## 2026-12-10

* **Update** claude-code-settings.md のプラグイン・エージェントの節を更新した。Vercel プラグインを無効にし、explore-lite・verify-lite を削除したため（90日の利用が0回）。
* **Update** software-factory-line.md のゲート実行の担当から verify-lite を外した。
* **Update** claude-code-settings.md にファイル操作の allow を書き換えた理由を追記した。Read(*) などの起動時の警告を消すため。

## 2026-12-09

* **Update** claude-code-settings.md の Hooks の表から cmux を外した。cmux と Ghostty を使わなくなり、設定とフックを dotfiles から削除したため。

## 2026-12-07

* **Add** software-factory-line.md を追加した。Issue を起点に worktree・実装・ゲート・独立検証・PR 作成をつなぐ /factory コマンドの工程と担当、設計の理由、未整備の範囲を記録した。

## 2026-11-29

* **Add** claude-code-cost.md を追加した。全セッションで読まれる CLAUDE.md から fast mode・prompt cache・料金の目安を移し、CLAUDE.md には参照だけを残した。
* **Add** claude-code-settings.md を追加した。environment.md から hooks・パーミッション・MCP・プラグインの説明を移し、deny ルールについて確かめた挙動の表を付けた。
* **Add** claude-code-operating-principles.md を追加した。CLAUDE.md から人間側の運用（6つのやめるべきこと）と出典を移した。
* **Add** project-management/ai-pmo-claude-projects.md を追加した。Claude Projects で AI-PMO を運用する LT 事例を要約し、個人事業の案件への対応表を付けた。
* **Add** project-management/ai-pm-thinking-work.md を追加した。仮説・論点・やることを番号でつなぐ AIPM の LT 事例を要約した。
* **Update** skill-design.md に「守ること」の節と確認の出し方（番号・記号で返す形）を追加した。出どころは AIPM の LT 事例。
* **Update** project-management/README.md に meeting-intake スキルを追加した。

## 2026-11-08

* **Update** skill-design.md を yomiyasu で推敲した。目的語と合わない動詞と助詞の誤りを直し、太字のラベルを外し、2通りに読めた1文を書き直した。

## 2026-11-06

* **Initialization** docs/ を OKF v0.2 のバンドルにした。既存の2文書に frontmatter を付け、index.md と log.md を追加した。
