## Description

Please include a summary of the changes and the related issue/feature. Please also include relevant motivation and context.

Fixes # (issue number)

## Type of Change

Please delete options that are not relevant:

- [ ] Bug fix (non-breaking change which fixes an issue)
- [ ] New feature (non-breaking change which adds a new security scanner or tool)
- [ ] Breaking change (fix or feature that would cause existing functionality to change)
- [ ] Documentation update (README, tools manual)

## Checklist

- [ ] My code follows the code style and shebang guidelines of this project
- [ ] I have hardened my shell scripts with `set -euo pipefail`
- [ ] I have tested all scripts using `bash -n` to ensure syntax is valid
- [ ] I have verified the changes locally against mock/vulnerable code examples
- [ ] I have updated the documentation accordingly (README.md, tools manuals)
- [ ] My changes generate no new warnings or validation errors

## Test Plan / Proof of Concept

Please paste CLI command outputs or screenshots showing that your scanners or updates work correctly and produce valid findings:

```bash
# Example verification command run
bash security-reviewer-plugin/tools/...
```
