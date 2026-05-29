#!/bin/bash
set -euo pipefail
# Authentication and Authorization Bypass pattern scanner
# Scans codebase for JWT 'none' algorithm bypasses, unverified decodes, and parameterized routes lacking middleware

echo "🔍 Scanning for potential Auth Bypass & Authorization flaws..."
echo "═══════════════════════════════════════════════════════════════"

AUTH_PATTERNS=(
    # JWT "none" algorithm vulnerability (CWE-347, OWASP A02:2021)
    'algorithm[[:space:]]*:[[:space:]]*["'"'"']none["'"'"']'
    'algorithms[[:space:]]*:[[:space:]]*\[[^\]]*["'"'"']none["'"'"']'

    # Unsafe raw JWT decoding without cryptographic verification
    'jwt\.decode\([[:space:]]*[a-zA-Z0-9_]'

    # Parameterized route definitions defined with handlers but missing middleware chains (CWE-284/CWE-862)
    'app\.(get|post|put|delete)\([[:space:]]*["'"'"'][-a-zA-Z0-9_/:.]*:[a-zA-Z0-9_-]+["'"'"'][[:space:]]*,[[:space:]]*\([^)]*\)[[:space:]]*=>'
    'router\.(get|post|put|delete)\([[:space:]]*["'"'"'][-a-zA-Z0-9_/:.]*:[a-zA-Z0-9_-]+["'"'"'][[:space:]]*,[[:space:]]*\([^)]*\)[[:space:]]*=>'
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

for pattern in "${AUTH_PATTERNS[@]}"; do
    RESULTS=$(grep_code | grep -iE -- "$pattern" | grep -vE "node_modules|\.git" || true)

    if [ -n "$RESULTS" ]; then
        FOUND=1
        echo "⚠️  Potential Authentication/Authorization bypass detected:"
        echo "   Pattern: $pattern"
        echo "$RESULTS" | sed 's/^/   /'
        echo ""
    fi
done

if [ $FOUND -eq 0 ]; then
    echo ""
    echo "✅ No obvious Authentication or Authorization bypass patterns detected"
    echo "   Note: Ensure all API endpoints implement role-based access control (RBAC)."
fi

echo "═══════════════════════════════════════════════════════════════"
echo "Auth Bypass & Authorization Prevention Best Practices:"
echo "   1. NEVER accept the 'none' algorithm for verifying JSON Web Tokens (JWT)"
echo "   2. Always use jwt.verify() with strong keys rather than jwt.decode()"
echo "   3. Implement robust authentication middleware on all parameterized/sensitive endpoints"
echo "   4. Practice Default Deny: require valid tokens/sessions unless explicitly allowlisted"
echo "   5. Ensure access control is enforced on the server-side, not just client-side"
