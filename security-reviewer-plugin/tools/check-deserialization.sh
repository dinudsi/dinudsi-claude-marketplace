#!/bin/bash
set -euo pipefail
# Unsafe Deserialization & XXE vulnerability pattern scanner
# Scans codebase for dangerous object deserialization sinks and insecure XML entity loaders

echo "🔍 Scanning for potential Deserialization & XXE patterns..."
echo "═══════════════════════════════════════════════════════════════"

DESERIAL_PATTERNS=(
    # JS/TS (node-serialize unserialize or serialize-to-js)
    'serialize\.unserialize\('
    'serialize-to-js'

    # Python (pickle load, jsonpickle decode, unsafe yaml load)
    'pickle\.loads?\([[:space:]]*'
    'jsonpickle\.decode\([[:space:]]*'
    'yaml\.load\([[:space:]]*[^,)]*\)'

    # PHP (unserialize, insecure XML entity load)
    '\bunserialize\([[:space:]]*'
    'libxml_disable_entity_loader[[:space:]]*\([[:space:]]*false'
    'LIBXML_NOENT'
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

for pattern in "${DESERIAL_PATTERNS[@]}"; do
    RESULTS=$(grep_code | grep -iE -- "$pattern" | grep -vE "node_modules|\.git" || true)

    if [ -n "$RESULTS" ]; then
        FOUND=1
        echo "⚠️  Potential Deserialization or XXE hazard detected:"
        echo "   Pattern: $pattern"
        echo "$RESULTS" | sed 's/^/   /'
        echo ""
    fi
done

if [ $FOUND -eq 0 ]; then
    echo ""
    echo "✅ No obvious Unsafe Deserialization or XXE patterns detected"
    echo "   Note: Always parse data using safe structures (JSON, SafeLoader) and disable external entities in XML."
fi

echo "═══════════════════════════════════════════════════════════════"
echo "Deserialization & XXE Prevention Best Practices:"
echo "   1. NEVER deserialize untrusted user-controlled input using unsafe engines like Python pickle or PHP unserialize"
echo "   2. Use safer, standardized data formats like JSON (JSON.parse, json.loads) that do not support arbitrary code execution"
echo "   3. Always specify yaml.safe_load() or yaml.load(..., Loader=yaml.SafeLoader) when parsing YAML files"
echo "   4. Disable XML external entity resolution (XXE) and external DTDs in all XML parsers"
echo "   5. Avoid using the LIBXML_NOENT flag in PHP DOMDocument or XMLReader when processing user XML inputs"
