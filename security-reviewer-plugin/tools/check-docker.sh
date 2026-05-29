#!/bin/bash
set -euo pipefail
# Docker & IaC configuration security scanner
# Scans Dockerfiles and Docker Compose manifests for security misconfigurations and container hazards

echo "🔍 Scanning Dockerfiles and Docker Compose configurations..."
echo "═══════════════════════════════════════════════════════════════"

FOUND=0

# 1. Scan Dockerfiles
DOCKERFILES=$(find . -maxdepth 4 -type f \( -iname "Dockerfile" -o -name "Dockerfile.*" -o -name "*.dockerfile" \) 2>/dev/null | grep -vE "node_modules|\.git" || true)

if [ -n "$DOCKERFILES" ]; then
    echo "📋 Analyzing Dockerfiles:"
    echo ""
    for f in $DOCKERFILES; do
        echo "   Analyzing: $f"
        
        # Check for missing USER instruction (runs as root by default)
        if ! grep -qEi "^USER[[:space:]]+" "$f"; then
            FOUND=1
            echo "      ⚠️  HIGH: Missing USER instruction. Container will run as root by default."
        fi

        # Check for insecure latest tags
        LATEST_MATCHES=$(grep -nEi "^FROM[[:space:]]+[a-zA-Z0-9_-]+:[[:space:]]*latest" "$f" || true)
        if [ -n "$LATEST_MATCHES" ]; then
            FOUND=1
            echo "      ⚠️  MEDIUM: Insecure 'latest' base image tag used:"
            echo "$LATEST_MATCHES" | sed 's/^/         /'
        fi

        # Check for un-tagged base images (implicitly latest)
        UNTAGGED_MATCHES=$(grep -nEi "^FROM[[:space:]]+[a-zA-Z0-9_.-]+[[:space:]]*$" "$f" || true)
        if [ -n "$UNTAGGED_MATCHES" ]; then
            FOUND=1
            echo "      ⚠️  MEDIUM: Base image does not specify a version tag (implicitly 'latest'):"
            echo "$UNTAGGED_MATCHES" | sed 's/^/         /'
        fi

        # Check for hardcoded credentials/secrets in ENV
        ENV_SECRET_MATCHES=$(grep -nEi "^ENV[[:space:]]+[a-zA-Z0-9_-]*(key|secret|password|token)[[:space:]]*=" "$f" || true)
        if [ -n "$ENV_SECRET_MATCHES" ]; then
            FOUND=1
            echo "      ⚠️  HIGH: Potential hardcoded secret in ENV definition:"
            echo "$ENV_SECRET_MATCHES" | sed 's/^/         /'
        fi

        # Check for copying of secrets/.env files
        ENV_COPY_MATCHES=$(grep -nEi "^COPY[[:space:]]+[^[:space:]]*\.env" "$f" || true)
        if [ -n "$ENV_COPY_MATCHES" ]; then
            FOUND=1
            echo "      ⚠️  HIGH: Potential copying of sensitive .env file:"
            echo "$ENV_COPY_MATCHES" | sed 's/^/         /'
        fi

        # Check for unsafe apt/apk/npm commands (missing cleanups/no-cache)
        UNSAFE_APT=$(grep -nEi "apt-get[[:space:]]+install" "$f" | grep -v "rm -rf /var/lib/apt/lists" || true)
        if [ -n "$UNSAFE_APT" ]; then
            FOUND=1
            echo "      ⚠️  LOW: apt-get install does not clean up lists cache (increases image size and package vulnerability footprint):"
            echo "$UNSAFE_APT" | sed 's/^/         /'
        fi
        
        echo ""
    done
fi

# 2. Scan Docker Compose files
COMPOSE_FILES=$(find . -maxdepth 4 -type f \( -iname "docker-compose.yml" -o -iname "docker-compose.yaml" -o -iname "compose.yml" -o -iname "compose.yaml" \) 2>/dev/null | grep -vE "node_modules|\.git" || true)

if [ -n "$COMPOSE_FILES" ]; then
    echo "📋 Analyzing Docker Compose configs:"
    echo ""
    for f in $COMPOSE_FILES; do
        echo "   Analyzing: $f"

        # Check for Docker socket mount (container escape hazard)
        SOCK_MATCHES=$(grep -nEi "docker\.sock" "$f" || true)
        if [ -n "$SOCK_MATCHES" ]; then
            FOUND=1
            echo "      ⚠️  CRITICAL: Mounts host docker.sock. Allows complete host compromise!"
            echo "$SOCK_MATCHES" | sed 's/^/         /'
        fi

        # Check for privileged mode containers (severe isolation bypass)
        PRIV_MATCHES=$(grep -nEi "privileged[[:space:]]*:[[:space:]]*true" "$f" || true)
        if [ -n "$PRIV_MATCHES" ]; then
            FOUND=1
            echo "      ⚠️  CRITICAL: Privileged container enabled. Bypasses namespace/cgroup isolation!"
            echo "$PRIV_MATCHES" | sed 's/^/         /'
        fi

        # Check for environment secrets
        COMP_SECRETS=$(grep -nEi "[[:space:]_-]*(key|secret|password|token)[a-zA-Z0-9_-]*[[:space:]]*[=:]" "$f" | grep -vEi "docker\.sock|volumes|image" || true)
        if [ -n "$COMP_SECRETS" ]; then
            FOUND=1
            echo "      ⚠️  HIGH: Potential hardcoded secret in compose configuration:"
            echo "$COMP_SECRETS" | sed 's/^/         /'
        fi
        
        echo ""
    done
fi

if [ $FOUND -eq 0 ]; then
    echo ""
    echo "✅ No obvious container/IaC security issues detected"
    echo "   Note: Ensure your base images are kept updated and scan with trivy/grype."
fi

echo "═══════════════════════════════════════════════════════════════"
echo "Container Security Best Practices:"
echo "   1. NEVER run container applications as root (define 'USER nonroot')"
echo "   2. Use specific, pinned version tags for base images (avoid 'latest')"
echo "   3. NEVER mount the host '/var/run/docker.sock' in untrusted containers"
echo "   4. Never enable privileged mode ('privileged: true') unless absolutely necessary"
echo "   5. Exclude sensitive env files (.env) from builds using a '.dockerignore' file"
echo "   6. Clean up package lists or caches in Dockerfile commands (e.g. 'apt-get clean && rm -rf /var/lib/apt/lists/*')"
