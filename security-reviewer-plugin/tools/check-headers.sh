#!/bin/bash
set -euo pipefail
# Security headers check script
# Analyzes HTTP security headers of a target URL

if ! command -v curl &> /dev/null; then
    echo "❌ curl is required but not installed"
    exit 1
fi

TARGET_URL="${1:-https://example.com}"

# Validate URL
if [[ -z "$TARGET_URL" ]] || [[ "$TARGET_URL" == "https://example.com" ]]; then
    echo "Usage: $0 <url>"
    echo "Example: $0 https://example.com"
    exit 1
fi

# Block private/internal URLs
if echo "$TARGET_URL" | grep -qiE '(localhost|127\.|10\.|172\.(1[6-9]|2[0-9]|3[01])\.|192\.168\.|0\.0\.0\.0|\[::1\])'; then
    echo "❌ Scanning internal/private URLs is not allowed for security reasons"
    exit 1
fi

echo "🔍 Checking security headers for: $TARGET_URL"
echo "═══════════════════════════════════════════════════════════════"

# Fetch headers and analyze
HEADERS=$(curl -sI --max-time 10 --connect-timeout 5 "$TARGET_URL" 2>/dev/null) || {
    echo "❌ Failed to fetch headers from $TARGET_URL"
    echo "   Check that the URL is reachable and try again."
    exit 1
}

if [ -z "$HEADERS" ]; then
    echo "❌ No headers received from $TARGET_URL"
    exit 1
fi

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