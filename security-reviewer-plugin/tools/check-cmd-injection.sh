#!/bin/bash
set -euo pipefail
# Command Injection / RCE pattern scanner
# Scans codebase for dangerous process execution and evaluation sinks accepting variable parameters

echo "🔍 Scanning for potential Command Injection & RCE patterns..."
echo "═══════════════════════════════════════════════════════════════"

CMD_PATTERNS=(
    # JavaScript / TypeScript (child_process, eval, Function sinks with interpolation/concatenation)
    'exec[[:space:]]*\([[:space:]]*["'"'"'\`].*\$\{.*}'
    'exec[[:space:]]*\([[:space:]]*"[^\"]*"[[:space:]]*\+[[:space:]]*[a-zA-Z0-9_]'
    'exec[[:space:]]*\([[:space:]]*"'"'"'[^'"'"']*"'"'"'[[:space:]]*\+[[:space:]]*[a-zA-Z0-9_]'
    'execSync[[:space:]]*\([[:space:]]*["'"'"'\`].*\$\{.*}'
    'execSync[[:space:]]*\([[:space:]]*"[^\"]*"[[:space:]]*\+[[:space:]]*[a-zA-Z0-9_]'
    'execSync[[:space:]]*\([[:space:]]*"'"'"'[^'"'"']*"'"'"'[[:space:]]*\+[[:space:]]*[a-zA-Z0-9_]'
    'spawn[[:space:]]*\([^)]*shell[[:space:]]*:[[:space:]]*true'
    'eval[[:space:]]*\([[:space:]]*[a-zA-Z0-9_`"'"'"'$]'
    'new[[:space:]]+Function[[:space:]]*\([[:space:]]*.*[a-zA-Z0-9_]'

    # Python (os.system, os.popen, subprocess with shell=True, eval, exec)
    'os\.(system|popen|spawn|exec)[[:space:]]*\([[:space:]]*f?["'"'"'\`]'
    'subprocess\.(Popen|run|call|check_output)[[:space:]]*\([^)]*shell[[:space:]]*=[[:space:]]*True'
    'eval[[:space:]]*\([[:space:]]*[a-zA-Z0-9_]'
    'exec[[:space:]]*\([[:space:]]*[a-zA-Z0-9_]'

    # PHP (system, exec, shell_exec, passthru, backticks, eval)
    '\b(system|exec|shell_exec|passthru|proc_open|popen)[[:space:]]*\([[:space:]]*"[^"\$]*\$[a-zA-Z0-9_]'
    '\b(system|exec|shell_exec|passthru|proc_open|popen)[[:space:]]*\([[:space:]]*"'"'"'[^'"'"']*"'"'"'[[:space:]]*\.[[:space:]]*\$'
    'eval[[:space:]]*\([[:space:]]*.*\$'

    # Go (exec.Command with shell shell scripts or direct variables)
    'exec\.Command[[:space:]]*\([[:space:]]*"(sh|bash|cmd|powershell)"'

    # Java (Runtime.exec or ProcessBuilder)
    'Runtime\.getRuntime\(\)\.exec[[:space:]]*\('
    'new[[:space:]]+ProcessBuilder[[:space:]]*\([[:space:]]*"(sh|bash|cmd|powershell)"'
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

for pattern in "${CMD_PATTERNS[@]}"; do
    RESULTS=$(grep_code | grep -iE -- "$pattern" | grep -vE "node_modules|\.git" || true)

    if [ -n "$RESULTS" ]; then
        FOUND=1
        echo "⚠️  Potential Command Injection/RCE sink pattern detected:"
        echo "   Pattern: $pattern"
        echo "$RESULTS" | sed 's/^/   /'
        echo ""
    fi
done

if [ $FOUND -eq 0 ]; then
    echo ""
    echo "✅ No obvious Command Injection or RCE patterns detected"
    echo "   Note: Always avoid shell interpreters and validate inputs."
fi

echo ""
echo "═══════════════════════════════════════════════════════════════"
echo "Command Injection Prevention Best Practices:"
echo "   1. NEVER pass raw user input or unvalidated variables to shell interpreters"
echo "   2. Prefer executing processes directly rather than through shell helpers (e.g. avoid shell=True)"
echo "   3. Validate all inputs against strict allowlists of characters"
echo "   4. Avoid dynamic evaluation functions like eval(), Function(), or exec()"
echo "   5. Run applications inside containerized environments with limited privileges"
