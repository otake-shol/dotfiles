#!/bin/bash
# 検証フック: 型チェック + Lint + テスト + Makefile のゲートを一括実行
#
# 使い方:
#   ~/.claude/hooks/verify.sh [project_path]
#
# 引数なしの場合はカレントディレクトリで実行
#
# 終了コード:
#   0  実行したチェックがすべて成功（スキップがあれば件数を表示）
#   1  1件以上のチェックが失敗
#   2  実行できたチェックが0件（検証していない。成功ではない）

set -euo pipefail

project_path="${1:-.}"
cd "$project_path"

echo "=== 検証ループ開始 ==="

# 結果追跡
passed=0
failed=0
skipped=0

# チェックを1件実行して結果を数える
run_check() {
    if "$@"; then
        passed=$((passed + 1))
    else
        failed=$((failed + 1))
    fi
}

# スキップを理由つきで記録する
skip_check() {
    local reason="$1"
    echo "  ⏭️ ${reason}、スキップ"
    skipped=$((skipped + 1))
}

# 1. 型チェック
echo ""
echo "📝 型チェック..."
if [ -f "tsconfig.json" ]; then
    if [ -f "node_modules/.bin/tsc" ]; then
        run_check ./node_modules/.bin/tsc --noEmit
    elif command -v tsc &>/dev/null; then
        run_check tsc --noEmit
    else
        skip_check "TypeScript未インストール"
    fi
else
    skip_check "tsconfig.jsonなし"
fi

# 2. Lint
echo ""
echo "🔍 Lint..."
if [ -f "package.json" ]; then
    if grep -q '"lint"' package.json 2>/dev/null; then
        run_check npm run lint
    elif [ -f "node_modules/.bin/eslint" ]; then
        run_check ./node_modules/.bin/eslint . --ext .js,.jsx,.ts,.tsx
    else
        skip_check "ESLint未設定"
    fi
else
    skip_check "package.jsonなし"
fi

# 3. テスト
echo ""
echo "🧪 テスト..."
if [ -f "package.json" ]; then
    if grep -q '"test"' package.json 2>/dev/null; then
        run_check npm test
    else
        skip_check "testスクリプトなし"
    fi
else
    skip_check "package.jsonなし"
fi

# 4. Makefile のゲート（validate があれば優先、無ければ lint）
echo ""
echo "🛠 Make..."
if [ -f "Makefile" ] && grep -q '^validate:' Makefile 2>/dev/null; then
    run_check make validate
elif [ -f "Makefile" ] && grep -q '^lint:' Makefile 2>/dev/null; then
    run_check make lint
else
    skip_check "validate / lint ターゲットなし"
fi

# 結果サマリー
echo ""
echo "=== 検証完了 ==="
echo "成功 ${passed} 件 / 失敗 ${failed} 件 / スキップ ${skipped} 件"
if [ "$failed" -gt 0 ]; then
    echo "❌ ${failed} 件のチェックが失敗"
    exit 1
elif [ "$passed" -eq 0 ]; then
    echo "⚠️ 実行できたチェックは0件（検証していません）"
    exit 2
elif [ "$skipped" -gt 0 ]; then
    echo "✅ 実行した ${passed} 件はパス（${skipped} 件はスキップ。未検証の範囲あり）"
    exit 0
else
    echo "✅ すべてのチェックをパス"
    exit 0
fi
