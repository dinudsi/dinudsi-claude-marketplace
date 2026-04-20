#!/bin/bash
# check-pr-context.sh
# Checks if we're in a PR context and prepares security review environment

set -e

echo "🔍 Checking PR context..."

# Check if we're in a git repository
if ! git rev-parse --is-inside-work-tree > /dev/null 2>&1; then
    echo "Not in a git repository - skipping PR context check"
    exit 0
fi

# Check for GitHub Actions environment (common for PR workflows)
if [ -n "$GITHUB_ACTIONS" ]; then
    echo "📍 GitHub Actions environment detected"
    if [ -n "$GITHUB_BASE_REF" ]; then
        echo "📌 PR target branch: $GITHUB_BASE_REF"
        echo "📌 PR source branch: $GITHUB_HEAD_REF"
    fi
fi

# Check for GitLab CI environment
if [ -n "$GITLAB_CI" ]; then
    echo "📍 GitLab CI environment detected"
    if [ -n "$CI_MERGE_REQUEST_TARGET_BRANCH_NAME" ]; then
        echo "📌 MR target branch: $CI_MERGE_REQUEST_TARGET_BRANCH_NAME"
    fi
fi

# Check for CircleCI environment
if [ -n "$CIRCLECI" ]; then
    echo "📍 CircleCI environment detected"
fi

# Get current branch info
CURRENT_BRANCH=$(git branch --show-current 2>/dev/null || echo "unknown")
echo "📍 Current branch: $CURRENT_BRANCH"

# Check if current branch is a PR/feature branch
if [[ "$CURRENT_BRANCH" =~ ^(feature|fix|hotfix|pr|PR) ]]; then
    echo "⚠️  Feature branch detected - consider running security review"
fi

# Check for uncommitted changes
if ! git diff-index --quiet HEAD -- 2>/dev/null; then
    UNCOMMITTED=$(git diff --name-only | head -5)
    echo "📝 Uncommitted changes detected:"
    echo "$UNCOMMITTED"
fi

# Export variables for Claude Code
export CLAUDE_PR_CONTEXT=1

echo "✅ PR context check complete"
exit 0