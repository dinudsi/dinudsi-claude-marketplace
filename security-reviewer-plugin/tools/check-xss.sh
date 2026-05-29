#!/bin/bash
set -euo pipefail
# Cross-Site Scripting (XSS) pattern scanner
# Scans codebase for unescaped HTML template rendering, innerHTML writes, and request echo parameters

echo "🔍 Scanning for potential Cross-Site Scripting (XSS) patterns..."
echo "═══════════════════════════════════════════════════════════════"

XSS_PATTERNS=(
    # JS/TS (Raw template rendering of HTML with variables, innerHTML, document.write)
    'res\.(send|write|end)[[:space:]]*\([[:space:]]*["'"'"'\`].*<.*[$]'
    'innerHTML[[:space:]]*=[[:space:]]*[a-zA-Z0-9_]'
    'dangerouslySetInnerHTML'
    'document\.write\([[:space:]]*'

    # PHP (Raw echo/print of request inputs)
    'echo[[:space:]]+.*\$_GET'
    'echo[[:space:]]+.*\$_POST'
    'echo[[:space:]]+.*\$_REQUEST'
    'print[[:space:]]+.*\$_GET'
    'print[[:space:]]+.*\$_POST'

    # Python (Flask render_template_string or Markup)
    'render_template_string\([[:space:]]*'
    'Markup\([[:space:]]*'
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

for pattern in "${XSS_PATTERNS[@]}"; do
    RESULTS=$(grep_code | grep -iE -- "$pattern" | grep -vE "node_modules|\.git" || true)

    if [ -n "$RESULTS" ]; then
        FOUND=1
        echo "⚠️  Potential XSS vulnerability pattern detected:"
        echo "   Pattern: $pattern"
        echo "$RESULTS" | sed 's/^/   /'
        echo ""
    fi
done

if [ $FOUND -eq 0 ]; then
    echo ""
    echo "✅ No obvious XSS patterns detected"
    echo "   Note: Always escape outputs, use templating engines with auto-escaping, and set CSP headers."
fi

echo "═══════════════════════════════════════════════════════════════"
echo "XSS Prevention Best Practices:"
echo "   1. Use context-aware output encoding (escape HTML, attributes, JS, CSS)"
echo "   2. Enable a strong Content Security Policy (CSP) header"
echo "   3. Prefer safe APIs (e.g. textContent, secure templating engines) over innerHTML"
echo "   4. Enable HttpOnly and Secure flags on cookies to mitigate token theft"
echo "   5. Sanitize HTML outputs using robust libraries (e.g. DOMPurify, sanitize-html)"
