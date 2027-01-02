# dotfiles

[![CI](https://github.com/otake-shol/dotfiles/actions/workflows/ci.yml/badge.svg)](https://github.com/otake-shol/dotfiles/actions/workflows/ci.yml)
[![Bootstrap](https://github.com/otake-shol/dotfiles/actions/workflows/bootstrap.yml/badge.svg)](https://github.com/otake-shol/dotfiles/actions/workflows/bootstrap.yml)
[![Brewfile](https://github.com/otake-shol/dotfiles/actions/workflows/brewfile.yml/badge.svg)](https://github.com/otake-shol/dotfiles/actions/workflows/brewfile.yml)

Orcaを主要エディタ・IDEとするmacOS向けの個人開発環境設定ファイル。GNU Stowによるモジュール管理とワンコマンドセットアップに対応。

## 開発ツールの役割

| ツール | 用途 |
| --- | --- |
| **Orca** | 日常の開発、worktree管理、AIエージェント実行、内蔵ターミナル・ブラウザ |
| **Vim（macOS標準）** | Gitのメッセージ入力（`EDITOR`・`VISUAL`・`GIT_EDITOR`） |

## 前提条件

- macOS（Apple Silicon / Intel）
- Xcode Command Line Tools（`xcode-select --install`）

## クイックスタート

```bash
git clone https://github.com/otake-shol/dotfiles.git ~/dotfiles
cd ~/dotfiles && bash bootstrap.sh
```

### bootstrapオプション

```bash
bash bootstrap.sh              # 通常実行
bash bootstrap.sh -n           # ドライラン（変更なし）
bash bootstrap.sh -y           # 完全自動（対話なし）
bash bootstrap.sh -n -v        # ドライラン + 詳細出力
bash bootstrap.sh --skip-apps  # Brewfile全体をスキップ（stowのみ確保）
bash bootstrap.sh --skip-gui-apps  # --skip-apps の別名
bash bootstrap.sh --cli-only   # Brewfile から GUI cask を除外（CLIのみ導入）
bash bootstrap.sh --adopt-conflicts  # Stow競合ファイルの取り込みを明示許可
```

`bootstrap.sh` は Homebrew の公式インストーラだけを明示例外として直接実行する。任意の remote script はパイプ実行しない。
Stow競合はデフォルトで失敗終了する。既存ファイルをリポジトリへ取り込む必要がある場合だけ、内容を確認して `--adopt-conflicts` を指定する。

### 新PC移行チェックリスト

`make new-mac` で同等の手順をいつでも表示できる。

#### 自動（dotfiles で完結）

```bash
xcode-select --install
git clone https://github.com/otake-shol/dotfiles.git ~/dotfiles
cd ~/dotfiles
bash bootstrap.sh -y
make doctor
make validate              # リポジトリ整合性（絶対パス・local state・TOML/JSON 等）
make setup-fastlane-env    # App Store Connect / fastlane を使う場合
make runtimes-install      # Java/Node/Python が必要になった時点で実行
```

#### 手動（dotfiles外）

- App Store で **Xcode** をインストール（fastlane / iOS開発で必須）
- **1Password** ログイン → SSH鍵 / GPG鍵 / `.p8` を `~/.ssh`, `~/.gnupg`, `~/.appstoreconnect/` に配置
- `gh auth login`
- `claude login`
- `codex login`
- **Orca** を起動し、利用するリポジトリとAIエージェントを設定（[導入・確認手順](#orcaの導入確認)）
- **Muse**（macOS 14以降）を[公式ダウンロードページ](https://ai.meta.com/muse/download/)からインストール。署名付きURLの制約で[Homebrewのcaskが無効化中](https://formulae.brew.sh/cask/muse)のため、`brew bundle` の対象外。
- `p10k configure`（プロンプト初期化）
- **Chrome 縦タブ**: `chrome://flags` → "vertical" 検索 → Vertical Tabs を **Enabled** → 再起動（flagsはGoogle同期対象外のため手動設定が必要）

#### 移行直後の確認

- 旧PCで事前に `make snapshot` → `.snapshot/<ts>/` を新PCへコピー
- 新PCで `make snapshot` → 旧PCの `.snapshot/` と `diff` して欠落確認
- 操作履歴も旧PCからコピー（利用実績の棚卸しに使う）: `~/.local/share/atuin/`、`~/.claude/history.jsonl`、`~/.claude/projects/`、`~/.codex/history.jsonl`

`~/.gitconfig.local`, `~/.zshrc.local`, `~/.config/fastlane/env`, App Store Connect の `.p8` など、個人情報・秘密情報はdotfilesへ入れず、1PasswordやiCloud Drive等から復元する。

Claudeの個人設定は `~/.config/dotfiles-local/claude/` に保存する（`XDG_CONFIG_HOME`指定時はその配下）。`make setup-claude-local` でプロフィールと個人向けの記録スキルを既存内容のまま移し、`stow/claude/.claude/profile.local.md` と `skills/fact` にGit管理外のsymlinkを作成する。プロフィールを `CLAUDE.md` から参照し、スキルの利用方法も維持する。新PCでは外部の非公開設定を復元して `make setup-claude-local install-claude setup-privacy-hook` を実行する。移行元と移行先の両方にファイルがある場合は上書きせず停止する。

## 業務用テンプレート

[プロダクト着任時のキャッチアップキット](templates/product-onboarding/README.md)に、アカウント入力欄、MCP・コネクター接続台帳、情報の関係表、初回調査プロンプトを用意している。勤務先で許可された非公開の作業領域へコピーして利用する。

## プロジェクト管理ツール

[プロジェクト管理の入口](docs/project-management/README.md)に、既存スキル・ツールの用途、成果物とリポジトリの対応、正本と更新先、計画からスライドまでの流れをまとめている。
[project-planning](stow/agents/.agents/skills/project-planning/SKILL.md)で目的・完了条件・担当・依存関係・リスクを整理し、スライドが必要なら既存の `create-story-slides` へ渡す。共通の手順と空の雛形をdotfilesに置き、入力済み計画は各プロジェクトで管理する。
[計画スライドの雛形](templates/project-plan-slides/README.md)に18枚のMarp原稿、入力項目、書き出し・検証手順を用意している。
WBSのID・親子・先行関係・日付・稼働日数はAIに数えさせず、`project-planning/scripts/check-wbs.mjs` で検査する（SheetsのCSV書き出しかseed JSONを入力。テストは `make test-skills`）。
[meeting-intake](stow/agents/.agents/skills/meeting-intake/SKILL.md)で打ち合わせのメモや文字起こしから決定事項・宿題・論点・リスクの候補を拾い、本人が番号で選んだものだけを案件の記録ファイルに書く。IDの採番と検査は `meeting-intake/scripts/record-ids.mjs` が行う。

## ディレクトリ構造

```
dotfiles/
├── stow/                  # GNU Stowパッケージ（12個）
│   ├── agents/
│   ├── asdf/
│   ├── atuin/
│   ├── bat/
│   ├── claude/
│   ├── codex/
│   ├── design/
│   ├── git/
│   ├── orca/
│   ├── rex/
│   ├── ssh/
│   └── zsh/
├── orca/automations/      # Orca Automationsの定義（local/は個人用・Git管理外）
├── templates/             # ローカル設定テンプレート
├── bootstrap.sh           # ワンコマンドセットアップ
├── Brewfile               # Homebrewパッケージ定義
└── Makefile               # Stow操作・lint・クリーンアップ
```

## アーキテクチャ

```mermaid
graph TB
    subgraph bootstrap["bootstrap.sh（ワンコマンドセットアップ）"]
        B1[Homebrew]
        B1 --> B2[Brewfile 66パッケージ]
        B2 --> B3[GNU Stow シンボリックリンク]
        B3 --> B4[zshプラグイン（タグ固定）]
        B4 --> B5[macOS設定]
    end

    subgraph stow["stow/ — 12パッケージ"]
        S1[zsh]
        S2[git]
        S3[claude]
        S4[codex]
        S5[bat]
        S6[atuin]
        S7[asdf]
        S8[ssh]
        S9[design]
        S10[agents]
        S11[rex]
        S12[orca]
    end

    subgraph shell["zshモジュール読み込み順"]
        Z1[".zshrc"] --> Z2["plugins.zsh（p10k・補完・プラグイン）"]
        Z2 --> Z3["core.zsh（オプション・エイリアス・関数）"]
        Z3 --> Z4["lazy.zsh（JAVA_HOME・atuin）"]
        Z4 --> Z5["tools.zsh（fzf・zoxide）"]
    end

    B3 --> stow
    S1 --> shell
```

## Stowパッケージ一覧

| パッケージ | 説明 | 主要ファイル |
|-----------|------|-------------|
| **zsh** | シェル設定（モジュール分割・遅延読み込み・11エイリアス・p10k＋3プラグイン（oh-my-zsh なし）） | `.zshrc`, `.zsh/{core,plugins,lazy,tools}.zsh` |
| **git** | Git設定（delta・git-secrets 8パターン） | `.gitconfig`, `.gitignore_global`, `.commit-template.txt`, `.editorconfig` |
| **claude** | Claude Code（4 hookスクリプト・6コマンド・権限制御） | `.claude/settings.json`, `hooks/`, `commands/` |
| **codex** | Codex CLI（config・AGENTS・hook・MCP） | `.codex/config.toml`, `.codex/AGENTS.md`, `.codex/hooks/` |
| **design** | OVS図解・チャート・媒体別画像・アプリデザイン・物語型スライド | `.config/otake/visual-system/`, `.local/bin/ovs`, `.agents/design/`, `.agents/skills/{otake-visual,exam-app-design-system,create-story-slides,lt-deck,logo-ideation}/` |
| **bat** | cat代替（シンタックスハイライト・行番号） | `.config/bat/config` |
| **atuin** | SQLite履歴検索（ファジー・シークレットフィルタ） | `.config/atuin/config.toml` |
| **asdf** | バージョン管理（プロジェクトの `.tool-versions`・`.nvmrc` を優先。全体の Node・Python は `system`＝Homebrew・OS の版） | `.tool-versions`, `.asdfrc` |
| **ssh** | SSHのStow除外境界（秘密鍵は管理対象外） | `.stow-local-ignore` |
| **agents** | Claude Code・Codex 共通のスキル（`~/.agents/skills` に配置） | `.agents/skills/` |
| **rex** | Rex ターミナル（リサイズモード・セッション復元ルール。GUI 設定は対象外） | `.config/rex/init.lua` |
| **orca** | Orca の設定のうち端末に依存しないもの（外観・ターミナル・タブ・エージェントの既定） | `.orca/settings.json` |

## シェル起動パフォーマンス

Powerlevel10kの**Instant Prompt**により、体感起動は瞬時。atuin の初期化はキャッシュする。asdf は shims を PATH の先頭に置くだけ（`.zsh/path.zsh`）。

計測: `zprof` で確認可能（`.zshrc` 先頭の `zmodload zsh/zprof` を有効化）。

## コマンド

```bash
make install           # 全Stowパッケージをインストール
make install-zsh       # 個別インストール
make install-design    # ビジュアルシステムをインストール
make uninstall         # 全パッケージをアンインストール
make check             # Stowドライラン（競合検出）
make check-strict      # Stowドライラン（差分・競合で失敗）
make doctor            # Stow同期・壊れたリンク検出・実機とのずれ（フックの失敗/Brewfile/Orca）
make doctor-plan       # 修復候補を表示（変更なし）
make lint              # ShellCheck
make test-bootstrap    # bootstrapのStow競合安全性テスト
make test-cloud        # クラウド環境へのユーザー設定の展開テスト
make cloud-manifest    # クラウドへ展開するファイルの一覧を作り直す
make design-check      # ビジュアルシステム生成物・SVG構文チェック
make design-test       # OVSテストのみ（DESIGN_TESTSで対象を指定可能）
make design-mutation   # 検査器の意図的な改変を回帰テストで検出
make clean             # バックアップファイル・.DS_Store削除
make packages          # パッケージ一覧表示
make stats             # Stow/Brewfile件数を表示
make readme-check      # README内の件数が実体と一致するか確認
make runtimes-install  # asdf plugin/runtime を .tool-versions から導入
make versions-audit    # .tool-versions の固定バージョン確認
make setup-fastlane-env  # fastlane/App Store Connect env を対話設定
make validate          # 移行可能性を機械検証（lint+readme+stow+toml+json+絶対パス）
make snapshot          # 現PCの状態を .snapshot/<ts>/ に記録
make new-mac           # 新PC移行ガイドを表示
make macos-defaults    # macOS defaults を再適用
```

macOS defaults は `bootstrap.sh` の初回実行時に `~/.dotfiles-macos-defaults-applied` を目印として一度だけ自動適用される。後から再適用したい場合は `make macos-defaults`。実装は `bin/apply-macos-defaults`。

編集中は変更箇所に絞った検証を使い、コミット前は `make validate` を実行する。
OVSの例は [検証手順](stow/design/.config/otake/visual-system/README.md#検証)を参照。
成功後に変更や未解決の懸念がなければ同じ検証を繰り返さず、結果とスキップの有無を報告する。

`make runtimes-install` は `stow/asdf/.tool-versions` を読み、未追加の asdf plugin を追加してから固定版を導入する。OVS等の基盤用NodeはBrewfileから自動導入し、プロジェクト用のJava/Node/Python固定版は時間とネットワーク依存が大きいため、必要な時だけ`make runtimes-install`で追加する。各プロジェクトで固定した版は、そのフォルダで `asdf install` を実行して入れる（未導入の版は shims がエラーを出す）。`.nvmrc` の「22」のような大まかな指定は、入れてある版のうち最新で解決する（`.zshenv` の `ASDF_NODEJS_LEGACY_FILE_DYNAMIC_STRATEGY=latest_installed`）。その系列が1つも入っていなければ `asdf install nodejs latest:22` のように入れる。Python は 3.13.1 に固定している（未導入の間は macOS 付属の 3.9 が使われる）。導入時に `stow/asdf/.default-python-packages` のパッケージ（PyYAML・pypdf・python-docx など）も自動で入る。

## Otake Visual System

ブログ記事・スライド・OGP・SNSで使う図表／図解の個人デザインシステムを
`stow/design/.config/otake/visual-system/` で管理する。インストール後の参照先は
`~/.config/otake/visual-system/`、CLIは`ovs`。

```bash
make install-design
exec zsh

ovs new article-name
ovs suggest article-name/article.md
ovs render article-name/article-name.brief.json
ovs document ~/.config/otake/visual-system/examples/document.md --target html,marp
ovs gantt ~/.config/otake/visual-system/examples/data/gantt.csv --title "リリース計画"
ovs preview article-name/dist
ovs deck verify slides/topic/slide.md --minutes 10 --shots /tmp/slide-check
make design-check
```

18図解パーツ、10チャート、26共通アイコン、6記事・PMレシピ、8媒体サイズを提供する。
図解・HTML用の値は`tokens.json`で管理し、色とフォントは`create-story-slides`のStandard CSSとの一致をテストする。
MarpテーマはStandard CSSを直接再利用し、OVSの互換クラスを追加して生成する。
Claude Code と Codex はどちらも `otake-visual` スキルから同じJSON briefとCLIを使う（Claude Code の `/visual` コマンドは 2026-12-10 にスキルへ一本化）。

## Story Slides

日本語のビジネスプレゼンを1枚1メッセージの物語で組み立て、Marpで作ってPDFに書き出すスキル。
Claudeは`/create-story-slides`または`/slides`、Codexは`$create-story-slides`または`$source-command-slides`から同じ手順を使う。
提案・計画・振り返り・事例の型、自己紹介スライドの要否、L01〜L18のレイアウトを決める。
構成・自己紹介・レイアウト・出力・レビューの正本を`create-story-slides`に集約する。
LTを素早く作るときは`lt-deck`（Claude `/lt-deck`、Codex `$lt-deck`）が段取りを持つ。材料集め→`scripts/new-lt.sh`で雛形→`create-story-slides`で作成→検査→共有用PDFの順に進め、自己紹介は非公開の`self-intro.md`から差し込む。
新規資料はStandardテーマとPDFを既定にし、既存OVS資料はテーマ・形式・素材を維持する。
媒体共通の原則は[デザインレビュー](stow/design/.agents/design/design-intent.md)で管理し、各スキルから参照する。

ロゴを考えるときは`logo-ideation`（Claude `/logo-ideation`、Codex `$logo-ideation`）を使う。意味を1文に決める→発想の違う案を広げる→使う場所で選ぶ→SVGに描き起こす、の順に進める。見た目の型は持たず、過去のロゴと似た案を外す。

```bash
~/.agents/skills/create-story-slides/scripts/build.sh slide.md out/   # 描画検査→PDF→発表メモ
```

検証は`ovs deck verify`、書き出しはmarp-cliを使う。配布モードはbuild.shの第3引数に`read`を指定する。
全レイアウトの見本は`assets/sample-*.md`。OVS側の旧スライド指針は移転先への互換入口として残す。

## Qualification Exam App Design System

React Native（Expo）の資格試験アプリでは、Codexの
`$exam-app-design-system`で共通デザイン基盤を監査・導入する。
共通仕様とQGuideは`exam-app-template`、記事・スライド図解はOVS、
科目色・アプリアイコン・教材図解は各アプリを正本とし、素材をdotfilesへ重複させない。

## Brewfileの範囲

`Brewfile` は新しいMacを普段使いできる状態に近づけるため、CLIだけでなくGUIアプリも含める。`Core CLI Tools` と `Core GUI Applications` は常用前提、`Optional CLI Tools` と `Optional GUI Applications` は作業内容に応じた追加ツールとして扱う。

書くかどうかは実機に入っているかではなく、新しいMacにも入れたいかで決める。試しに入れただけのアプリや使わなくなったアプリは、実機に残っていても書かない。逆に `Brewfile` に書いたものが実機に入っていなければ `make doctor` が警告する。

OpenAI CodexはHomebrewの `cask "codex"` がCLIを提供する。Codex Desktop は使っていないため導入しない（2026-12-14 に bootstrap から外した）。Remote Controlを使う場合は、固定パスのapp-serverを含む公式standalone版も `~/.codex/packages/standalone/` に導入する。

軽量セットアップにしたい場合は `bash bootstrap.sh --skip-apps` でBrewfile全体の導入を飛ばす。この場合でもStowリンク作成に必要な `stow` だけはHomebrewで確保する。必要なStowリンクだけを入れたい場合は `make install-PKG` を使う。

### Orcaの導入・確認

OrcaをBrewfileのCore GUI Applicationsとして導入する。既存のMacでOrcaだけを追加する場合は次を実行する。

```bash
brew tap stablyai/orca
brew install --cask orca
orca open --json
orca status --json
```

新PCではOrcaにリポジトリを登録し、利用するAIエージェントを設定する。リポジトリ登録、worktree、セッションなどの端末固有状態はOrca側で管理する。CLIの操作方法は `orca skills get orca-cli` でインストール済みバージョンのガイドを確認する。

#### Orcaの設定ファイル

`stow/orca/.orca/settings.json` を `~/.orca/settings.json` にリンクする。書かれていない項目はOrcaの既定値になる。使える名前と値は[公式の一覧](https://github.com/stablyai/orca/blob/main/docs/site/content/docs/settings.mdx#settingsjson-names)を参照。`make validate` がJSONとして検査するため、コメントは書かない。

- この機能は段階的に公開されている。Orcaの Settings → General の一番下に `settings.json` が表示されるまで、ファイルは読み込まれず、画面での変更もファイルに入らない。有効になった時点でファイルの値が画面の設定より優先されるため、それまでに画面で変えた項目はファイルにも書く。
- 有効になった後は、画面での変更がリンク先のこのファイルに書き込まれ、dotfilesの差分になる。
- アカウント、秘密情報、フォルダー、コマンド、環境変数、権限、実験的機能は対象外で、端末ごとに設定する。
- `~/Library/Application Support/orca/` は端末の状態や認証情報を含むため管理しない。

#### Orca Automationsのコード管理

定期実行するAutomationは `orca/automations/<name>.json`（設定）と `.md`（プロンプト）で管理し、名前で照合してOrcaへ反映する。個人的な定義は `orca/automations/local/` に置く（Git管理外のため別途バックアップする）。

```bash
make orca-plan                 # 定義とOrcaの差分を表示
make orca-apply                # 定義をOrcaへ反映（作成・更新）
bin/orca-automations export    # 未管理のAutomationをlocal/へ書き出し
```

| Automation | 内容 |
|------------|------|
| 朝の開発トリアージ | 平日8:30。Orca登録リポのオープンPRと失敗中ワークフローを読み取り専用で分析し、要対応があれば通知。前回から変化がなければprecheck（`bin/orca-dev-triage-precheck`）でスキップ |

## CI

GitHub Actionsで以下を自動検証:

- `CI`: master/mainへのpushとPR、手動実行。`make validate`に共通検証を集約し、Zsh構文とmacOSのセットアップ検査を併せて実行する。
- `Brewfile`: `Brewfile`または検査ワークフローの変更時、毎週月曜09:00（日本時間）、手動実行。パッケージの廃止などコード変更がなくても発生する問題を確認する。

共通検証の対象:

- ShellCheck（bootstrap.sh + bin + Claude/Codex hooks）
- bootstrapのStow競合安全性テスト
- 個人設定の移行・公開検査テスト、ステージ済み内容の公開検査
- 追跡中の全`.mjs`ファイルの構文チェック（各ファイルを個別に検査）
- OVS全パーツ・チャート・SVG安全性・PNG寸法・Marpテーマ・スライドの静的検査と描画実測、検査器のミューテーションテスト
- Stow競合検出（全パッケージのドライラン）
- Zsh構文チェック

Brewfile検査では構文とformula・caskの取得可否を確認する（定義済みtapを準備して検証）。
asdfのバージョン監査は自動実行せず、必要な時に`make versions-audit`で確認する。

Linuxの描画検査には日本語フォント（Noto CJK）を導入し、Chrome・Marp・フォントの存在を事前確認する。
CIでもスライドの描画テストを実行し、必要なツールの不足をスキップで隠さない。

## キーバインド

| キー | 機能 |
|------|------|
| Ctrl+T | fzfファイル検索 |
| Alt+C | fzfディレクトリ移動 |
| Ctrl+R | atuin履歴検索 |
| Ctrl+Z | fg/bg トグル |

エイリアスは Claude Code・Codex の起動（`c`・`cc`・`cx`）、eza の一覧（`ls`・`ll`・`la`・`l`・`lsd`・`lt`・`lta`）、`..` にしている。`cat`・`cp`・`mv`・`grep` などの上書きは外した。Claude Code や Codex が実行するコマンドにもエイリアスが効き、`cp -i` の確認で止まるなどの問題が起きたため（2026-12-10）。

## Claude Code

```bash
c                      # 起動
cc                     # 最新セッション続行
```

カスタムコマンド: `/verify`, `/commit-push`, `/worktree`, `/slides`, `/release-ios`, `/factory`

`/worktree` の[共通スキル](stow/agents/.agents/skills/source-command-worktree/SKILL.md)には不要候補の読み取り専用診断を含む。`python3 ~/.agents/skills/source-command-worktree/scripts/diagnose.py --parent ~/projects` で親ディレクトリ直下のリポジトリを棚卸しできる。未追跡・ignoredファイルや使用中の兆候は保留し、fetch・削除は行わない。診断テストは `make test-worktree`。

スリープ復帰後の固まりや Mac の重さには [mac-memory-relief](stow/agents/.agents/skills/mac-memory-relief/SKILL.md) を使う。`node ~/.agents/skills/mac-memory-relief/scripts/memory-report.mjs` がスワップ・分類別のメモリ・起動中のシミュレーター・開発サーバー・古い claude セッションを読み取り専用で集計し、止めるのは本人が番号で選んだものだけにする。

自作スキル（Claude Code・Codex 共通）の作り方は[スキル設計規約](docs/skill-design.md)にまとめている。配置、ディレクトリの役割、AIとスクリプトの分担、外部に出る操作の承認、回帰テストと試運転の規約を定める。

日本語の推敲には外部スキル [yomiyasu](https://github.com/nanaism/yomiyasu)（MIT）を v2.5.0 に固定して入れている（`stow/agents/.agents/skills/yomiyasu/`、版は `.skill-lock.json`）。「yomiyasu で読みやすくして」「/yomiyasu」と名前を出したときだけ使い、CLAUDE.md で毎回使う設定と任意のフック（`yomiyasu_hook.py`）は入れていない。SKILL.md が約128KBあり、呼び出すたびに数万トークンを読み込むため。検査の記録は git の最上位の `.yomiyasu/` に作られ、Git管理外にしている。このリポジトリで意味を決めて使う語（正本、台帳）は `.yomiyasu-words/allow.txt` で指摘から外している。

クラウド環境（claude.ai/code）のセッションには手元の `~/.claude` が引き継がれない。環境の Setup script に `templates/claude-cloud-launcher.sh` を登録すると、公開している指示・エージェント・コマンド・スキルが起動前に `~/.claude` へ展開される（`bin/setup-cloud-claude`）。登録手順と未検証の範囲は [docs/claude-code-cloud-setup.md](docs/claude-code-cloud-setup.md)。スキルやコマンドのファイルを増減したら `make cloud-manifest` を実行する。

`docs/` は [OKF（Open Knowledge Format）](https://github.com/GoogleCloudPlatform/open-knowledge-format)のバンドルとして管理する。1概念1ファイルで先頭の frontmatter に `type` を書き、一覧を `docs/index.md`、更新履歴を `docs/log.md` に置く。書き方は [`okf` スキル](stow/agents/.agents/skills/okf/SKILL.md)、検査は `make docs-check`（`make validate` に含まれる）。

## Codex

```bash
codex                  # Terra / medium
codex review           # 非対話コードレビュー
cx                     # codex の短縮
~/.codex/bin/commit-push.sh "feat: ..."  # deterministicなcommit+push（指定ファイルだけなら後ろに並べる）
~/.codex/hooks/verify.sh .  # 手動検証
```

通常セッションは Terra を使い、必要な場合だけ custom agent へ委譲する。
2026-12-12 に zsh の起動ラッパー（Remote Control の自動接続・同期フォルダ回避・セッション整理）とプロファイル6種を外した。12月の起動が0回で、`codex-debate` は CLI 本体だけを使うため。iCloud などの同期フォルダでは起動時にサンドボックス初期化が失敗することがあり、その場合は `$HOME` から起動する。

投稿、引用、統計、画像・動画、AI回答の真偽や出所の確認には[`$fact-check`](stow/agents/.agents/skills/fact-check/SKILL.md)を指定する。主張ごとに原典、測定条件、反証、未確認点を整理し、文脈不足と誤りを区別する。`make install-agents`で配置する。
AI と一緒に進める大きめの変更で、要件・設計を先に詰め、変更の理解を残すには`$understanding-first-development`を指定する（Claude Code からも `/understanding-first-development` で使える）。`make install-agents`で配置する。
新しいアプリや機能の技術選定には[`$tech-selection`](stow/agents/.agents/skills/tech-selection/SKILL.md)を指定する（Claude Code からも `/tech-selection` で使える）。要らない要件を先に外し、最も部品の少ない構成を選ぶ。製品名は持たせず、候補は毎回調べる。`make install-agents`で配置する。
YouTubeの企画、調査、構造化台本、ビジュアル、Shorts、公開後改善の一貫運用には`$youtube-ops`を指定する。ジャンルを問わず人間の承認点を残しながら、反復作業と品質検査を仕組み化する。コアQ連携のMVPはGit管理外の`~/.agents/youtube/coreq/`で管理し、教材ID、図解ID、Deep Linkを`shindanshi-app`の正本と照合する。
| agent | model | 用途 |
|---|---|---|
| `explorer` | GPT-5.6 Luna / low | 大量ファイル・ログのread-only探索 |
| `worker` | GPT-5.6 Terra / medium | 独立した限定実装 |
| `expert` | GPT-5.6 Sol / high | 難しい設計・デバッグ・高リスク判断 |
| `reviewer` | GPT-5.6 Sol / high | セキュリティ・並行性・永続化・互換性レビュー |

subagentは最大2体、再帰なしに制限する。

`codex exec --json` のトークン使用量は次のように集計できる。複数の試行ログを渡すと、テスト成功までの累計トークン（Tokens-to-Green）を比較しやすい。

```bash
codex exec --ephemeral --json "リポジトリ構造を要約" > /tmp/codex-fast.jsonl
~/.codex/bin/model-usage.sh /tmp/codex-fast.jsonl
```

設定テンプレート: `templates/codex-config.toml.template`、ローカル設定: `~/.config/dotfiles-local/codex/`、グローバル指示: `stow/codex/.codex/AGENTS.md`

### Codex MCP: App Store Connect Review

`app-store-connect-review` MCPは、App Store Connect APIでApp Review用の連絡先・デモアカウント・審査メモ・添付ファイルを扱う。

秘密情報はdotfilesへ保存しない。`make setup-fastlane-env` で `~/.config/fastlane/env` を作成し、Git管理外のローカル設定として次を渡す。`ASC_*` はMCP互換名としてテンプレートが自動で同じ値を参照する。

```bash
export APP_STORE_CONNECT_API_KEY_KEY_ID="<KEY_ID>"
export APP_STORE_CONNECT_API_KEY_ISSUER_ID="<ISSUER_ID_UUID>"
export APP_STORE_CONNECT_API_KEY_KEY_FILEPATH="$HOME/.appstoreconnect/AuthKey_<KEY_ID>.p8"
export ASC_KID="${APP_STORE_CONNECT_API_KEY_KEY_ID}"
export ASC_ISSUER_ID="${APP_STORE_CONNECT_API_KEY_ISSUER_ID}"
export ASC_P8_PATH="${APP_STORE_CONNECT_API_KEY_KEY_FILEPATH}"
```

利用できる主なツール:

- `asc_list_apps`
- `asc_list_app_store_versions`
- `asc_get_app_store_review_detail`
- `asc_create_app_store_review_detail`
- `asc_update_app_store_review_detail`
- `asc_create_app_store_review_attachment`

## セキュリティ

- **公開検査**: `make setup-privacy-hook` でこのリポジトリのpre-push検査を有効化する。送信する各コミットを検査し、途中で追加して後から削除した内容も対象にする。既存pre-pushがあれば保全して継続実行する。`core.hooksPath`指定時は上書きせず停止する。同じpre-pushで `make readme-check` も実行し、READMEの件数ずれをpush前に止める。
- **個人向けの禁止語句**: `~/.config/dotfiles-local/privacy/blocked-phrases.txt` に公開したくない語句を1行ずつ記載する。禁止語句自体をGitへ登録しない。`make privacy-check` とpre-pushで検出し、本文や一致した値をログへ出さない。新PCではこのファイルも非公開バックアップから復元する。
- **検査範囲**: 公開対象外のファイル名、代表的な認証情報形式、ローカルの禁止語句を検査する。任意の私生活の文章を意味から判定するものではなく、画像内の文字も対象外。CIではローカル禁止語句を配布せず、共通ルールを検査する。GitHubのPush protectionも併用する。
- **読み取り禁止ファイル**: 既存の環境変数テンプレートとSSH設定は固定のGit blob IDとの一致だけを許容し、内容を読まない。変更や別パスへの追加は拒否する。この例外は既存内容の安全性を保証するものではない。
- **git-secrets**: AWS/Slack/GitHub/OpenAI/Anthropic等 8パターン検出（`.gitconfig`で定義、Stow管理）
- **Claude Code権限**: 自動実行寄りの許可 + deny（.env/SSH鍵/rm -rf/sudo/再帰的chmod・chown）、ask（force push/curl/brew uninstall/stow -D 等）でゲート
- **Codex権限**: workspace-write + on-request。`.env`/credentials/SSH鍵/破壊的操作は `AGENTS.md` で明示的に禁止・確認。
- **Remote script**: Homebrew の公式インストーラだけを bootstrap の明示例外にする（oh-my-zsh は 2026-12-10 にやめた）。それ以外の導入は手順確認後に実行する。

## テーマ

全ツールで **TokyoNight Night** に統一:

| ツール | 設定ファイル |
|--------|-------------|
| bat | `stow/bat/.config/bat/config` |
| fzf | `stow/zsh/.zsh/tools.zsh` |
| git-delta | `stow/git/.gitconfig` |

## カスタマイズ

bootstrap.shが初回実行時に以下のローカル設定ファイルを`templates/`から生成する。Git管理外でマシン固有の設定を保持する。

| ファイル | 用途 |
|---------|------|
| `~/.gitconfig.local` | Gitユーザー名・メール・GPG署名 |
| `~/.zshrc.local` | APIキー・MCPトークン・組織固有設定 |
| `~/.config/dotfiles-local/codex/config.toml` | Codexのプロジェクト信頼設定・プラグイン生成パス・端末固有状態 |
| `~/.config/dotfiles-local/codex/hooks.json` | Codexアプリが端末固有パスへ更新するhook設定 |
| `~/.config/fastlane/env` | fastlane / App Store Connect API Key・審査連絡先 |

Codexの`config.toml`と`hooks.json`は `~/.codex/` からローカル設定へのsymlinkで参照する。初回セットアップ時に既存設定を保全して移動し、設定がない場合はテンプレートから作成する。

Powerlevel10k の `~/.p10k.zsh` は `p10k configure` で新PCごとに生成する。完全に同じプロンプトを移植したい場合は、現在の `~/.p10k.zsh` を `stow/zsh/.p10k.zsh` として管理対象に切り替える。

## トラブルシューティング

### コマンドが見つからない

```bash
which -a claude            # どの claude が呼ばれるか確認
source ~/.zsh/lazy.zsh     # 手動読み込み
```

`ZSH_CONFIG_DIR`がunsetされていないか確認。

### シンボリックリンクの修復

```bash
cd ~/dotfiles && stow --restow --target=$HOME --dir=stow zsh
```

### Apple Watch sudo認証が効かない（macOSアップデート後）

```bash
cat /etc/pam.d/sudo_local   # 設定確認
bash bootstrap.sh            # 再セットアップ
```

## 関連リポジトリ

- [otake-shol/obsidian](https://github.com/otake-shol/obsidian) — Obsidian Vault本体。dotfilesはアプリのインストール（Brewfile）のみ担当し、Vault内容と`.obsidian/`設定はそちらで管理。
