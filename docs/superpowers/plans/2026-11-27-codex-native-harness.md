# Codex-native Moodle Harness Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Turn the Claude Code Moodle harness into an installable, tested Codex-native harness without changing `master`.

**Architecture:** The Codex branch retains portable Moodle scripts and reference documents, but installs them under `~/.codex`. `AGENTS.md` supplies persistent repository guidance and each skill references Codex paths. Claude event hooks and settings are removed, with a setup skill and portable tests taking their place.

**Tech Stack:** Bash, Python 3, Markdown, Git.

**Spec:** `docs/superpowers/specs/2026-11-27-codex-native-harness-design.md`

## Global Constraints

- Keep `master` Claude-specific; only `codex/native-port` receives this port.
- Never modify `~/.codex/config.toml` or the user’s unrelated Codex configuration.
- Install only harness-owned skills and reference documents below `~/.codex`.
- Preserve Moodle CI, docs, Docker, and plugin-scaffolding behavior except for harness-path substitutions.
- Do not retain Claude lifecycle hooks, Claude settings, slash-command syntax, or `~/.claude` paths.

## Review Focus

- An existing Codex install contains a user-owned document: backup it before replacement, never silently discard it.
- An install into a temporary `HOME` succeeds without an existing `~/.codex` directory.
- A skill’s documentation resolves its scripts and references from `~/.codex`, not a developer checkout.
- The test runner finds every retained skill test after the root path changes.
- The portability check catches newly added Claude-specific paths and lifecycle-hook references.

---

### Task 1: Codex installation surface

**Files:**
- Create: `AGENTS.md`
- Create: `tests/codex-install.test.sh`
- Modify: `install.sh`
- Modify: `sync.sh`
- Modify: `README.md`
- Delete: `CLAUDE.md`, `settings.example.json`, `hooks/moodle-detect.sh`, `hooks/moodle-session-start.sh`, `hooks/moodle-stop-reminder.sh`, `hooks/moodle-docs-fetch-deny.sh`, `hooks/moodle-container.sh`

**Interfaces:**
- Produces: `bash install.sh`, which accepts `CODEX_HOME` as an optional installation root and reports its destination.
- Produces: `bash tests/codex-install.test.sh [repo-dir]`, which exits nonzero for an incomplete or unsafe install.

- [ ] **Step 1: Write `tests/codex-install.test.sh` with isolated-HOME cases**

Assert `install.sh` creates `AGENTS.md`, all harness documents, and the named skills under a fresh `$CODEX_HOME`; assert a pre-existing differing document becomes `.bak`; assert no `config.toml` is created or modified.

- [ ] **Step 2: Run the new test to verify it fails**

Run: `bash tests/codex-install.test.sh`

Expected: FAIL because the installer currently targets `~/.claude`.

- [ ] **Step 3: Implement Codex installation and synchronization**

Make `install.sh` resolve `DEST="${CODEX_HOME:-$HOME/.codex}"`, copy only the harness-owned documents and skills, preserve backups, and avoid hooks/settings. Make `sync.sh` export from the same Codex root without destructive broad removals. Replace `CLAUDE.md` with `AGENTS.md` retaining the stated engineering rules. Document `git clone`, `install.sh`, and explicit setup in the README.

- [ ] **Step 4: Run the installation test to verify it passes**

Run: `bash tests/codex-install.test.sh`

Expected: PASS, including the fresh-install and backup cases.

- [ ] **Step 5: Commit**

```bash
git add AGENTS.md README.md install.sh sync.sh tests/codex-install.test.sh
git rm CLAUDE.md settings.example.json hooks
git commit -m "feat: add Codex-native harness installer"
```

### Task 2: Port skill instructions and setup workflow

**Files:**
- Modify: `skills/moodle-*/SKILL.md`
- Modify: `skills/set-moodle-harness/SKILL.md`
- Delete: `skills/set-moodle-harness/wire-hooks.py`, `skills/set-moodle-harness/tests/wire-hooks.test.sh`
- Test: `tests/no-claude-references.test.sh`

**Interfaces:**
- Consumes: installed references and scripts from Task 1 at `$HOME/.codex` or `$CODEX_HOME`.
- Produces: skills whose commands refer to `$HOME/.codex/skills/...` and whose setup process is explicit rather than hook-driven.

- [ ] **Step 1: Write `tests/no-claude-references.test.sh`**

Scan tracked, non-history files and fail for `~/.claude`, `CLAUDE.md`, Claude hook event names, or slash-command invocations. Allow the migration design/plan documents to mention migration terms only where necessary.

- [ ] **Step 2: Run the portability test to verify it fails**

Run: `bash tests/no-claude-references.test.sh`

Expected: FAIL, listing current Claude paths and hook files.

- [ ] **Step 3: Port the skill text**

Replace each `$HOME/.claude` path with `$HOME/.codex`; rewrite the Moodle guidelines skill’s Claude command substitutions as explicit “read these files” instructions. Rewrite `set-moodle-harness` as a Codex setup and readiness checklist, without hook wiring. Remove Claude-only helper files and their tests.

- [ ] **Step 4: Run the portability test to verify it passes**

Run: `bash tests/no-claude-references.test.sh`

Expected: PASS with no production Claude-specific references.

- [ ] **Step 5: Commit**

```bash
git add skills tests/no-claude-references.test.sh
git rm skills/set-moodle-harness/wire-hooks.py skills/set-moodle-harness/tests/wire-hooks.test.sh
git commit -m "feat: port Moodle skills to Codex"
```

### Task 3: Test-runner integration and branch verification

**Files:**
- Modify: `tests/run.sh`
- Modify: `tests/run.test.sh`
- Modify: `README.md`
- Test: `tests/run.sh`

**Interfaces:**
- Consumes: the Codex skill root (`$HOME/.codex/skills` by default) and Task 1–2 test scripts.
- Produces: a green test-runner summary that includes Codex install and portability coverage.

- [ ] **Step 1: Extend `tests/run.test.sh` with the Codex default skills path contract**

Assert the runner’s no-argument default is `$HOME/.codex/skills` and that its standalone Codex checks are included after skill tests.

- [ ] **Step 2: Run the runner test to verify it fails**

Run: `bash tests/run.test.sh`

Expected: FAIL because the runner defaults to the Claude skills directory and does not include the new checks.

- [ ] **Step 3: Update `tests/run.sh` and the README maintenance guidance**

Set the default skills root to `$HOME/.codex/skills`, execute `codex-install.test.sh` and `no-claude-references.test.sh`, and describe the same command in the README verification section.

- [ ] **Step 4: Run full verification**

Run: `bash tests/run.sh -j 4 "$PWD/skills"`

Expected: every retained test, the Codex installation test, and the portability test report `ok`; the final summary is green.

- [ ] **Step 5: Commit**

```bash
git add tests README.md
git commit -m "test: verify Codex harness installation"
```
