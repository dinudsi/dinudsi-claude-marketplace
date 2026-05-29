# Contributing to Claude Security Reviewer Marketplace

Thank you for your interest in contributing to the Claude Security Reviewer Marketplace! Community contributions are what make this project a powerhouse for development-time security.

Please take a moment to review this document before submitting your pull requests.

---

## 🗺️ How to Contribute

### 1. Reporting Bugs
- Search the [Issue Tracker](https://github.com/dinudsi/claude-security-marketplace/issues) to make sure the bug hasn't already been reported.
- If it's a new issue, create a bug report using our **🐛 Bug Report Template**.
- Provide a clear code example or CLI output showing the unexpected behavior.

### 2. Suggesting Scanners or Features
- We love expanding our static analysis coverage! If you have ideas for new security checks, open an enhancement request using our **🚀 Feature Request Template**.
- Briefly explain the security risk (e.g. CWE description) and provide a proof-of-concept showing a vulnerable snippet vs. a secure snippet.

### 3. Submitting Pull Requests
- Fork the repository and create your feature branch: `git checkout -b feature/my-new-scanner`.
- Follow the shebang, hardening, and coding conventions outlined below.
- Validate your scripts using `bash -n` and run local vulnerability verification sweeps.
- Submit your pull request using our **Pull Request Template**.

---

## 🛠️ Code and Scanner Conventions

All bash-native security scanners inside `security-reviewer-plugin/tools/` must adhere to these strict requirements to ensure they run cleanly and securely on users' systems:

### 1. Robust Error Handling
Every shell script must begin with `set -euo pipefail` to ensure any command failures or piping failures abort immediately:
```bash
#!/bin/bash
set -euo pipefail
```

### 2. Zero-Dependency Checks
If your scanner requires external command utilities (like `curl`, `jq`, etc.), check for their availability early and exit gracefully with warning prompts:
```bash
if ! command -v jq &> /dev/null; then
    echo "⚠️  jq is required but not installed."
    exit 0
fi
```

### 3. Avoiding Pipefail Traps
Be extremely careful when piping commands to utilities like `grep`. In `set -o pipefail`, if `grep` finds no matches, it exits with exit code `1`, causing the entire pipeline and the script to crash. Use `|| true` on optional matching pipelines to handle empty results safely:
```bash
# Correct:
RESULTS=$(grep -rEn ... | grep -iE -- "$pattern" || true)

# Correct for general pipes:
find . ... | grep -v node_modules | sed ... || true
```

### 4. Spacing and POSIX Bracket Classes
Avoid using `\s` inside bracket expressions (like `[^"\s]`) in basic or extended regular expressions (`grep -E`), as standard grep treats `\s` inside brackets as literal `\` and `s`. Instead, use POSIX character classes for whitespace matching:
```bash
# Incorrect (truncates on literal letter 's'):
'mongodb://[^"\s]+'

# Correct (matches whitespace accurately across all grep engines):
'mongodb://[^"[:space:]]+'
```

---

## 🧪 Local Testing Workflow

Ensure all tests pass before proposing updates:

1. **Syntax Audit**:
   ```bash
   bash -n security-reviewer-plugin/tools/*.sh security-reviewer-plugin/scripts/*.sh
   ```

2. **Schema Audit**:
   Ensure all JSON schemas are well-formed and valid:
   ```bash
   jq . security-reviewer-plugin/.claude-plugin/plugin.json .claude-plugin/marketplace.json .claude/settings.json
   ```

3. **Functional Audits**:
   Verify your tool successfully identifies mock vulnerabilities inside the `examples/` directory:
   ```bash
   bash security-reviewer-plugin/tools/scan-secrets.sh
   bash security-reviewer-plugin/tools/check-sqli.sh
   bash security-reviewer-plugin/tools/check-cmd-injection.sh
   bash security-reviewer-plugin/tools/check-crypto-config.sh
   bash security-reviewer-plugin/tools/check-docker.sh
   ```

---

## 📜 Code of Conduct

Participation in this project is subject to the [Code of Conduct](CODE_OF_CONDUCT.md). By contributing, you agree to uphold our community standards of respect, empathy, and professional interaction.
