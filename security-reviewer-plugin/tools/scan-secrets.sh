#!/bin/bash
set -euo pipefail
# Secret scanner script
# Scans code for hardcoded secrets, API keys, and credentials

echo "🔍 Scanning for hardcoded secrets and credentials..."
echo "═══════════════════════════════════════════════════════════════"

# Define patterns to search (avoiding common false positives)
PATTERNS=(
    # API Keys and Tokens
    "api[_-]?key[[:space:]\"']*[=:][[:space:]\"']*[a-zA-Z0-9_-]{16,}"
    "api[_-]?secret[[:space:]\"']*[=:][[:space:]\"']*[a-zA-Z0-9_-]{16,}"
    "secret[_-]?key[[:space:]\"']*[=:][[:space:]\"']*[a-zA-Z0-9_-]{16,}"
    "jwt[_-]?secret[[:space:]\"']*[=:][[:space:]\"']*[a-zA-Z0-9_-]{8,}"
    "access[_-]?token[[:space:]\"']*[=:][[:space:]\"']*[a-zA-Z0-9_.-]{16,}"
    "auth[_-]?token[[:space:]\"']*[=:][[:space:]\"']*[a-zA-Z0-9_.-]{16,}"
    "bearer[[:space:]\"']+[A-Za-z0-9_.-]+\.[A-Za-z0-9_.-]+\.[A-Za-z0-9_.-]+"
    "password[[:space:]\"']*[=:][[:space:]\"']*[a-zA-Z0-9_-]{8,}"
    "passwd[[:space:]\"']*[=:][[:space:]\"']*[a-zA-Z0-9_-]{8,}"
    "pwd[[:space:]\"']*[=:][[:space:]\"']*[a-zA-Z0-9_-]{8,}"

    # AWS Keys
    "AKIA[0-9A-Z]{16}"
    "aws[_-]?access[_-]?key[_-]?id"
    "aws[_-]?secret[_-]?access[_-]?key"

    # GitHub Tokens
    "ghp_[A-Za-z0-9]{36}"
    "github[_-]?token"
    "gho_[A-Za-z0-9]{36}"

    # Private Keys
    "-----BEGIN[ ]OPENSSH PRIVATE KEY-----"
    "-----BEGIN[ ]RSA PRIVATE KEY-----"
    "-----BEGIN[ ]EC PRIVATE KEY-----"
    "-----BEGIN[ ]DSA PRIVATE KEY-----"

    # Database Connection Strings
    "mongodb://[^\"[:space:]]+"
    "mysql://[^\"[:space:]]+"
    "postgresql://[^\"[:space:]]+"
    "redis://[^\"[:space:]]+"

    # Slack/Discord Tokens
    "xox[baprs]-[0-9]{10,13}-[0-9]{10,13}-[A-Za-z0-9]{24,}"

    # Stripe Keys
    "sk_live_[0-9a-zA-Z]{24,}"
    "pk_live_[0-9a-zA-Z]{24,}"

    # SendGrid
    "SG\\.[a-zA-Z0-9_-]{22}\\.[a-zA-Z0-9_-]{43}"

    # JWT tokens (decoded)
    "eyJ[a-zA-Z0-9_-]+\\.eyJ[a-zA-Z0-9_-]+\\.[a-zA-Z0-9_-]+"
)

# Files to exclude
EXCLUDE_DIRS="node_modules|\.git|vendor|bower_components|jspm_packages"

FOUND=0

for pattern in "${PATTERNS[@]}"; do
    RESULTS=$(grep -rEn --include="*.js" --include="*.ts" --include="*.py" --include="*.java" --include="*.go" --include="*.rb" --include="*.php" --include="*.cs" --include="*.json" --include="*.yaml" --include="*.yml" --include="*.sh" --include="*.env*" --include="*.config.*" --include="*.conf" --include="*.ini" . 2>/dev/null | grep -vE "$EXCLUDE_DIRS" | grep -iE -- "$pattern" || true)

    if [ -n "$RESULTS" ]; then
        FOUND=1
        echo ""
        echo "⚠️  Pattern matched:"
        echo "$RESULTS" | head -10
        LINE_COUNT=$(echo "$RESULTS" | wc -l | tr -d ' ')
        if [ "$LINE_COUNT" -gt 1 ]; then
            echo "   ... and more matches"
        fi
    fi
done

if [ $FOUND -eq 0 ]; then
    echo ""
    echo "✅ No obvious hardcoded secrets detected"
    echo "   Note: This is a basic scan. Manual review is still recommended."
fi

echo ""
echo "═══════════════════════════════════════════════════════════════"
echo "Recommendation: Use environment variables or secrets managers"