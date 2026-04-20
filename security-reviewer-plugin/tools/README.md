# Security Testing Tools

Custom security testing tools bundled with the security-reviewer plugin.

## Available Tools

### check-headers.sh
Analyzes HTTP security headers of a target URL.

```bash
./check-headers.sh https://example.com
```

Checks for:
- Strict-Transport-Security (HSTS)
- Content-Security-Policy (CSP)
- X-Frame-Options
- X-Content-Type-Options
- And more...

### scan-secrets.sh
Scans code for hardcoded secrets, API keys, and credentials.

```bash
./scan-secrets.sh
```

Detects patterns for:
- API keys and tokens (AWS, GitHub, Slack, Stripe, etc.)
- Private keys (SSH, RSA, EC)
- Database connection strings
- JWT tokens
- Hardcoded passwords

### check-deps.sh
Checks dependencies for known vulnerabilities.

```bash
./check-deps.sh
```

Supports:
- NPM (npm audit)
- Python (pip-audit)
- Go (govulncheck)
- Rust (cargo audit)

### check-ssrf.sh
Scans for potential Server-Side Request Forgery patterns.

```bash
./check-ssrf.sh
```

Detects:
- Fetch/request patterns with user input
- URL construction from user input
- File operations that accept URLs
- Missing URL validation patterns

## Usage via MCP

These tools are accessible through the security-tools MCP server when the plugin is enabled. The MCP server uses the filesystem server to provide access to these scripts.

## Adding New Tools

Add new security testing tools by creating executable scripts in this directory. Each tool should:
1. Be executable (`chmod +x`)
2. Accept command-line arguments
3. Output findings in a clear format
4. Include remediation recommendations