#!/bin/bash
# Project verification helper for Codex.
#
# Exit codes:
#   0  every check that ran passed (skips are counted and reported)
#   1  at least one check failed
#   2  no check could run (nothing was verified; this is not a pass)

set -euo pipefail

project_path="${1:-.}"
cd "$project_path"

passed=0
failed=0
skipped=0

# Run one check and count the result.
run_check() {
    if "$@"; then
        passed=$((passed + 1))
    else
        failed=$((failed + 1))
    fi
}

# Record a skipped check with its reason.
skip_check() {
    local reason="$1"
    echo "  ${reason}, skipped"
    skipped=$((skipped + 1))
}

echo "=== verification start ==="

echo ""
echo "TypeScript..."
if [ -f "tsconfig.json" ]; then
    if [ -x "node_modules/.bin/tsc" ]; then
        run_check ./node_modules/.bin/tsc --noEmit
    elif command -v tsc >/dev/null 2>&1; then
        run_check tsc --noEmit
    else
        skip_check "tsc not found"
    fi
else
    skip_check "no tsconfig.json"
fi

echo ""
echo "Lint..."
if [ -f "package.json" ] && grep -q '"lint"' package.json 2>/dev/null; then
    run_check npm run lint
else
    skip_check "no lint script"
fi

echo ""
echo "Test..."
if [ -f "package.json" ] && grep -q '"test"' package.json 2>/dev/null; then
    run_check npm test
else
    skip_check "no test script"
fi

echo ""
echo "Make..."
if [ -f "Makefile" ] && grep -q '^validate:' Makefile 2>/dev/null; then
    run_check make validate
elif [ -f "Makefile" ] && grep -q '^lint:' Makefile 2>/dev/null; then
    run_check make lint
else
    skip_check "no validate or lint target"
fi

echo ""
echo "=== verification complete ==="
echo "passed ${passed} / failed ${failed} / skipped ${skipped}"
if [ "$failed" -gt 0 ]; then
    echo "${failed} check(s) failed"
    exit 1
elif [ "$passed" -eq 0 ]; then
    echo "no check could run (nothing was verified)"
    exit 2
elif [ "$skipped" -gt 0 ]; then
    echo "pass for the ${passed} check(s) that ran (${skipped} skipped, not verified)"
    exit 0
fi

echo "pass"
exit 0
