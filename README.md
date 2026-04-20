# Claude Security Reviewer Marketplace

A plugin marketplace featuring a powerful security review agent for automated PR screening and vulnerability assessment.

## Features

### Security Reviewer Agent
A world-class security researcher and penetration tester with:
- **15+ years of experience** in breaking systems and finding vulnerabilities
- **200+ CVEs** discovered across major platforms
- **Bug bounty winner** at Google, Microsoft, Apple, and Facebook
- **Conference presenter** at DEF CON, Black Hat, and OWASP

The agent applies:
- OWASP Top 10 analysis
- CWE Top 25 vulnerability detection
- Authentication bypass testing
- Injection attack analysis (SQL, XSS, command injection)
- Supply chain security review

### Automated Triggers
- **PR Detection**: Automatically triggers security review when you mention PR or pull request
- **Secret Detection**: Scans code for hardcoded secrets, API keys, and credentials
- **Session Summary**: Generates security-relevant activity summary at session end

### Skills & Commands
- `/security-reviewer:security-audit` - Comprehensive security audit
- `/security-reviewer:security-scan` - Quick scan on recent changes

## Installation

### Add the Marketplace

```bash
/plugin marketplace add ./claude-security-marketplace
```

Or from GitHub:
```bash
/plugin marketplace add dinudsi/claude-security-marketplace
```

### Install the Plugin

```bash
/plugin install security-reviewer@claude-security-marketplace"
```

### For Team Projects

Add to `.claude/settings.json`:
```json
{
  "extraKnownMarketplaces": {
    "claude-security-marketplace": {
      "source": {
        "source": "github",
        "repo": "dinudsi/claude-security-marketplace"
      }
    }
  },
  "enabledPlugins": {
    "security-reviewer@claude-security-marketplace": true
  }
}
```

## Usage

### Automatic Security Review

When working on a PR, simply mention it:
> "Can you review this PR for security issues?"

The agent will automatically:
1. Identify changed files
2. Analyze new dependencies
3. Check for vulnerabilities
4. Report findings with severity ratings

### Manual Commands

```bash
# Comprehensive audit
/security-reviewer:security-audit

# Quick scan
/security-reviewer:security-scan
```

### Agent Invocation

```bash
/agents
# Select security-reviewer
```

## Project Structure

```
claude-plugins-marketplace/
├── .claude-plugin/
│   └── marketplace.json          # Marketplace catalog
├── security-reviewer-plugin/
│   ├── .claude-plugin/
│   │   └── plugin.json           # Plugin manifest
│   ├── agents/
│   │   └── security-reviewer.md  # Pentester agent
│   ├── skills/
│   │   └── security-audit/
│   │       └── SKILL.md          # Audit skill
│   ├── commands/
│   │   └── security-scan.md      # Quick scan command
│   ├── hooks/
│   │   └── hooks.json            # Hook configurations
│   └── scripts/
│       ├── check-pr-context.sh   # PR detection
│       ├── detect-secrets.sh     # Secret scanning
│       └── generate-summary.sh   # Session summary
```

## Hook Events

| Event | Trigger |
|-------|---------|
| `SessionStart` | Detects CI environment and PR context |
| `UserPromptSubmit` | Triggers when user mentions PR/pull request |
| `PostToolUse` | Scans Write/Edit operations for secrets |
| `Stop` | Generates security summary |

## CI/CD Integration

See `.github/workflows/security-review.yml` for GitHub Actions integration.

Set `ANTHROPIC_API_KEY` secret and the workflow will automatically:
1. Run on PR open/sync
2. Execute security audit
3. Post results to PR

### Update Version

1. Bump version in `security-reviewer-plugin/.claude-plugin/plugin.json`
2. Update `marketplace.json` if needed
3. Tag and release

## Security Findings Format

```
### [CRITICAL] Finding Title

**Location:** file:line

**Issue:** Clear description of vulnerability

**Impact:** Real-world attack scenario

**Recommendation:** Specific fix with code examples
```

## Severity Levels

| Level | Description |
|-------|-------------|
| CRITICAL | RCE, auth bypass, data breach potential |
| HIGH | SQL injection, IDOR, privilege escalation |
| MEDIUM | XSS, CSRF, weak crypto |
| LOW | Information disclosure, missing headers |
| INFO | Best practice improvements |

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make changes
4. Test with `claude plugin validate`
5. Submit PR

## License

MIT License - See LICENSE file

## Resources

- [Claude Code Plugins Documentation](https://code.claude.com/docs/en/plugins)
- [Plugin Marketplace Guide](https://code.claude.com/docs/en/plugin-marketplaces)
- [OWASP Top 10](https://owasp.org/Top10/)
- [CWE Top 25](https://cwe.mitre.org/top25/)
