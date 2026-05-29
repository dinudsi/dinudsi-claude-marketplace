# Security Testing Tools

Custom security testing tools bundled with the security-reviewer plugin.

## Available Tools

### check-headers.sh
Analyzes HTTP security headers of a target URL.

```bash
bash check-headers.sh https://example.com
```

Checks for:
- Strict-Transport-Security (HSTS)
- Content-Security-Policy (CSP)
- X-Frame-Options
- X-Content-Type-Options
- Referrer-Policy
- Permissions-Policy
- Cross-Origin policies

### scan-secrets.sh
Scans code for hardcoded secrets, API keys, and credentials.

```bash
bash scan-secrets.sh
```

Detects patterns for:
- API keys and tokens (AWS, GitHub, Slack, Stripe, JWT, etc.)
- Private keys (SSH, RSA, EC, DSA)
- Database connection strings (MongoDB, MySQL, PostgreSQL, Redis)
- Hardcoded passwords and credentials

### check-deps.sh
Checks dependencies for known vulnerabilities.

```bash
bash check-deps.sh
```

Supports:
- NPM (npm audit, npm outdated)
- Python (pip-audit, safety check)
- Go (govulncheck)
- Rust (cargo-audit)

### check-ssrf.sh
Scans for potential Server-Side Request Forgery patterns.

```bash
bash check-ssrf.sh
```

Detects:
- Fetch/request patterns with user input
- URL construction from user-controlled parameters
- File operations that accept URLs
- Missing URL validation patterns

### check-sqli.sh
Scans codebase for dangerous raw SQL query constructions.

```bash
bash check-sqli.sh
```

Detects:
- String concatenation inside raw SQL queries
- String formatting/f-strings inside SQL expressions
- Template literal variable interpolation inside SQL queries
- Supports JS/TS, Python, PHP, Java, Go, Ruby

### check-cmd-injection.sh
Scans codebase for OS command execution and dynamic evaluation sinks.

```bash
bash check-cmd-injection.sh
```

Detects:
- Unsanitized inputs passing to `exec`, `execSync`, `spawn`, `os.system`, `subprocess` (shell=True)
- Dangerous evaluation functions (`eval()`, `new Function()`, Python `exec()`)
- Insecure process spawn executions across JS/TS, Python, PHP, Java, Go

### check-crypto-config.sh
Scans for weak hashing algorithms, insecure random, permissive CORS, and info leaks.

```bash
bash check-crypto-config.sh
```

Detects:
- Weak hashes (MD5, SHA-1) in secure contexts
- Predictable pseudorandom generators (`Math.random()`)
- Insecure CORS origins allowing wildcards (`Access-Control-Allow-Origin: *`)
- Client-side verbose error stack traces or raw environment variable leaks

### check-docker.sh
Container security and Infrastructure as Code (IaC) scanner.

```bash
bash check-docker.sh
```

Detects:
- **Dockerfile**: Missing `USER` declaration (root execution), insecure `latest` tag, environment secret leaks, copying `.env`, uncleaned package caches.
- **Docker Compose**: Host Docker socket mount (`docker.sock`), privileged container mode, hardcoded environment credentials.

### check-xss.sh
Scans codebase for potential Cross-Site Scripting (XSS) patterns.

```bash
bash check-xss.sh
```

Detects:
- Raw template string HTML rendering with variable interpolation
- Dangerous client-side assignments (`innerHTML`, `dangerouslySetInnerHTML`, `document.write()`)
- Raw echoed inputs (`echo`, `print`) processing request variables in PHP

### check-path-traversal.sh
Scans codebase for potential Path Traversal/Directory Traversal patterns.

```bash
bash check-path-traversal.sh
```

Detects:
- Unsanitized user inputs passing directly to file system read/write methods (`fs.readFile`)
- Express `res.sendFile()` calls directly interpolating route variables
- Direct opens (`open()`, `send_file()`) of request parameters in Python/Flask

### check-auth-bypass.sh
Scans codebase for Authentication and Authorization vulnerabilities.

```bash
bash check-auth-bypass.sh
```

Detects:
- JWT "none" algorithm cryptographic signature bypass configuration
- Unverified raw JWT decoding (`jwt.decode()`) instead of cryptographic checks (`jwt.verify()`)
- Parameterized route definitions defined with handlers but missing middleware chains

### check-deserialization.sh
Scans codebase for Unsafe Deserialization and XML External Entity (XXE) vulnerabilities.

```bash
bash check-deserialization.sh
```

Detects:
- Unsafe object deserializers (JS `serialize.unserialize()`, Python `pickle.loads()`, PHP `unserialize()`)
- Insecure YAML parser configurations loading without SafeLoader defaults
- Insecure XML entity loader resolve configurations enabling external entity resolution

## Usage

Run these tools directly via Bash inside the target repository:

```bash
bash security-reviewer-plugin/tools/check-headers.sh https://your-site.com
bash security-reviewer-plugin/tools/scan-secrets.sh
bash security-reviewer-plugin/tools/check-deps.sh
bash security-reviewer-plugin/tools/check-ssrf.sh
bash security-reviewer-plugin/tools/check-sqli.sh
bash security-reviewer-plugin/tools/check-cmd-injection.sh
bash security-reviewer-plugin/tools/check-crypto-config.sh
bash security-reviewer-plugin/tools/check-docker.sh
bash security-reviewer-plugin/tools/check-xss.sh
bash security-reviewer-plugin/tools/check-path-traversal.sh
bash security-reviewer-plugin/tools/check-auth-bypass.sh
bash security-reviewer-plugin/tools/check-deserialization.sh
```

The security-reviewer agent can also invoke these tools automatically during audits.

## Adding New Tools

Add new security testing tools by creating executable scripts in this directory. Each tool should:
1. Use `set -euo pipefail` for strict error handling
2. Check for required dependencies before running
3. Accept command-line arguments where applicable
4. Output findings in a clear format with severity levels
5. Include remediation recommendations