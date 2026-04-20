#!/bin/bash
# Security headers check script
# Analyzes HTTP security headers of a target URL

TARGET_URL="${1:-https://example.com}"

echo "🔍 Checking security headers for: $TARGET_URL"
echo "═══════════════════════════════════════════════════════════════"

# Fetch headers and analyze
HEADERS=$(curl -sI "$TARGET_URL" 2>/dev/null)

# Check each security header
check_header() {
    local header_name="$1"
    local description="$2"
    local severity="$3"

    if echo "$HEADERS" | grep -qi "^$header_name:"; then
        local value=$(echo "$HEADERS" | grep -i "^$header_name:" | cut -d: -f2- | xargs)
        echo "✅ $header_name: $value"
    else
        echo "❌ $header_name: MISSING ($severity severity: $description)"
    fi
}

echo ""
echo "📋 Security Headers Analysis:"
echo ""

check_header "Strict-Transport-Security" "HSTS ensures HTTPS only" "HIGH"
check_header "Content-Security-Policy" "Prevents XSS and injection attacks" "HIGH"
check_header "X-Frame-Options" "Clickjacking protection" "MEDIUM"
check_header "X-Content-Type-Options" "MIME sniffing prevention" "LOW"
check_header "X-XSS-Protection" "XSS filter (legacy browsers)" "LOW"
check_header "Referrer-Policy" "Controls referrer information" "LOW"
check_header "Permissions-Policy" "Controls browser features" "MEDIUM"
check_header "Cross-Origin-Opener-Policy" "Isolates browsing context" "MEDIUM"
check_header "Cross-Origin-Resource-Policy" "Prevents cross-origin leaks" "MEDIUM"
check_header "Cross-Origin-Embedder-Policy" "Controls embedding" "MEDIUM"

echo ""
echo "═══════════════════════════════════════════════════════════════"
echo "Analysis complete. Add missing headers to improve security."