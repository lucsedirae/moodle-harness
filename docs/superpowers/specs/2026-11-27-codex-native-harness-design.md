# Codex-native Moodle harness design

## Intent

Make this harness directly installable and usable by Codex while keeping `master`
as the existing Claude Code implementation. The work lives on
`codex/native-port`.

## Goals

- Install the reusable Moodle capabilities as Codex skills in `~/.codex/skills`.
- Provide repository-level Moodle instructions through `AGENTS.md` and make the
  installed skill paths Codex-native.
- Preserve the portable CI, docs, Docker, and plugin-scaffolding scripts.
- Offer a repeatable installer, updater, and smoke test without overwriting
  unrelated Codex configuration.

## Non-goals

- Preserve Claude Code lifecycle hooks or modify `~/.claude`.
- Change Moodle tooling behavior beyond updating its harness paths.
- Provision machine dependencies or download the docs mirror during install;
  the existing explicit setup skill continues to own that work.

## Approaches considered

1. **Path-only wrapper:** copy the current skills to `~/.codex` and replace
   paths. Fast, but it leaves Claude-specific instructions and unsupported
   hooks.
2. **Codex-native port (selected):** give the project Codex instructions,
   port skills and install/update scripts to `~/.codex`, and replace lifecycle
   hooks with explicit skill-based guidance. This matches Codex's supported
   extension model while retaining the harness functionality.
3. **Dual installer:** retain Claude and Codex implementations in one branch.
   Useful for joint maintenance but out of scope because the default branch is
   deliberately remaining Claude-specific.

## Design

- Rename the Claude-specific entry instructions to an `AGENTS.md` suited to
  Codex. It will keep the existing principles: clarify ambiguity, minimal
  changes, testable work, and no destructive Git operations.
- Keep Moodle reference documents at the installation root; update skills to
  resolve them from `~/.codex`.
- Retain the reusable skills, removing copied third-party workflow skills that
  Codex already supplies. Convert Claude command substitutions in skill files
  to instructions Codex can follow with its shell tool.
- Replace `set-moodle-harness` hook wiring with a Codex setup/verification
  skill. It verifies required files and tooling, installs `moodle-plugin-ci`
  only when explicitly requested, and points users to the docs sync action.
- Replace `install.sh` and `sync.sh` with Codex-targeted scripts. Installation
  copies only harness-owned files, backs up conflicting reference files, and
  never edits `~/.codex/config.toml`.
- Remove the Claude `hooks/`, settings template, and hook-specific tests from
  the Codex branch. Add tests that assert no Claude paths/terms are shipped,
  validate installer behavior in a temporary Codex home, and run the retained
  portable tests.
- Update the README with Codex install, setup, command, and maintenance
  instructions.

## Verification

- Run the repository test runner plus the new Codex portability checks.
- Install into a temporary `HOME` and assert the expected skills and reference
  documents exist without a configuration-file mutation.
- Search tracked files for stale `~/.claude`, `CLAUDE.md`, Claude hook, and
  slash-command assumptions, allowing only migration-history mentions in docs.
