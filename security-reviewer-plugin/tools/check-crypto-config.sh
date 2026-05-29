#!/bin/bash
set -euo pipefail
# Cryptography and Configuration vulnerability pattern scanner
# Scans codebase for weak hashing/encryption, permissive CORS headers, and verbose stack trace/env leaks

echo "🔍 Scanning for potential Weak Crypto & Insecure Configurations..."
echo "═══════════════════════════════════════════════════════════════"

CRYPTO_PATTERNS=(
    # Weak cryptographic hashing algorithms (MD5, SHA-1)
    'createHash\([[:space:]]*["'"'"'](md5|sha1)["'"'"']\)'
    '\b(md5|sha1)\([[:space:]]*[a-zA-Z0-9_"'"'"']'

    # Insecure random number generators in security contexts
    'Math\.random\(\)'

    # Weak CORS configurations allowing all origins
    'Access-Control-Allow-Origin.*[*]'
    'cors\([[:space:]]*\{[[:space:]]*origin[[:space:]]*:[[:space:]]*["'"'"'][*]["'"'"']'
    'origin[[:space:]]*:[[:space:]]*["'"'"'][*]["'"'"']'

    # Client-side information disclosures (raw stack trace, env variables)
    '\b(send|json|write)\([[:space:]]*[^)]*(err\.stack|process\.env)'
    'stack[[:space:]]*:[[:space:]]*err\.stack'
    '[a-zA-Z0-9_-]+[[:space:]]*:[[:space:]]*process\.env'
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

for pattern in "${CRYPTO_PATTERNS[@]}"; do
    RESULTS=$(grep_code | grep -iE -- "$pattern" | grep -vE "node_modules|\.git" || true)

    if [ -n "$RESULTS" ]; then
        FOUND=1
        echo "⚠️  Potential Weak Crypto or Insecure Configuration detected:"
        echo "   Pattern: $pattern"
        echo "$RESULTS" | sed 's/^/   /'
        echo ""
    fi
done

if [ $FOUND -eq 0 ]; then
    echo ""
    echo "✅ No obvious Weak Crypto or Insecure Configurations detected"
    echo "   Note: Always double-check encryption key lengths and CORS origins."
fi

echo ""
echo "═══════════════════════════════════════════════════════════════"
echo "Cryptography and Configuration Best Practices:"
echo "   1. NEVER use MD5 or SHA-1 for hashing passwords or generating signatures; use bcrypt, Argon2, or SHA-256"
echo "   2. Use cryptographically secure random number generators (e.g. crypto.randomBytes) instead of Math.random()"
echo "   3. Avoid using wildcard '*' for Access-Control-Allow-Origin in production APIs that require credentials"
echo "   4. Never return raw error stack traces (err.stack) or system environments (process.env) to public API clients"
echo "   5. Always define environment variables on server load and sanitize all outputs"
