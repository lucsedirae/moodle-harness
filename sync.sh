#!/usr/bin/env bash
# Update this repo copy from the live Codex harness. One-way export;
# review the diff and commit manually.
set -euo pipefail

SRC="${CODEX_HOME:-$HOME/.codex}"
DEST="$(cd "$(dirname "$0")" && pwd)"
SKILLS=(i-have-adhd moodle-ai-setup moodle-ci moodle-docs moodle-guidelines moodle-install moodle-pluginskel moodle-upgrade-audit moodle-upgrade-rehearsal moodle-web set-moodle-harness)
DOCS=(AGENTS.md moodle-guidelines.md moodle-coding-style.md moodle-tips.md moodle-quickref.md moodleapp-instructions.md)

mkdir -p "$DEST/skills"
for s in "${SKILLS[@]}"; do
    [ -d "$SRC/skills/$s" ] || { echo "missing installed skill: $SRC/skills/$s" >&2; exit 1; }
    cp -pr "$SRC/skills/$s" "$DEST/skills/$s"
done
for d in "${DOCS[@]}"; do
    [ -f "$SRC/$d" ] || { echo "missing installed document: $SRC/$d" >&2; exit 1; }
    cp -p "$SRC/$d" "$DEST/"
done
find "$DEST/skills" -type d -name __pycache__ -exec rm -rf {} +

bash "$DEST/tests/no-machine-values.test.sh" "$DEST" >/dev/null || { echo "sync: a machine value reached the repo; run tests/no-machine-values.test.sh" >&2; exit 1; }
echo "Codex harness copy updated at $DEST — review the diff and commit."
