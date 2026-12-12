# Brewfile - Homebrewパッケージ管理
# 使用方法: brew bundle --file=Brewfile

# ========================================
# Third-party Taps
# ========================================

tap "stablyai/orca"               # Orca公式Homebrew tap
tap "xcodesorg/made"              # xcodes(Xcodeのバージョン管理CLI)

# ========================================
# Core CLI Tools
# ========================================

# --- Git ---
brew "git"                         # Homebrew版で最新機能
brew "gh"                          # GitHub公式CLI
brew "git-secrets"                 # APIキー誤コミット防止(グローバルhook)
brew "git-delta"                   # diff表示: side-by-side+シンタックスハイライト
brew "git-lfs"                     # 大きなファイルの管理(.gitconfig の filter.lfs が参照)

# --- ランタイム ---
brew "asdf"                        # Node/Python/Terraform統一管理(.tool-versions)
brew "node"                        # OVS・Codex MCP等のJavaScript CLI実行基盤

# --- シェル・ターミナル ---
brew "atuin"                       # SQLite履歴+fuzzy検索(Ctrl+R代替)
brew "fzf"                         # 汎用fuzzy finder
brew "zoxide"                      # cd の履歴ジャンプ(tools.zsh が人の端末だけで有効化)

# --- モダンCLI ---
brew "bat"                         # cat代替: ハイライト+行番号+Git統合
brew "eza"                         # ls代替: アイコン+Git状態+ツリー
brew "fd"                          # find代替: 高速+.gitignore尊重
brew "ripgrep"                     # grep代替: 高速+Unicode対応
brew "curl"                        # macOS標準より新しいバージョン
brew "jq"                          # JSON処理
brew "tree"                        # ディレクトリツリー表示

# --- 開発ツール ---
brew "stow"                        # dotfilesシンボリックリンク管理
brew "shellcheck"                  # シェルスクリプトlinter(make lint)
brew "fastlane"                    # iOS/Android リリース自動化(App Store Connect連携)
brew "mas"                         # Mac App Store CLI(LINE等のApp Store製アプリ導入)
brew "uv"                          # Python のパッケージ・環境管理(エージェントのスキルが uv pip を使う)
brew "cliclick"                    # マウス・キーボード操作のCLI(エージェントのGUI操作)

# --- iOS・モバイル開発 ---
brew "xcodegen"                    # project.yml から Xcode プロジェクトを生成
brew "cocoapods"                   # iOS の依存管理(Expo・React Native の pod install)
brew "watchman"                    # ファイル監視(Expo・React Native の Metro)
brew "xcodesorg/made/xcodes"       # Xcode のバージョン管理
brew "yarn"                        # yarn を使うモバイルプロジェクト用
brew "pnpm"                        # pnpm を使うプロジェクト用(npm グローバルから移行)
brew "eas-cli"                     # Expo のビルド・提出(eas build / eas submit)

# Optional CLI Tools
# ========================================

# --- ドキュメント生成 ---
brew "marp-cli"                    # Markdownスライド生成
brew "mermaid-cli"                 # Markdown内のMermaidをOVSテーマ付きSVGへ変換
brew "pandoc"                      # Markdown→PDF/HTML/Word 等の汎用変換
brew "poppler"                     # PDFユーティリティ(pdfinfo/pdftotext 等)
brew "librsvg"                     # OVSのSVG→PNG変換(rsvg-convert)
brew "imagemagick"                 # 画像の変換・合成(magick。アイコン改修やスライド素材)

# --- メディア・文字起こし ---
brew "ffmpeg"                      # 音声/動画変換(yt-dlpの依存)
brew "yt-dlp"                      # YouTube等の動画/字幕/音声ダウンロード
brew "whisper.cpp"                 # ローカル音声文字起こし(C++高速実装・旧whisper-cpp)

# ========================================
# Core GUI Applications
# ========================================

# --- メインエディタ・IDE ---
cask "orca"                        # メインIDE(worktree・AIエージェント・ターミナル管理)

# --- 必須ユーティリティ ---
cask "1password"                   # パスワードマネージャー(SSH鍵管理統合)
cask "1password-cli"               # 1Passwordシークレット取得
cask "cleanshot"                   # スクリーンショット+録画+注釈
cask "thaw@beta"                   # メニューバーアイコン整理(Iceのフォーク・macOS 27はv3が必要)
cask "raycast"                     # Spotlight代替(拡張+スニペット)
cask "elgato-stream-deck"          # Stream Deck ハードウェア制御アプリ(プロファイルは別管理)

# Optional GUI Applications
# ========================================

# --- ブラウザ・生産性 ---
cask "google-chrome"               # メインブラウザ(縦タブ+Gemini+Google同期)
cask "thebrowsercompany-dia"       # 試用中のAIブラウザ(The Browser Company製)
cask "readdle-spark"               # メールクライアント
cask "ticktick"                    # ToDoリスト+ポモドーロ
cask "todoist-app"                 # ToDoリスト(claude.ai の Todoist コネクタと連携)
cask "obsidian"                    # Markdownナレッジベース(Vault設定は別管理)
cask "slack"                       # チームコミュニケーション
cask "discord"                     # コミュニティ・ボイスチャット
cask "zoom"                        # Web会議(顧客ヒアリング・初回導入はsudo要=通常ターミナルで実行)
cask "figma"                       # デザインツール
cask "libreoffice"                 # Office互換(docx・pptx・xlsx の変換と確認)
cask "blender"                     # 3D制作
mas "LINE", id: 539883307          # メッセージング(個人/家族・Mac App Store版・要mas)

# --- 開発・AI ---
cask "claude"                      # Claudeデスクトップアプリ(公式チャットGUI)
cask "claude-code@latest"          # Claude Code CLI(公式cask・claudeバイナリ・即時最新)
cask "codex"                       # OpenAI Codex CLI(デスクトップ版はbootstrapで導入)
cask "grok-bot"                    # Grok Botデスクトップアプリ(AIエージェント)
cask "grok-build-app"              # Grok Build(AIコードエディタ)
cask "google-gemini"               # Geminiデスクトップアプリ
cask "zed"                         # 軽量コードエディタ(サブ)
cask "ghostty"                     # ターミナル(GPU描画)
cask "cmux"                        # AIエージェント向けターミナル(縦タブ・通知)
cask "tailscale-app"               # メッシュVPN(WireGuard)
# cask "muse"                      # Meta Muse: 署名付きURLのためHomebrewで無効化中(2026-10-01)
# 手動導入: https://ai.meta.com/muse/download/ (macOS 14以降)
cask "orbstack"                    # Docker Desktop代替(軽量+高速)

# --- フォント ---
cask "font-jetbrains-mono-nerd-font"  # メインフォント(リガチャ+Nerd Font)
cask "font-zen-maru-gothic"            # OVS見出し(スライド・図解)
cask "font-noto-sans-jp"               # OVS本文(スライド・図解)
cask "font-plus-jakarta-sans"          # OVS数字(スライド・図解)
cask "font-space-mono"                 # OVSコード(スライド・図解)
