---
name: set-moodle-harness
description: Verify a Codex Moodle harness installation and prepare optional host tooling and local documentation. Use after installation or when repairing the harness.
---

# Set up the Moodle harness

The Codex installer places this harness under `~/.codex`. It does not edit
Codex configuration or install dependencies automatically.

1. Verify the installed files:

   ```bash
   for f in ~/.codex/AGENTS.md ~/.codex/moodle-guidelines.md \
     ~/.codex/moodle-coding-style.md ~/.codex/skills/moodle-ci/SKILL.md \
     ~/.codex/skills/moodle-docs/search.py; do
       test -f "$f" && echo "ok   $f" || echo "MISS $f"
   done
   ```

2. Check optional host tooling:

   ```bash
   for t in php composer docker python3 git; do
       printf '%-9s %s\n' "$t" "$(command -v "$t" || echo MISSING)"
   done
   ```

3. If Moodle CI is needed and `moodle-plugin-ci` is absent, ask the user
   before running:

   ```bash
   composer create-project moodlehq/moodle-plugin-ci ~/.moodle-plugin-ci '^4' --no-interaction
   ```

4. Sync the local developer-docs mirror when it is missing or stale:

   ```bash
   bash ~/.codex/skills/moodle-docs/sync.sh
   ```

5. Verify the portable harness checks:

   ```bash
   bash ~/.codex/skills/moodle-docs/tests/search.test.sh
   ```

Report which optional dependencies are available, the Moodle CI version when
installed, and the docs mirror date. Codex skills are invoked by their name;
there is no lifecycle-hook configuration step.
