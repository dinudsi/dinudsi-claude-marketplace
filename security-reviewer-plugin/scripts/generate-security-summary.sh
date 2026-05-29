#!/bin/bash
# generate-security-summary.sh
# Generates a summary of security-relevant activities in the session

set -euo pipefail

echo ""
echo "═══════════════════════════════════════════════════════════════"
echo "              🔒 Security Review Session Summary               "
echo "═══════════════════════════════════════════════════════════════"
echo ""

# Check if we're in a git repository
if git rev-parse --is-inside-work-tree > /dev/null 2>&1; then
    echo "📊 Files analyzed:"
    CHANGED_FILES=$(git diff --name-only HEAD 2>/dev/null | wc -l)
    echo "   • $CHANGED_FILES files modified in this session"

    # Check for new dependencies
    if git diff --name-only HEAD | grep -qE "(package\.json|requirements\.txt|go\.mod|Cargo\.toml|Gemfile|pom\.xml|\.csproj)$"; then
        echo "   • Dependencies may have changed - review carefully"
    fi
fi

# Check for uncommitted changes with potential security impact
if ! git diff-index --quiet HEAD -- 2>/dev/null; then
    SECURITY_SENSITIVE=$(git diff --name-only HEAD | grep -ciE "(auth|security|login|password|credential|secret|token|crypto|certificate|permission|access)" || true)
    if [ "$SECURITY_SENSITIVE" -gt 0 ]; then
        echo "⚠️  $SECURITY_SENSITIVE security-sensitive files modified"
    fi
fi

echo ""
echo "═══════════════════════════════════════════════════════════════"
echo "Run /security-reviewer:security-audit for a comprehensive review"
echo "═══════════════════════════════════════════════════════════════"
echo ""

exit 0