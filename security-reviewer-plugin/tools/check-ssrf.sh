#!/bin/bash
set -euo pipefail
# SSRF vulnerability pattern scanner
# Looks for Server-Side Request Forging patterns in code

echo "🔍 Scanning for potential SSRF vulnerability patterns..."
echo "══════════════════════════════════════════════════════════════="

SSRF_PATTERNS=(
    # Fetch/Request libraries that might accept user input
    'fetch\s*\(\s*.*\$\{'
    'fetch\s*\(\s*req\.'
    'request\s*\(\s*.*url'
    'axios\s*\(\s*.*url'
    'urllib\.request'
    'requests\.get\s*\('
    'requests\.post\s*\('
    'httplib2\.Http\s*\(\)'
    'urlfetch\s*\('
    'curl_exec\s*\('

    # URL parsing without validation
    'urlparse\s*\(\s*user'
    'new\s+URL\s*\(\s*user'
    'new\s+URI\s*\(\s*user'

    # File operations that might accept URLs
    'file_get_contents\s*\(\s*http'
    'file_get_contents\s*\(\s*ftp'
    'readfile\s*\(\s*http'

    # Template URL construction
    "format\\s*\\(\\s*[\"'].*%s.*[\"'].*url"
    "f[\"'].*http.*%s"

    # Known SSRF sink functions
    ' urllib\.request'
    ' urllib3'
    ' superagent'
    ' got\s*\('
    ' node-fetch'
    ' needle\s*\('
    ' PHP Guzzle'
    ' Requests::get'
    ' HttpClient'
    ' WebClient'
    ' HttpURLConnection'
)

VULNERABLE_PATTERNS=(
    # Direct user input to URL
    'req\.query\.url'
    'req\.params\.url'
    'req\.body\.url'
    'req\.headers\.referer'
    'req\.headers\[."origin"\]'
    '\$\_GET\["url"\]'
    '\$\_POST\["url"\]'
    '\$\_REQUEST\["url"\]'
    'request\.args\.url'
    'request\.json\[."url"\]'
    'params\.get\("url"\)'
)

echo ""
echo "📋 Patterns that could introduce SSRF:"
echo ""

FOUND=0

# Helper function to grep across common code file types
grep_code() {
    grep -rEn \
        --include="*.js" --include="*.ts" --include="*.py" \
        --include="*.java" --include="*.go" --include="*.rb" \
        --include="*.php" --include="*.cs" --include="*.kt" \
        --include="*.swift" \
        "$@"
}

for pattern in "${SSRF_PATTERNS[@]}"; do
    RESULTS=$(grep_code . 2>/dev/null | grep -iE "$pattern" | grep -v node_modules | head -5 || true)
    if [ -n "$RESULTS" ]; then
        FOUND=1
        echo "⚠️  Pattern: $pattern"
        echo "$RESULTS" | sed 's/^/   /'
        echo ""
    fi
done

echo ""
echo "📋 Direct user input to URL sinks:"
echo ""

for pattern in "${VULNERABLE_PATTERNS[@]}"; do
    RESULTS=$(grep_code . 2>/dev/null | grep -iE "$pattern" | grep -v node_modules | head -3 || true)
    if [ -n "$RESULTS" ]; then
        FOUND=1
        echo "⚠️  Potentially vulnerable: $pattern"
        echo "$RESULTS" | sed 's/^/   /'
        echo ""
    fi
done

if [ $FOUND -eq 0 ]; then
    echo ""
    echo "✅ No obvious SSRF patterns detected"
    echo "   Note: This is a basic pattern match. Manual review recommended."
fi

echo ""
echo "═══════════════════════════════════════════════════════════════"
echo ""
echo "SSRF Prevention Best Practices:"
echo "   1. Validate and sanitize all URLs"
echo "   2. Use allowlists for domains/IPs"
echo "   3. Disable HTTP redirections to internal services"
echo "   4. Timeout external requests"
echo "   5. Use built-in URL parsing validation"
echo "   6. Block private IP ranges (127.0.0.0/8, 10.0.0.0/8, 192.168.0.0/16)"
echo "   7. Use DNS resolution to verify the final hostname"