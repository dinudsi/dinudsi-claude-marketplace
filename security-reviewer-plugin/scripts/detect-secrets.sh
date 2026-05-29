#!/bin/bash
# detect-secrets.sh
# Detects potential secrets in command output and files being written/edited

set -euo pipefail

# Check for jq dependency
if ! command -v jq &> /dev/null; then
    echo "⚠️  jq is required for secret detection but not installed"
    echo "   Install: brew install jq (macOS) or apt-get install jq (Linux)"
    exit 0
fi

# Read input from stdin (Claude Code passes hook data as JSON)
INPUT=$(cat)

# Extract file path if available
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty' 2>/dev/null || echo "")

# Check if this is a Write or Edit operation
TOOL_NAME=$(echo "$INPUT" | jq -r '.tool_name // empty' 2>/dev/null || echo "")

if [ "$TOOL_NAME" = "Write" ] || [ "$TOOL_NAME" = "Edit" ]; then
    if [ -n "$FILE_PATH" ] && [ -f "$FILE_PATH" ]; then
        echo "🔍 Scanning $FILE_PATH for potential secrets..."

        # Check for common secret patterns
        SECRET_PATTERNS=(
            "password\s*=\s*['\"][^'\"]+['\"]"
            "api[_-]?key\s*=\s*['\"][^'\"]+['\"]"
            "secret\s*=\s*['\"][^'\"]+['\"]"
            "token\s*=\s*['\"][^'\"]+['\"]"
            "private[_-]?key\s*=\s*['\"][^'\"]+['\"]"
            "aws[_-]?access[_-]?key"
            "bearer\s+[A-Za-z0-9\-_]+\.[A-Za-z0-9\-_]+\.[A-Za-z0-9\-_]+"
            "ghp_[A-Za-z0-9]{36}"
            "AKIA[0-9A-Z]{16}"
            "sk-[A-Za-z0-9]{48}"
        )

        for pattern in "${SECRET_PATTERNS[@]}"; do
            if grep -rqE "$pattern" "$FILE_PATH" 2>/dev/null; then
                echo "⚠️  WARNING: Potential secret detected matching pattern: $pattern"
                echo "   File: $FILE_PATH"
                echo "   Consider using environment variables or secrets management instead of hardcoding."
            fi
        done
    fi
fi

exit 0