#!/usr/bin/env bash
# Install the Moodle harness into Codex. The installer owns only the files it
# copies and does not edit config.toml or other user configuration.
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)"
DEST="${CODEX_HOME:-$HOME/.codex}"
DOCS=(AGENTS.md moodle-guidelines.md moodle-coding-style.md moodle-tips.md moodle-quickref.md moodleapp-instructions.md)
SKILLS=(i-have-adhd moodle-ai-setup moodle-ci moodle-docs moodle-guidelines moodle-install moodle-pluginskel moodle-upgrade-audit moodle-upgrade-rehearsal moodle-web set-moodle-harness)

mkdir -p "$DEST/skills"
for skill in "${SKILLS[@]}"; do
    cp -pr "$SRC/skills/$skill" "$DEST/skills/"
done
for d in "${DOCS[@]}"; do
    if [ -f "$DEST/$d" ] && ! cmp -s "$SRC/$d" "$DEST/$d"; then
        cp -p "$DEST/$d" "$DEST/$d.bak"
        echo "backed up existing $d -> $d.bak"
    fi
    cp -p "$SRC/$d" "$DEST/"
done

echo "Moodle harness files installed into $DEST"
echo "Next: ask Codex to use the set-moodle-harness skill to verify optional host tooling and sync Moodle developer docs."
