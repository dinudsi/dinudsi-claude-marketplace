---
name: security-scan
description: Run a quick security scan on recent changes. Use when requested for a rapid security check on modified files.
---

# Quick Security Scan

Run a rapid security assessment on recently modified files:

1. First, identify recently changed files (handles repos with few commits):
   ```bash
   COMMIT_COUNT=$(git rev-list --count HEAD 2>/dev/null || echo "0")
   LOOKBACK=$(( COMMIT_COUNT < 5 ? COMMIT_COUNT : 5 ))
   if [ "$LOOKBACK" -gt 0 ]; then
     git diff --name-only HEAD~${LOOKBACK}
   else
     git ls-files
   fi
   ```

2. For each changed file, perform targeted analysis:
   - Check for hardcoded secrets: passwords, API keys, tokens, private keys
   - Check for SQL/NoSQL injection vectors
   - Check for command injection risks
   - Check for authentication/authorization patterns
   - Check for XSS vectors in frontend code
   - Check for insecure deserialization
   - Check for SSRF risks in URL handling
   - Check for path traversal vulnerabilities
   - Check for improper CORS configuration

3. Use grep patterns to identify common vulnerable patterns:
   - `password`, `secret`, `token`, `api_key`, `private_key` in code
   - `eval(`, `exec(`, `system(`, `child_process` with string concatenation
   - `innerHTML`, `dangerouslySetInnerHTML` without sanitization
   - SQL queries with template string concatenation
   - `crypto.randomBytes()` without proper error handling
   - Missing authorization decorators/checks

4. Present findings concisely with severity ratings.

5. If no critical issues found, state "Quick scan complete - no critical vulnerabilities detected in recent changes."