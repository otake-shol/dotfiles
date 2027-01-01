# dotfiles Makefile - GNU Stowベースのシンボリックリンク管理

SHELL := /bin/bash

STOW := stow
STOW_DIR := stow
# パッケージごとの除外は stow/<pkg>/.stow-local-ignore に分離。
# CLI --ignore は basename 末尾マッチのため、ここではsafety netとして basename のみ指定。
STOW_IGNORE_FLAGS := --ignore='\.p10k\.zsh$$' --ignore='installation_id$$'
STOW_COMMON_FLAGS := -v --target=$(HOME) --dir=$(STOW_DIR) $(STOW_IGNORE_FLAGS)
STOW_INSTALL_FLAGS := $(STOW_COMMON_FLAGS) --restow
STOW_DELETE_FLAGS := $(STOW_COMMON_FLAGS)
STOW_SIMULATE_FLAGS := --target=$(HOME) --dir=$(STOW_DIR) $(STOW_IGNORE_FLAGS)
PACKAGES := zsh git bat atuin claude codex asdf ssh design agents rex orca
TOOL_VERSIONS := stow/asdf/.tool-versions
VISUAL_SYSTEM_DIR := stow/design/.config/otake/visual-system
DESIGN_TESTS ?= $(VISUAL_SYSTEM_DIR)/test/*.test.mjs
CODEX_MJS_FILES ?= $(wildcard stow/codex/.codex/bin/*.mjs)
NODE_SYNTAX_FILES ?= $(shell git ls-files stow | grep -E '\.mjs$$')
DOCTOR_LINK_DIRS := "$$HOME" "$$HOME/.config" "$$HOME/.claude" "$$HOME/.codex" "$$HOME/.agents" "$$HOME/.docker" "$$HOME/.gnupg" "$$HOME/Library/LaunchAgents"
SNAPSHOT_DIR := .snapshot/$(shell date +%Y%m%d-%H%M%S)
# tomllib (Python 3.11+) が使える python を検出。macOSのシステムpython3は3.9なのでbrewのpython@3.xを優先。
TOML_PYTHON := $(shell for p in python3.14 python3.13 python3.12 python3.11 python3; do if command -v $$p >/dev/null 2>&1 && $$p -c 'import tomllib' >/dev/null 2>&1; then echo $$p; break; fi; done)

.PHONY: help install uninstall check check-strict check-conflicts bootstrap lint lint-node-syntax test-bootstrap test-validation-gates design-check design-json-check design-svg-check design-render-check design-marp-check clean install-% uninstall-% packages stats readme-check readme-sync runtimes-install versions-audit doctor doctor-plan doctor-clean-broken setup-fastlane-env validate validate-node-syntax snapshot new-mac macos-defaults
.PHONY: setup-claude-local setup-privacy-hook privacy-check test-privacy test-orca orca-plan orca-apply design-contrast design-test design-mutation

help:
	@echo "Usage:"
	@echo "  make install          全パッケージをインストール"
	@echo "  make uninstall        全パッケージをアンインストール"
	@echo "  make install-PKG      個別インストール (例: make install-zsh)"
	@echo "  make check            Stowドライラン"
	@echo "  make check-strict     Stowドライラン（差分・競合で失敗）"
	@echo "  make check-conflicts  Stowドライラン（競合のみ失敗、CI向け）"
	@echo "  make doctor           Stow同期・壊れたリンク・実機とのずれ（フック/Brewfile/Orca）を検査"
	@echo "  make doctor-plan      修復候補を表示（変更なし）"
	@echo "  make bootstrap        完全セットアップ"
	@echo "  make lint             ShellCheck"
	@echo "  make test-bootstrap   bootstrapのStow競合安全性テスト"
	@echo "  make test-cloud       クラウド環境へのユーザー設定の展開テスト"
	@echo "  make cloud-manifest   クラウドへ展開するファイルの一覧を作り直す"
	@echo "  make test-skills      共有スキルのスクリプトのテスト（node:test）"
	@echo "  make design-check     ビジュアルシステム生成物・SVG構文チェック"
	@echo "  make design-test      OVSテストのみ（DESIGN_TESTSで対象を指定可能）"
	@echo "  make design-mutation  コントラスト検査器の改変をテストで検出（Chrome必須）"
	@echo "  make design-contrast  SVGの文字と背景のコントラスト検査（Chrome必須）"
	@echo "  make clean            バックアップファイル削除"
	@echo "  make stats            パッケージ数を表示"
	@echo "  make readme-check     README内の件数が実体と一致するか確認"
	@echo "  make readme-sync      README内の件数を実体に合わせて自動更新"
	@echo "  make instructions-check CLAUDE.md と Codex の AGENTS.md の共通節が同じ文面か確認"
	@echo "  make runtimes-install asdf plugin/runtime を .tool-versions から導入"
	@echo "  make versions-audit   .tool-versions の固定バージョン確認"
	@echo "  make setup-fastlane-env  fastlane用環境変数を対話的にセットアップ"
	@echo "  make setup-claude-local  Claude個人設定をリポジトリ外へ移行"
	@echo "  make setup-privacy-hook プッシュ前の公開検査を有効化"
	@echo "  make privacy-check    ステージ済み内容の公開検査"
	@echo "  make validate         移行可能性を機械検証（lint+readme+stow+toml+json+絶対パス）"
	@echo "  make docs-check       docs/ の OKF 適合性を検査"
	@echo "  make snapshot         現PCの状態を .snapshot/<ts>/ に記録（移行前の証拠）"
	@echo "  make new-mac          新PC移行ガイドを表示"
	@echo "  make macos-defaults   macOS defaults を再適用"
	@echo "  make orca-plan        Orca Automations定義と実体の差分表示"
	@echo "  make orca-apply       Orca Automations定義を反映"
	@echo ""
	@echo "Packages: $(PACKAGES)"

install: $(addprefix install-,$(PACKAGES))
	@echo "✓ 全パッケージをインストールしました"

uninstall: $(addprefix uninstall-,$(PACKAGES))
	@echo "✓ 全パッケージをアンインストールしました"

# ~/.orca が無いとStowがディレクトリごとリンクし、Orcaの実行時データがリポジトリに入るため先に作る
install-%:
	@if [ "$*" = orca ]; then mkdir -p "$(HOME)/.orca"; fi
	@if [ -d "$(STOW_DIR)/$*" ]; then \
		$(STOW) $(STOW_INSTALL_FLAGS) $*; \
	else \
		echo "⚠ $(STOW_DIR)/$* が見つかりません"; \
	fi

uninstall-%:
	@[ -d "$(STOW_DIR)/$*" ] && $(STOW) -D $(STOW_DELETE_FLAGS) $* || true

check:
	@for pkg in $(PACKAGES); do \
		echo "=== $$pkg ==="; \
		$(STOW) --simulate $(STOW_INSTALL_FLAGS) $$pkg 2>&1 || true; \
	done

check-strict:
	@error=0; \
	for pkg in $(PACKAGES); do \
		echo "=== $$pkg ==="; \
		output=$$($(STOW) --simulate -v $(STOW_SIMULATE_FLAGS) $$pkg 2>&1 || true); \
		diff=$$(printf "%s\n" "$$output" | grep -vE "^WARNING: in simulation|^$$" || true); \
		if [ -n "$$diff" ]; then \
			printf "%s\n" "$$diff"; \
			error=1; \
		fi; \
	done; \
	exit $$error

check-conflicts:
	@for pkg in $(PACKAGES); do \
		echo "=== $$pkg ==="; \
		output=$$($(STOW) --simulate $(STOW_INSTALL_FLAGS) $$pkg 2>&1) || { \
			printf "%s\n" "$$output"; \
			exit 1; \
		}; \
	done

doctor:
	@error=0; warn=0; \
	echo "▶ Stow 同期状態"; \
	for pkg in $(PACKAGES); do \
		if [ ! -d "$(STOW_DIR)/$$pkg" ]; then \
			printf "  \033[31m✗\033[0m %s (パッケージディレクトリ無し)\n" "$$pkg"; error=1; continue; \
		fi; \
		diff=$$($(STOW) --simulate -v $(STOW_SIMULATE_FLAGS) $$pkg 2>&1 \
			| grep -vE "^WARNING: in simulation|^$$" || true); \
		if [ -z "$$diff" ]; then \
			printf "  \033[32m✓\033[0m %s\n" "$$pkg"; \
		else \
			printf "  \033[33m⚠\033[0m %s 未同期 (修復: make install-%s)\n" "$$pkg" "$$pkg"; \
			error=1; \
		fi; \
	done; \
	echo ""; \
	echo "▶ \$$HOME 配下の壊れたシンボリックリンク (dotfiles 由来のみ)"; \
	broken=$$(for d in $(DOCTOR_LINK_DIRS); do \
		find "$$d" -maxdepth 4 -type l 2>/dev/null; \
	done | sort -u | while read -r l; do \
		[ -e "$$l" ] && continue; \
		readlink "$$l" 2>/dev/null | grep -q dotfiles && echo "$$l"; \
	done); \
	if [ -z "$$broken" ]; then \
		printf "  \033[32m✓\033[0m 壊れたリンクなし\n"; \
	else \
		echo "$$broken" | sed 's|^|  ✗ |'; error=1; \
	fi; \
	echo ""; \
	echo "▶ fastlane env 設定（任意。警告のみ、doctor判定には影響しない）"; \
	env_file="$$HOME/.config/fastlane/env"; \
	if [ ! -f "$$env_file" ]; then \
		printf "  \033[33m⚠\033[0m %s 未作成 (修復: make setup-fastlane-env)\n" "$$env_file"; \
	elif grep -qE '^[^#]*"<[^"]+>"' "$$env_file"; then \
		count=$$(grep -cE '^[^#]*"<[^"]+>"' "$$env_file"); \
		printf "  \033[33m⚠\033[0m %s にプレースホルダー残 %s個 (修復: make setup-fastlane-env)\n" "$$env_file" "$$count"; \
	else \
		printf "  \033[32m✓\033[0m %s\n" "$$env_file"; \
	fi; \
	echo ""; \
	drift_rc=0; python3 bin/doctor-drift || drift_rc=$$?; \
	case $$drift_rc in 0) ;; 2) warn=1 ;; *) error=1 ;; esac; \
	echo ""; \
	if [ $$error -ne 0 ]; then \
		printf "\033[31m✗ doctor fail\033[0m\n"; exit 1; \
	elif [ $$warn -ne 0 ]; then \
		printf "\033[33m⚠ doctor pass（実機とのずれに警告あり。上の ⚠ を確認）\033[0m\n"; \
	else \
		printf "\033[32m✓ doctor pass\033[0m\n"; \
	fi

setup-fastlane-env:
	@bash ./bin/setup-fastlane-env

macos-defaults:
	@bash ./bin/apply-macos-defaults

validate: lint test-validation-gates test-bootstrap test-cloud test-privacy test-orca test-worktree test-hooks test-permissions test-doctor test-instructions test-skills docs-check privacy-check instructions-check readme-check design-check
	@if [ "$${CI:-}" = "true" ]; then \
	  $(MAKE) check-conflicts; \
	else \
	  $(MAKE) check-strict; \
	fi
	@echo "▶ TOML 構文チェック"
	@if [ -z "$(TOML_PYTHON)" ]; then \
	  echo "  ⚠ tomllib対応python (3.11+) が見つからず（スキップ）"; \
	else \
	  { git ls-files stow | grep -E '\.toml$$'; \
	    [ ! -f templates/codex-config.toml.template ] || printf '%s\n' templates/codex-config.toml.template; \
	  } | while read -r file; do [ -f "$$file" ] && printf '%s\n' "$$file"; done \
	    | xargs -I{} $(TOML_PYTHON) -c 'import tomllib,sys; tomllib.load(open(sys.argv[1],"rb"))' {} \
	    && echo "  ✓ TOML"; \
	fi
	@echo "▶ JSON 構文チェック"
	@{ git ls-files stow | grep -E '\.json$$'; \
	  [ ! -f templates/codex-hooks.json.template ] || printf '%s\n' templates/codex-hooks.json.template; \
	} | while read -r file; do [ -f "$$file" ] && printf '%s\n' "$$file"; done \
	  | xargs -I{} python3 -c 'import json,sys; json.load(open(sys.argv[1]))' {} \
	  && echo "  ✓ JSON"
	@echo "▶ .mjs 構文チェック"
	@if command -v node >/dev/null 2>&1; then \
	  $(MAKE) validate-node-syntax; \
	else \
	  echo "  ⚠ node 未導入（スキップ）"; \
	fi
	@echo "▶ 絶対パス混入チェック（ユーザー名依存）"
	@hits=$$(git grep -n -I -E '/Users/[a-zA-Z0-9_-]+' -- stow templates bootstrap.sh bin 2>/dev/null || true); \
	if [ -n "$$hits" ]; then \
	  printf '%s\n' "$$hits"; \
	  echo "  ✗ 絶対パスが残存（新PCで壊れる）"; exit 1; \
	else \
	  echo "  ✓ 絶対パスなし（stow/, bootstrap.sh, bin/）"; \
	fi
	@echo "▶ AIツール local-state 混入チェック"
	@if git ls-files stow/claude/.claude stow/codex/.codex 2>/dev/null \
	    | grep -E '(^|/)(installation_id|auth\.json|history\.jsonl|.*\.sqlite([^/]*)?|\.rc-[^/]+|process_manager(/.*)?)$$' \
	    | grep -q .; then \
	  echo "  ✗ local stateがStow対象に混入（git管理下）"; exit 1; \
	else \
	  echo "  ✓ local stateなし"; \
	fi
	@echo "▶ 公開対象外ファイルの追跡チェック"
	@if git ls-files stow/claude/.claude \
	    | grep -Eq '(^stow/claude/\.claude/[^/]*\.local\.md$$|^stow/claude/\.claude/skills/fact(/|$$))'; then \
	  echo "  ✗ 個人向けClaude設定がGit管理下（修復: 対象を git rm --cached で追跡解除）"; exit 1; \
	fi
	@if git ls-files | while read -r file; do [ -e "$$file" ] && printf '%s\n' "$$file"; done \
	    | grep -Eq '(^stow/codex/\.codex/(config\.toml|hooks\.json)$$|\.pptx\.inspect\.ndjson$$|/otake-shol-self-introduction\.pptx$$)'; then \
	  echo "  ✗ ローカル設定またはPPTX検査生成物がGit管理下"; exit 1; \
	else \
	  echo "  ✓ 公開対象外ファイルなし"; \
	fi
	@if [ "$${CI:-}" = "true" ]; then \
	  echo "▶ doctor はCIの空HOMEではスキップ（Stow競合はcheck-conflictsで検証済み）"; \
	else \
	  $(MAKE) doctor; \
	fi
	@echo ""
	@printf "\033[32m✓ validate pass（リポジトリは新PCに移植可能）\033[0m\n"

snapshot:
	@mkdir -p $(SNAPSHOT_DIR)
	@echo "▶ 現PC状態をスナップショット: $(SNAPSHOT_DIR)"
	@if command -v brew >/dev/null 2>&1; then \
	  brew bundle dump --file=$(SNAPSHOT_DIR)/Brewfile.actual --force --describe 2>/dev/null \
	    && echo "  ✓ Brewfile.actual" || echo "  ⚠ brew bundle dump 失敗"; \
	else echo "  - brew 未導入"; fi
	@if command -v asdf >/dev/null 2>&1; then \
	  asdf current > $(SNAPSHOT_DIR)/asdf-current.txt 2>/dev/null \
	    && echo "  ✓ asdf-current"; \
	else echo "  - asdf 未導入"; fi
	@if command -v claude >/dev/null 2>&1; then \
	  claude mcp list > $(SNAPSHOT_DIR)/claude-mcp.txt 2>/dev/null \
	    && echo "  ✓ claude-mcp"; \
	else echo "  - claude 未導入"; fi
	@if command -v gh >/dev/null 2>&1; then \
	  gh auth status > $(SNAPSHOT_DIR)/gh-auth.txt 2>&1 \
	    && echo "  ✓ gh-auth" || echo "  ⚠ gh 未ログイン"; \
	else echo "  - gh 未導入"; fi
	@if [ -d "$$HOME/.appstoreconnect" ]; then \
	  ls -la "$$HOME/.appstoreconnect/" > $(SNAPSHOT_DIR)/appstoreconnect.txt 2>/dev/null \
	    && echo "  ✓ asc-keys"; \
	else echo "  - ASC keys なし"; fi
	@defaults read NSGlobalDomain > $(SNAPSHOT_DIR)/defaults-global.txt 2>/dev/null \
	  && echo "  ✓ defaults-global" || echo "  - defaults 取得失敗"
	@if [ -f $(SNAPSHOT_DIR)/Brewfile.actual ]; then \
	  diff -u Brewfile $(SNAPSHOT_DIR)/Brewfile.actual > $(SNAPSHOT_DIR)/Brewfile.drift 2>/dev/null || true; \
	  if [ -s $(SNAPSHOT_DIR)/Brewfile.drift ]; then \
	    echo "  ⚠ Brewfileドリフトあり: $(SNAPSHOT_DIR)/Brewfile.drift"; \
	  else \
	    echo "  ✓ Brewfile と実環境一致"; \
	    rm -f $(SNAPSHOT_DIR)/Brewfile.drift; \
	  fi; \
	fi
	@echo ""
	@printf "\033[32m✓ snapshot 完了: %s\033[0m\n" "$(SNAPSHOT_DIR)"

new-mac:
	@printf '%s\n' \
	  "▶ 新PC移行手順（順番に実行）" \
	  "" \
	  "  1. xcode-select --install" \
	  "  2. bash bootstrap.sh -y                       # Brewfile + Stow + macOS設定" \
	  "  3. make doctor                                # Stow健全性" \
	  "  4. make validate                              # リポジトリ整合性" \
	  "  5. make runtimes-install                      # asdf runtime（必要時のみ）" \
	  "  6. make setup-fastlane-env                    # ASC使う場合" \
	  "" \
	  "▶ 手動セットアップ（dotfiles外）" \
	  "" \
	  "  - App Store で Xcode をインストール（fastlane / iOS開発で必須）" \
	  "  - 1Password ログイン → SSH鍵 / GPG鍵 / .p8 を ~/.ssh, ~/.gnupg, ~/.appstoreconnect/ に配置" \
	  "  - gh auth login" \
	  "  - claude login" \
	  "  - codex login" \
	  "  - Orcaを起動し、リポジトリとAIエージェントを設定（orca open --json）" \
	  "  - orca status --json                          # Orcaの起動・接続確認" \
	  "  - make orca-apply                             # Orca Automationsを定義から復元（local/は旧PCからコピー）" \
	  "  - Muse（macOS 14以降）: https://ai.meta.com/muse/download/ から手動導入（Homebrew cask無効化中）" \
	  "  - p10k configure                              # プロンプト初期化" \
	  "" \
	  "▶ 移行直後の確認" \
	  "" \
	  "  - 旧PCで事前に make snapshot → .snapshot/<ts>/ を新PCにコピー" \
	  "  - 新PCで make snapshot → 旧PCの .snapshot/ と diff して欠落確認" \
	  "  - 操作履歴も旧PCからコピー（利用実績の棚卸しに使う。消えると遡れない）:" \
	  "      ~/.local/share/atuin/  ~/.claude/history.jsonl  ~/.claude/projects/  ~/.codex/history.jsonl" \
	  ""

doctor-plan:
	@echo "▶ Stow 修復候補（変更なし）"; \
	for pkg in $(PACKAGES); do \
		diff=$$($(STOW) --simulate -v $(STOW_SIMULATE_FLAGS) $$pkg 2>&1 \
			| grep -vE "^WARNING: in simulation|^$$" || true); \
		if [ -n "$$diff" ]; then \
			printf "\n=== %s ===\n" "$$pkg"; \
			printf "%s\n" "$$diff"; \
			printf "修復候補: make install-%s\n" "$$pkg"; \
		fi; \
	done; \
	echo ""; \
	echo "▶ 壊れた dotfiles 由来リンク（削除は手動確認）"; \
	for d in $(DOCTOR_LINK_DIRS); do \
		find "$$d" -maxdepth 4 -type l 2>/dev/null; \
	done | sort -u | while read -r l; do \
		[ -e "$$l" ] && continue; \
		target=$$(readlink "$$l" 2>/dev/null || true); \
		printf "%s" "$$target" | grep -q dotfiles || continue; \
		printf "  %s -> %s\n" "$$l" "$$target"; \
	done

doctor-clean-broken:
	@if [ "$${CONFIRM:-}" != "delete-broken-links" ]; then \
		echo "壊れた dotfiles 由来リンクを削除するには CONFIRM=delete-broken-links を付けてください"; \
		echo "例: make doctor-clean-broken CONFIRM=delete-broken-links"; \
		exit 2; \
	fi
	@for d in $(DOCTOR_LINK_DIRS); do \
		find "$$d" -maxdepth 4 -type l 2>/dev/null; \
	done | sort -u | while read -r l; do \
		[ -e "$$l" ] && continue; \
		target=$$(readlink "$$l" 2>/dev/null || true); \
		printf "%s" "$$target" | grep -q dotfiles || continue; \
		printf "delete %s -> %s\n" "$$l" "$$target"; \
		rm -- "$$l"; \
	done

bootstrap:
	bash bootstrap.sh

SHELLCHECK_TARGETS := bootstrap.sh \
	.githooks/pre-push \
	bin/setup-fastlane-env bin/setup-codex-config bin/apply-macos-defaults \
	bin/setup-cloud-claude templates/claude-cloud-launcher.sh \
	tests/bootstrap-safety.sh tests/validation-gates.sh tests/cloud-setup.sh \
	$(wildcard stow/claude/.claude/hooks/*.sh) \
	$(wildcard stow/codex/.codex/hooks/*.sh) \
	$(wildcard stow/codex/.codex/bin/*.sh) \
	$(wildcard stow/design/.local/bin/*)

lint: lint-node-syntax
	@shellcheck -S warning $(SHELLCHECK_TARGETS)

lint-node-syntax:
	@if command -v node >/dev/null 2>&1; then \
		for file in $(CODEX_MJS_FILES); do \
			[ -f "$$file" ] || continue; \
			node --check "$$file" || exit $$?; \
		done; \
	else \
		echo "node not found; skipping Codex .mjs syntax check"; \
	fi

validate-node-syntax:
	@for file in $(NODE_SYNTAX_FILES); do \
		[ -f "$$file" ] || continue; \
		node --check "$$file" || exit $$?; \
	done; \
	echo "  ✓ Node syntax"

test-bootstrap:
	@bash tests/bootstrap-safety.sh

# クラウド環境へのユーザー設定の展開（bin/setup-cloud-claude とランチャー）
.PHONY: test-cloud
test-cloud:
	@bash tests/cloud-setup.sh

# クラウドへ展開するファイルの一覧を作り直す（スキルやコマンドのファイルを増減したら実行）
.PHONY: cloud-manifest
cloud-manifest:
	@bash bin/setup-cloud-claude --manifest > templates/claude-cloud-manifest.tsv
	@echo "✓ templates/claude-cloud-manifest.tsv を更新した"

test-validation-gates:
	@bash tests/validation-gates.sh

setup-claude-local:
	@python3 bin/setup-claude-local

setup-privacy-hook:
	@python3 bin/setup-privacy-hook

privacy-check:
	@python3 bin/check-public-content --index

test-privacy:
	@python3 -B -m unittest discover -s tests -p 'test_*privacy*.py'
	@python3 -B -m unittest discover -s tests -p 'test_public_content.py'

test-orca:
	@python3 -B -m unittest discover -s tests -p 'test_orca_*.py'

.PHONY: test-worktree
test-worktree:
	@python3 -B -m unittest discover -s tests -p 'test_worktree_*.py'

# settings.json のフックが、イベントの対応しない型や存在しないスクリプトを使っていないか
.PHONY: test-hooks
test-hooks:
	@python3 -B -m unittest discover -s tests -p 'test_claude_hooks.py'

# 決めた確認・拒否のルール（対外送信の ask、このリポジトリでのまとめてステージの deny）が消えていないか
.PHONY: test-permissions
test-permissions:
	@python3 -B -m unittest discover -s tests -p 'test_claude_permissions.py'

# make doctor の「実機とのずれ」検査（bin/doctor-drift）の判定
.PHONY: test-doctor
test-doctor:
	@python3 -B -m unittest discover -s tests -p 'test_doctor_*.py'

# CLAUDE.md と Codex の AGENTS.md に二重に持つ節が同じ文面か（bin/check-shared-instructions）
.PHONY: instructions-check
instructions-check:
	@python3 bin/check-shared-instructions

# 上の一致検査（bin/check-shared-instructions）の判定
.PHONY: test-instructions
test-instructions:
	@python3 -B -m unittest discover -s tests -p 'test_shared_instructions.py'

# 共有スキルの scripts/*.test.mjs をまとめて実行する（docs/skill-design.md の回帰テスト）
.PHONY: test-skills
test-skills:
	@files=$$(find stow -path '*/.agents/skills/*/scripts/*.test.mjs' -not -path '*/node_modules/*' | sort); \
	if [ -z "$$files" ]; then echo "スキルのテストなし"; else node --test $$files; fi

# docs/ を OKF（Open Knowledge Format）バンドルとして検査する（okf スキル）
.PHONY: docs-check
docs-check:
	@echo "▶ docs/ OKF チェック"
	@node stow/agents/.agents/skills/okf/scripts/check-okf.mjs docs

orca-plan:
	@bin/orca-automations plan

orca-apply:
	@bin/orca-automations apply

design-check:
	@command -v node >/dev/null 2>&1 || { \
		echo "node not found; OVSのビルドとCLI実行に必須です（brew install node）"; \
		exit 1; \
	}
	@node --check $(VISUAL_SYSTEM_DIR)/scripts/build.mjs
	@node --check $(VISUAL_SYSTEM_DIR)/scripts/core.mjs
	@node --check $(VISUAL_SYSTEM_DIR)/scripts/ovs.mjs
	@node --check $(VISUAL_SYSTEM_DIR)/scripts/browser.mjs
	@node --check $(VISUAL_SYSTEM_DIR)/scripts/deck.mjs
	@node --check $(VISUAL_SYSTEM_DIR)/scripts/deck-check.mjs
	@node --check $(VISUAL_SYSTEM_DIR)/scripts/deck-motion.mjs
	@node --check $(VISUAL_SYSTEM_DIR)/scripts/svg-contrast.mjs
	@node --check $(VISUAL_SYSTEM_DIR)/scripts/contrast-mutation.mjs
	@node $(VISUAL_SYSTEM_DIR)/scripts/build.mjs --check
	@$(MAKE) design-json-check
	@node --test $(VISUAL_SYSTEM_DIR)/test/*.test.mjs
	@$(MAKE) design-mutation
	@$(MAKE) design-contrast
	@node $(VISUAL_SYSTEM_DIR)/scripts/ovs.mjs deck lint $(VISUAL_SYSTEM_DIR)/examples/slide.md >/dev/null
	@echo "✓ visual-system slide lint"
	@$(MAKE) design-svg-check
	@$(MAKE) design-render-check
	@$(MAKE) design-marp-check

design-json-check:
	@[ -d "$(VISUAL_SYSTEM_DIR)" ] || { echo "visual-system directory not found: $(VISUAL_SYSTEM_DIR)"; exit 1; }
	@while IFS= read -r -d '' json; do \
		node -e 'JSON.parse(require("node:fs").readFileSync(process.argv[1], "utf8"))' "$$json" || exit $$?; \
	done < <(find $(VISUAL_SYSTEM_DIR) -name '*.json' -type f -print0)

design-svg-check:
	@[ -d "$(VISUAL_SYSTEM_DIR)/generated" ] || { echo "generated directory not found: $(VISUAL_SYSTEM_DIR)/generated"; exit 1; }
	@if command -v xmllint >/dev/null 2>&1; then \
		while IFS= read -r -d '' svg; do \
			xmllint --noout "$$svg" || exit $$?; \
		done < <(find $(VISUAL_SYSTEM_DIR)/generated -name '*.svg' -type f -print0); \
		echo "✓ visual-system SVG"; \
	else \
		echo "xmllint not found; skipping visual-system SVG syntax check"; \
	fi

design-render-check:
	@[ -d "$(VISUAL_SYSTEM_DIR)/generated/templates" ] || { echo "template directory not found: $(VISUAL_SYSTEM_DIR)/generated/templates"; exit 1; }
	@if command -v rsvg-convert >/dev/null 2>&1; then \
		tmp_png=$$(mktemp "$${TMPDIR:-/tmp}/ovs-render.XXXXXX"); \
		trap 'rm -f "$$tmp_png"' EXIT; \
		while IFS= read -r -d '' svg; do \
			rsvg-convert --width 320 --output "$$tmp_png" "$$svg" || exit $$?; \
		done < <(find $(VISUAL_SYSTEM_DIR)/generated/templates -name '*.svg' -type f -print0); \
		echo "✓ visual-system 320px render"; \
	else \
		echo "rsvg-convert not found; skipping visual-system render check"; \
	fi

design-marp-check:
	@[ -f "$(VISUAL_SYSTEM_DIR)/generated/marp.css" ] || { echo "Marp theme not found: $(VISUAL_SYSTEM_DIR)/generated/marp.css"; exit 1; }
	@[ -f "$(VISUAL_SYSTEM_DIR)/examples/slide.md" ] || { echo "slide example not found: $(VISUAL_SYSTEM_DIR)/examples/slide.md"; exit 1; }
	@if command -v $${MARP_BIN:-marp} >/dev/null 2>&1; then \
		tmp_html=$$(mktemp "$${TMPDIR:-/tmp}/ovs-marp.XXXXXX"); \
		trap 'rm -f "$$tmp_html"' EXIT; \
		$${MARP_BIN:-marp} --no-stdin --html --theme $(VISUAL_SYSTEM_DIR)/generated/marp.css \
			$(VISUAL_SYSTEM_DIR)/examples/slide.md --output "$$tmp_html" >/dev/null || exit $$?; \
		echo "✓ visual-system Marp theme"; \
	else \
		echo "marp not found; skipping visual-system theme check"; \
	fi

design-test:
	@node --test $(DESIGN_TESTS)

design-mutation:
	@node $(VISUAL_SYSTEM_DIR)/scripts/contrast-mutation.mjs

design-contrast:
	@node $(VISUAL_SYSTEM_DIR)/scripts/ovs.mjs contrast $(VISUAL_SYSTEM_DIR)/generated/templates

clean:
	@find . -name "*.backup.*" -delete
	@find . -name "*~" -delete
	@find . -name ".DS_Store" -delete
	@echo "✓ クリーンアップ完了"

packages:
	@echo $(PACKAGES)

stats:
	@pkg_count=$$(printf "%s\n" $(PACKAGES) | wc -l | tr -d ' '); \
	brew_count=$$(awk '/^[[:space:]]*brew /{count++} END{print count+0}' Brewfile); \
	cask_count=$$(awk '/^[[:space:]]*cask /{count++} END{print count+0}' Brewfile); \
	mas_count=$$(awk '/^[[:space:]]*mas /{count++} END{print count+0}' Brewfile); \
	printf "stow packages: %s\n" "$$pkg_count"; \
	printf "brew formulae: %s\n" "$$brew_count"; \
	printf "brew casks: %s\n" "$$cask_count"; \
	printf "mas apps: %s\n" "$$mas_count"; \
	printf "Brewfile total: %s\n" "$$((brew_count + cask_count + mas_count))"

readme-check:
	@pkg_count=$$(printf "%s\n" $(PACKAGES) | wc -l | tr -d ' '); \
	brew_count=$$(awk '/^[[:space:]]*brew /{count++} END{print count+0}' Brewfile); \
	cask_count=$$(awk '/^[[:space:]]*cask /{count++} END{print count+0}' Brewfile); \
	mas_count=$$(awk '/^[[:space:]]*mas /{count++} END{print count+0}' Brewfile); \
	brew_total=$$((brew_count + cask_count + mas_count)); \
	alias_count=$$(awk '/^alias /{count++} END{print count+0}' stow/zsh/.zsh/aliases/core.zsh); \
	claude_hook_count=$$(git ls-files --cached 'stow/claude/.claude/hooks/*.sh' | wc -l | tr -d ' '); \
	claude_command_count=$$(git ls-files --cached 'stow/claude/.claude/commands/*.md' | wc -l | tr -d ' '); \
	error=0; \
	grep -qE "GNU Stowパッケージ（$${pkg_count}個）" README.md || { echo "READMEのStowパッケージ数が不一致: $$pkg_count (修復: make readme-sync)"; error=1; }; \
	grep -qE "Brewfile $${brew_total}パッケージ" README.md || { echo "READMEのBrewfile件数が不一致: $$brew_total (修復: make readme-sync)"; error=1; }; \
	grep -qE "遅延読み込み・$${alias_count}エイリアス・" README.md || { echo "READMEのzshエイリアス数が不一致: $$alias_count (修復: make readme-sync)"; error=1; }; \
	grep -qE "Claude Code（$${claude_hook_count} hookスクリプト・$${claude_command_count}コマンド・" README.md || { echo "READMEのClaude hook/コマンド数が不一致: hooks=$$claude_hook_count commands=$$claude_command_count (修復: make readme-sync)"; error=1; }; \
	exit $$error

readme-sync:
	@pkg_count=$$(printf "%s\n" $(PACKAGES) | wc -l | tr -d ' '); \
	brew_count=$$(awk '/^[[:space:]]*brew /{count++} END{print count+0}' Brewfile); \
	cask_count=$$(awk '/^[[:space:]]*cask /{count++} END{print count+0}' Brewfile); \
	mas_count=$$(awk '/^[[:space:]]*mas /{count++} END{print count+0}' Brewfile); \
	brew_total=$$((brew_count + cask_count + mas_count)); \
	alias_count=$$(awk '/^alias /{count++} END{print count+0}' stow/zsh/.zsh/aliases/core.zsh); \
	claude_hook_count=$$(git ls-files --cached 'stow/claude/.claude/hooks/*.sh' | wc -l | tr -d ' '); \
	claude_command_count=$$(git ls-files --cached 'stow/claude/.claude/commands/*.md' | wc -l | tr -d ' '); \
	uname_s=$$(uname -s); \
	if [ "$$uname_s" = "Darwin" ]; then sed_i=(-i ''); else sed_i=(-i); fi; \
	sed "$${sed_i[@]}" -E "s/GNU Stowパッケージ（[0-9]+個）/GNU Stowパッケージ（$${pkg_count}個）/g" README.md; \
	sed "$${sed_i[@]}" -E "s/Brewfile [0-9]+パッケージ/Brewfile $${brew_total}パッケージ/g" README.md; \
	sed "$${sed_i[@]}" -E "s/遅延読み込み・[0-9]+エイリアス・/遅延読み込み・$${alias_count}エイリアス・/g" README.md; \
	sed "$${sed_i[@]}" -E "s/Claude Code（[0-9]+ hookスクリプト・[0-9]+コマンド・/Claude Code（$${claude_hook_count} hookスクリプト・$${claude_command_count}コマンド・/g" README.md; \
	printf "stow=%s brew_total=%s alias=%s claude_hooks=%s claude_cmd=%s に同期しました\n" "$$pkg_count" "$$brew_total" "$$alias_count" "$$claude_hook_count" "$$claude_command_count"

runtimes-install:
	@if ! command -v asdf >/dev/null 2>&1; then echo "asdf not found"; exit 1; fi
	@if [ ! -f "$(TOOL_VERSIONS)" ]; then echo "$(TOOL_VERSIONS) が見つかりません"; exit 1; fi
	@while read -r tool version _; do \
		[ -z "$$tool" ] && continue; \
		case "$$tool" in \#*) continue ;; esac; \
		if ! asdf plugin list 2>/dev/null | grep -qx "$$tool"; then \
			printf "plugin add %s\n" "$$tool"; \
			asdf plugin add "$$tool"; \
		fi; \
		if [ "$$version" = system ]; then printf "skip %s system（Homebrew・OS の版を使う）\n" "$$tool"; continue; fi; \
		printf "install %s %s\n" "$$tool" "$$version"; \
		asdf install "$$tool" "$$version"; \
	done < "$(TOOL_VERSIONS)"

versions-audit:
	@tool_versions="$(TOOL_VERSIONS)"; \
	if [ ! -f "$$tool_versions" ]; then echo "$$tool_versions が見つかりません"; exit 1; fi; \
	if ! command -v asdf >/dev/null 2>&1; then echo "asdf not found"; exit 1; fi; \
	while read -r tool version _; do \
		[ -z "$$tool" ] && continue; \
		case "$$tool" in \#*) continue ;; esac; \
		[ "$$version" = system ] && continue; \
		latest=$$(asdf latest "$$tool" 2>/dev/null || true); \
		case "$$latest" in "No compatible versions available"*|"No versions available"*) latest="" ;; esac; \
		if [ -n "$$latest" ] && [ "$$latest" != "$$version" ]; then \
			printf "  ⚠ %s pinned=%s latest=%s\n" "$$tool" "$$version" "$$latest"; \
		elif [ -z "$$latest" ]; then \
			printf "  ? %s pinned=%s latest=unknown\n" "$$tool" "$$version"; \
		else \
			printf "  ✓ %s pinned=%s\n" "$$tool" "$$version"; \
		fi; \
	done < "$$tool_versions"
