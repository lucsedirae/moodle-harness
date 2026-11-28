#!/usr/bin/env bash
# Installed harness content must not require Claude-specific paths or hooks.
set -euo pipefail

REPO="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
PATTERN='(\.claude|CLAUDE\.md|SessionStart|PreToolUse)'
hits="$(cd "$REPO" && git ls-files -z | tr '\0' '\n' | grep -vE '^(docs/superpowers/|skills/[^/]+/tests/|tests/)' | while IFS= read -r file; do test -f "$file" && grep -nEI "$PATTERN" "$file" && true; done || true)"

if [ -n "$hits" ]; then
    echo 'FAIL Claude-specific references:'
    echo "$hits"
    exit 1
fi
echo 'PASS no Claude-specific references'
