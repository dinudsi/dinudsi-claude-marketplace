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

## Usage

Run these tools directly via Bash:

```bash
bash check-headers.sh https://your-site.com
bash scan-secrets.sh
bash check-deps.sh
bash check-ssrf.sh
```

The security-reviewer agent can also invoke these tools automatically during audits.

## Adding New Tools

Add new security testing tools by creating executable scripts in this directory. Each tool should:
1. Use `set -euo pipefail` for strict error handling
2. Check for required dependencies before running
3. Accept command-line arguments where applicable
4. Output findings in a clear format with severity levels
5. Include remediation recommendations