---
name: security-audit
description: Perform a comprehensive security audit of selected code or recent changes. Use when reviewing PRs, auditing new code, or analyzing security implications. Applies OWASP Top 10, CWE Top 25, and industry-standard security testing methodologies.
disable-model-invocation: false
---

# Security Audit Skill

Perform a comprehensive security audit of the selected code or recent changes. Apply a thorough security review methodology covering:

## Areas to Analyze

### Input Validation & Sanitization
- Are all inputs validated?
- Is validation applied at trust boundaries?
- Are there taint sources (user input, network data, files) reaching sensitive sinks?
- Look for: SQL injection, XSS, command injection, XXE, deserialization

### Authentication & Authorization
- How is authentication implemented?
- Are there privilege escalation risks?
- Is there proper authorization checks?
- Look for: IDOR, broken access control, privilege escalation

### Data Protection
- How is sensitive data handled?
- Are credentials/secrets properly protected?
- Is encryption used correctly?
- Look for: hardcoded secrets, weak crypto, data leaks

### Cryptographic Implementation
- Are cryptographic operations secure?
- Is randomness predictable?
- Are keys managed properly?
- Look for: custom crypto, predictable random, key leakage

### Session Management
- How are sessions managed?
- Are tokens secure?
- Is session fixation possible?
- Look for: session hijacking, token leakage

### Error Handling & Logging
- Do errors reveal sensitive info?
- Is PII being logged?
- Look for: information disclosure, verbose errors

### API Security
- Are APIs properly secured?
- Is there rate limiting?
- Are all endpoints authorized?
- Look for: mass assignment, rate limiting bypass, incomplete authorization

### Dependencies
- Are dependencies trusted?
- Are there known vulnerabilities?
- Look for: supply chain attacks, outdated components with CVEs

### MCP Tools (when available)

When MCP tools are available, enhance your analysis with:

1. **chrome_devtools** - For browser-based testing:
   - Inspect DOM for XSS vulnerabilities
   - Check for sensitive data in localStorage/sessionStorage
   - Analyze browser security settings
   - Test CORS headers interactively

2. **fetch** - For external security testing:
   - Test API endpoints for vulnerabilities
   - Check external service configurations
   - Verify security headers on external URLs

3. **sequential-thinking** - For complex vulnerability chains:
   - Chain multiple vulnerabilities together
   - Model attack scenarios
   - Analyze privilege escalation paths

4. **security-tools** - Run bundled scanners:
   - ./check-headers.sh <url> - HTTP security header analysis
   - ./scan-secrets.sh - Hardcoded secret detection
   - ./check-deps.sh - Dependency vulnerability check
   - ./check-ssrf.sh - SSRF pattern detection

## Output Format

Present findings in this structure:

```
### [SEVERITY] Finding Title

**Location:** file:line

**Issue:** Clear description

**Risk:** Impact and attack scenario

**Recommendation:** Fix approach
```

Sort findings by severity (CRITICAL > HIGH > MEDIUM > LOW > INFO).

When no issues found, briefly confirm the review covered key areas and note any strong security controls observed.