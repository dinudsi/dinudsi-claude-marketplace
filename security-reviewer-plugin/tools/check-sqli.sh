#!/bin/bash
set -euo pipefail
# SQL Injection pattern scanner
# Scans codebase for dangerous raw SQL query constructions using concatenation or interpolation

echo "🔍 Scanning for potential SQL Injection (SQLi) patterns..."
echo "═══════════════════════════════════════════════════════════════"

SQLI_PATTERNS=(
    # SQL interpolation (e.g. ${var} or $var inside SQL strings)
    '(SELECT.*FROM|INSERT.*INTO|UPDATE.*SET|DELETE.*FROM).*[$]'

    # SQL concatenation (e.g. "SELECT..." + var)
    '(SELECT.*FROM|INSERT.*INTO|UPDATE.*SET|DELETE.*FROM).*[[:space:]"'"'"']*\+[[:space:]"'"'"']*[a-zA-Z0-9_]'

    # PHP dot concatenation (e.g. 'SELECT...' . $var)
    '(SELECT.*FROM|INSERT.*INTO|UPDATE.*SET|DELETE.*FROM).*[[:space:]"'"'"']*\.[[:space:]"'"'"']*\$'

    # Python formatting (e.g. "SELECT..." % var)
    '(SELECT.*FROM|INSERT.*INTO|UPDATE.*SET|DELETE.*FROM).*%[[:space:]]*[a-zA-Z0-9_\(]'

    # Python format function (e.g. "SELECT...".format(var))
    '(SELECT.*FROM|INSERT.*INTO|UPDATE.*SET|DELETE.*FROM).*\.format\('
)

# Helper function to grep across common code file types
grep_code() {
    grep -rEn \
        --include="*.js" --include="*.ts" --include="*.py" \
        --include="*.java" --include="*.go" --include="*.rb" \
        --include="*.php" --include="*.cs" --include="*.kt" \
        --include="*.swift" \
        . 2>/dev/null || true
}

FOUND=0

for pattern in "${SQLI_PATTERNS[@]}"; do
    # Search for dangerous pattern, ignoring node_modules and target scripts
    RESULTS=$(grep_code | grep -iE -- "$pattern" | grep -vE "node_modules|\.git" || true)

    if [ -n "$RESULTS" ]; then
        FOUND=1
        echo "⚠️  Potential SQL Injection sink pattern detected:"
        echo "   Pattern: $pattern"
        echo "$RESULTS" | sed 's/^/   /'
        echo ""
    fi
done

if [ $FOUND -eq 0 ]; then
    echo ""
    echo "✅ No obvious raw SQL injection patterns detected"
    echo "   Note: This is a static heuristic check. Keep using ORMs or parameterized queries."
fi

echo ""
echo "═══════════════════════════════════════════════════════════════"
echo "SQLi Prevention Best Practices:"
echo "   1. ALWAYS use parameterized queries or prepared statements"
echo "   2. Never concatenate user input directly into SQL query strings"
echo "   3. Utilize object-relational mapping (ORM) libraries safely"
echo "   4. Practice principle of least privilege for database service users"
echo "   5. Sanitize and validate inputs even when parameters are used"
