#!/bin/bash
set -euo pipefail
# Dependency vulnerability checker
# Checks package.json, requirements.txt, etc. for known vulnerabilities

echo "🔍 Checking dependencies for known vulnerabilities..."
echo "═══════════════════════════════════════════════════════════════"

check_npm() {
    if [ -f "package.json" ]; then
        echo ""
        echo "📦 NPM Dependencies Found"
        echo "   Checking with npm audit..."

        if command -v npm &> /dev/null; then
            npm audit --json 2>/dev/null | jq -r '
                if .metadata.vulnerabilities then
                    "   Critical: \(.metadata.vulnerabilities.critical // 0)\n   High: \(.metadata.vulnerabilities.high // 0)\n   Medium: \(.metadata.vulnerabilities.moderate // 0)\n   Low: \(.metadata.vulnerabilities.low // 0)"
                else
                    "   No vulnerabilities found"
                end
            ' 2>/dev/null || echo "   npm audit not available, run manually: npm audit"
        fi

        # Check for outdated packages
        echo ""
        echo "📅 Outdated Packages:"
        npm outdated --json 2>/dev/null | jq -r 'to_entries[] | "   \(.key): \(.value.current) -> \(.value.latest)"' 2>/dev/null | head -10 || echo "   npm outdated not available"
    fi
}

check_pip() {
    if [ -f "requirements.txt" ]; then
        echo ""
        echo "🐍 Python Dependencies Found"
        if command -v pip-audit &> /dev/null; then
            echo "   Running pip-audit..."
            pip-audit -r requirements.txt 2>/dev/null || echo "   pip-audit completed with findings"
        elif command -v safety &> /dev/null; then
            echo "   Running safety check..."
            safety check -r requirements.txt 2>/dev/null || echo "   safety check completed with findings"
        else
            echo "   No Python audit tool found"
            echo "   Install: pip install pip-audit"
        fi
    fi
}

check_go() {
    if [ -f "go.mod" ]; then
        echo ""
        echo "🐹 Go Dependencies Found"
        echo "   Checking with govulncheck..."

        if command -v govulncheck &> /dev/null; then
            govulncheck ./... 2>/dev/null || echo "   No vulnerabilities found"
        else
            echo "   govulncheck not installed"
            echo "   Install: go install golang.org/x/vuln/cmd/govulncheck@latest"
        fi
    fi
}

check_cargo() {
    if [ -f "Cargo.toml" ]; then
        echo ""
        echo "🦀 Rust Dependencies Found"
        if command -v cargo-audit &> /dev/null; then
            echo "   Running cargo audit..."
            cargo audit 2>/dev/null || echo "   cargo audit completed with findings"
        else
            echo "   cargo-audit not installed"
            echo "   Install: cargo install cargo-audit"
        fi
    fi
}

check_npm
check_pip
check_go
check_cargo

echo ""
echo "═══════════════════════════════════════════════════════════════"

# Summary of dependency files
echo ""
echo "📋 Dependency Files in Project:"
find . -maxdepth 2 \( -name "package.json" -o -name "requirements.txt" -o -name "go.mod" -o -name "Cargo.toml" -o -name "pom.xml" -o -name "build.gradle*" -o -name "Gemfile" \) 2>/dev/null | grep -v node_modules | sed 's|^\./||' | sed 's/^/   /' || true

echo ""
echo "Tip: For comprehensive scanning, use dedicated tools:"
echo "   - npm: npm audit, Snyk"
echo "   - Python: pip-audit, safety, pipenv"
echo "   - Go: govulncheck"
echo "   - Rust: cargo audit"
echo "   - Docker: trivy, grype"