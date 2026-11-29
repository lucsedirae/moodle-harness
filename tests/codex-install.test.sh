#!/usr/bin/env bash
# Codex installer contract: install only harness files, retain a changed document
# as a backup, and never create or alter Codex's configuration file.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="${1:-$(cd "$HERE/.." && pwd)}"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/moodle-harness-codex-install-XXXX")"
trap 'rm -rf "$TMP"' EXIT
HOME_DIR="$TMP/home"
CODEX_DIR="$TMP/codex"
DOCS=(AGENTS.md moodle-guidelines.md moodle-coding-style.md moodle-tips.md moodle-quickref.md moodleapp-instructions.md)
SKILLS=(i-have-adhd moodle-ai-setup moodle-ci moodle-docs moodle-guidelines moodle-install moodle-pluginskel moodle-upgrade-audit moodle-upgrade-rehearsal moodle-web set-moodle-harness)
failures=0

check() {
    if "$@"; then
        echo "PASS $*"
    else
        echo "FAIL $*"
        failures=$((failures + 1))
    fi
}

mkdir -p "$CODEX_DIR"
printf 'user version\n' > "$CODEX_DIR/moodle-guidelines.md"
HOME="$HOME_DIR" CODEX_HOME="$CODEX_DIR" bash "$REPO/install.sh" > "$TMP/install.out"

for document in "${DOCS[@]}"; do
    check test -f "$CODEX_DIR/$document"
done
for skill in "${SKILLS[@]}"; do
    check test -f "$CODEX_DIR/skills/$skill/SKILL.md"
done
check cmp -s <(printf 'user version\n') "$CODEX_DIR/moodle-guidelines.md.bak"
check test ! -e "$CODEX_DIR/config.toml"
check grep -Fq "installed into $CODEX_DIR" "$TMP/install.out"
check test ! -d "$HOME_DIR/.claude"

if [ "$failures" -eq 0 ]; then
    echo 'all Codex installer cases pass'
else
    echo "$failures FAILURES"
fi
exit "$failures"
