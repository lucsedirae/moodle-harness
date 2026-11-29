# mci progress output

## Intent

Make an `mci` invocation visibly active while its checks run, without making
the normal output noisy. When diagnosing a run, let the caller opt into the
underlying step output with `--verbose`.

## Goals

- Emit a compact, line-oriented status before and after every selected step.
- Include the step result and elapsed seconds when it finishes.
- Make `--verbose` stream each step's normal output as it runs while retaining
  the existing per-step log files and final summary table.
- Preserve the current exit codes, auto-mode selection, skip reasons, failure
  tails, and summary format.

## Non-goals

- No terminal spinner, cursor control, colours, or TTY-specific behavior.
- No change to which checks run or to log retention.
- No new configuration environment variables.

## Approaches considered

1. Compact lifecycle lines plus live output under `--verbose` (chosen). This
   works equally in terminals, SSH sessions, CI logs, and pasted output.
2. A terminal spinner. It is attractive interactively but produces poor logs
   and unreliable non-TTY output.
3. Silence by default and status only under `--verbose`. This leaves normal
   runs with the original ambiguity about whether they are still active.

## Design

`mci` accepts `--verbose` in addition to its existing mode and target
arguments. Before invoking an eligible step, it prints a compact running line.
On completion it prints that step's outcome (`ok`, `skip`, or `red`) and its
elapsed time. The final table remains the authoritative aggregate summary.

Without `--verbose`, step output continues to go only to its existing
per-step log file. With `--verbose`, that same output is streamed to standard
output as the step runs and remains written to the log file. Existing failure
tails are retained, so the default failure diagnosis remains unchanged.

Focused shell-fixture tests will verify normal lifecycle output, verbose live
step output, and compatibility of current argument forms.
