#!/bin/bash
set -euo pipefail
# Path Traversal vulnerability pattern scanner
# Scans codebase for dangerous file reading/writing/sending sinks directly processing unvalidated user inputs

echo "🔍 Scanning for potential Path Traversal patterns..."
echo "═══════════════════════════════════════════════════════════════"

TRAVERSAL_PATTERNS=(
    # JS/TS (fs read/write, Express sendFile directly interpolating/concatenating request parameters)
    'fs\.(readFile|readFileSync|writeFile|writeFileSync|createReadStream|createWriteStream)[[:space:]]*\([^)]*req\.(query|params|body)'
    'res\.sendFile\([[:space:]]*["'"'"'\`].*\$\{.*}'
    'res\.sendFile\([[:space:]]*["'"'"'].*\+[[:space:]]*[a-zA-Z0-9_]'

    # Python (file open or send_file directly processing request arguments)
    'open\([[:space:]]*[^)]*(request\.args|request\.form|request\.json|request\.files)'
    'send_file\([[:space:]]*[^)]*(request\.args|request\.form|request\.json)'

    # PHP (file_get_contents, include, require directly processing request variables)
    'file_get_contents\([[:space:]]*.*\$_GET'
    'file_get_contents\([[:space:]]*.*\$_POST'
    '\b(include|require)(_once)?[[:space:]]*\(?[[:space:]]*.*\$_GET'
    '\b(include|require)(_once)?[[:space:]]*\(?[[:space:]]*.*\$_POST'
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

for pattern in "${TRAVERSAL_PATTERNS[@]}"; do
    RESULTS=$(grep_code | grep -iE -- "$pattern" | grep -vE "node_modules|\.git" || true)

    if [ -n "$RESULTS" ]; then
        FOUND=1
        echo "⚠️  Potential Path Traversal pattern detected:"
        echo "   Pattern: $pattern"
        echo "$RESULTS" | sed 's/^/   /'
        echo ""
    fi
done

if [ $FOUND -eq 0 ]; then
    echo ""
    echo "✅ No obvious Path Traversal patterns detected"
    echo "   Note: Always resolve paths to absolute paths and validate against base directories."
fi

echo "═══════════════════════════════════════════════════════════════"
echo "Path Traversal Prevention Best Practices:"
echo "   1. NEVER pass raw user-controlled paths or filenames directly to filesystem APIs"
echo "   2. Sanitize filenames to keep only alphanumeric characters and safe extensions (e.g. basename)"
echo "   3. Resolve the path to an absolute path (e.g. path.resolve) and verify it starts with a trusted base directory"
echo "   4. Maintain an allowlist of permitted files or use mapped identifiers (e.g. file IDs in a database)"
echo "   5. Run application containers inside a chroot or limited jail with strict read-only permissions"
