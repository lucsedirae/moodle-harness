# Moodle harness for Codex

Portable Codex skills for Moodle development. The harness provides local Moodle
developer-docs search, CI commands, deterministic plugin scaffolding, Docker
environments, AI setup, browser checks, and upgrade auditing/rehearsal.

## Install

```bash
git clone <this repository> ~/moodle-harness
~/moodle-harness/install.sh
```

The installer copies only harness-owned files into `~/.codex`: `AGENTS.md`,
the Moodle reference documents, and the harness skills. It backs up a
conflicting reference document as `<name>.bak`; it does not create or modify
`~/.codex/config.toml`.

Start a new Codex session after installation. Ask Codex to use the
`set-moodle-harness` skill to check optional host dependencies and sync the
local Moodle developer-docs mirror. Run `bash tests/run.sh -j 4 skills` to
verify a checkout.

## Included skills

- `moodle-ci` runs code checker, PHPUnit, Behat, compatibility, language, and
  privacy checks using the supplied `mci`, `mtest`, and related scripts.
- `moodle-docs` searches a local mirror of Moodle developer documentation.
- `moodle-pluginskel` scaffolds plugin features from deterministic recipes.
- `moodle-install` creates Moodle 4.1–5.3 Docker environments.
- `moodle-ai-setup`, `moodle-web`, `moodle-upgrade-audit`, and
  `moodle-upgrade-rehearsal` support common site maintenance workflows.
- `moodle-guidelines` loads the project guidelines, tips, and coding style;
  `i-have-adhd` provides an optional focused-response format.

## Repository layout

```
AGENTS.md                    # Codex repository instructions
moodle-guidelines.md         # Moodle workflow and rules
moodle-coding-style.md        # coding style reference
moodle-tips.md                # known Moodle gotchas
moodle-quickref.md            # harness command reference
moodleapp-instructions.md     # official mobile app notes
skills/                       # installable Codex skills and supporting scripts
docker/                       # original single-stack development compose setup
install.sh                    # installs harness-owned files into ~/.codex
sync.sh                       # exports installed harness files back to this checkout
tests/run.sh                  # executes the portable test suite
```

## Maintaining a fork

Edit the installed files under `~/.codex`, run `./sync.sh`, review the diff,
then commit it. `sync.sh` copies only the known harness documents and skills;
it does not remove unrelated content from the repository or from Codex.

## How CI works

`mci` runs host checks where they are portable and container checks where a
Moodle configuration and database are required. It detects the mounted Moodle
root, scopes PHPUnit to the current component, and records the result of each
step. Refer to the `moodle-ci` skill for the full command reference and for
its host-tooling requirements.
