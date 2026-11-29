# mci Progress Output Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make every `mci` run visibly active and add opt-in live detailed step output with `--verbose`.

**Architecture:** Keep `mci`'s current log-per-step model. Add compact lifecycle lines around each selected step; in verbose mode, pipe the same process output to both its log and the terminal. The final result table remains unchanged and authoritative.

**Tech Stack:** Bash, shell fixture tests.

**Spec:** `docs/superpowers/specs/2026-11-29-mci-progress-design.md`

## Global Constraints

- Preserve existing modes, target arguments, exit codes, skip reasons, failure tails, logs, and final summary format.
- Do not use terminal spinners, cursor control, colours, TTY-only logic, or new environment configuration.
- `--verbose` must retain per-step logs while streaming the detailed command output.

## Review Focus

- `--verbose` before the mode must parse and preserve the requested mode; test it in Task 1.
- A normal successful step must expose both active and successful lifecycle state; test it in Task 1.
- A skipped step must expose active/skip state without executing its command; test it in Task 1.
- A failed step in verbose mode must preserve live output and current failure tail behavior; test it in Task 1.
- Existing invocation forms without `--verbose` must remain compatible; run the complete focused fixture in Task 2.

---

### Task 1: Define and implement mci lifecycle and verbose output

**Files:**
- Modify: `skills/moodle-ci/tests/mci.test.sh`
- Modify: `skills/moodle-ci/scripts/mci`

**Interfaces:**
- Consumes: `mci [auto|quick|full] [plugin-dir|file]`.
- Produces: `mci [--verbose] [auto|quick|full] [plugin-dir|file]`, compact status lines in normal output, and live detailed step output when verbose.

- [ ] **Step 1: Write failing fixture assertions in `skills/moodle-ci/tests/mci.test.sh`**

Add a normal quick-run assertion for a `== phpunit: running` lifecycle line and a matching successful completion line with elapsed seconds. Add a verbose quick-run assertion that the stubbed `mtest phpunit` command appears in captured terminal output while it still appears in `mpc.log`. Add a skipped-step assertion that the skip lifecycle line appears for `phpcompat` when its stub exits 3.

- [ ] **Step 2: Run the focused test to verify it fails**

Run: `bash skills/moodle-ci/tests/mci.test.sh`

Expected: FAIL only on the new lifecycle and verbose-output assertions because the current script redirects step output silently to the per-step log.

- [ ] **Step 3: Implement option parsing and status emission in `skills/moodle-ci/scripts/mci`**

Accept `--verbose` before existing mode/target arguments and include it in usage. Before each included step, print `== <step>: running`; after it, print a compact result with its elapsed seconds. In verbose mode, use `tee` so `run_step` output continues into `$L.<step>` while also reaching the terminal; otherwise preserve redirection to that file. Leave result classification, failure tails, row construction, and final summary intact.

- [ ] **Step 4: Run the focused test to verify it passes**

Run: `bash skills/moodle-ci/tests/mci.test.sh`

Expected: PASS, including the new normal, skip, verbose, and existing compatibility assertions.

### Task 2: Verify the portable harness suite

**Files:**
- Verify: `tests/run.sh`

**Interfaces:**
- Consumes: the completed `mci` CLI and its fixture test.
- Produces: a green portable skills suite.

- [ ] **Step 1: Run the complete portable suite**

Run: `bash tests/run.sh -j 4 skills`

Expected: every listed skill test exits `rc=0`.

- [ ] **Step 2: Review the diff and commit the feature**

Run: `git diff --check && git status --short`

Expected: only the `mci` implementation, its focused test, and the approved design/plan documents are staged; generated `__pycache__` directories remain untracked and excluded.

Commit:

```bash
git add skills/moodle-ci/scripts/mci skills/moodle-ci/tests/mci.test.sh \
  docs/superpowers/specs/2026-11-29-mci-progress-design.md \
  docs/superpowers/plans/2026-11-29-mci-progress.md
git commit -m "feat: add mci progress output"
```
