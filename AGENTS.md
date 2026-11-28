# Moodle harness instructions

## Before coding

- State material assumptions and ask when a request has several reasonable
  readings or lacks required information.
- Prefer the simplest approach that satisfies the stated request.

## Change discipline

- Make the minimum change necessary; do not add unrequested abstractions,
  configuration, or error handling.
- Keep changes surgical and match the surrounding style.
- Turn bugs into failing tests before fixing them, and verify implementation
  with the Moodle CI skill when it applies.

## Git safety

- Do not use history-altering or destructive Git commands unless the user
  explicitly requests them.

## Moodle work

For Moodle development, read `moodle-guidelines.md` before implementation and
`moodle-coding-style.md` before editing PHP. Use the installed Moodle skills
for documentation research, scaffolding, environment setup, and CI.
