#!/usr/bin/env bash
# T2017: no tracked file of the repo names a protected project, in its content or its path.
# Usage: no-protected-name.test.sh [repo-dir]   (default: the repo this script lives in)
# Names are the words of PROTECTED_PROJECTS in the config file, read at run time, never written here.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="${1:-$(git -C "$HERE" rev-parse --show-toplevel)}"
CONF="${HARNESS_CONFIG:-$HOME/.config/pc-harness/config.env}"
bad=0
ok() { if [ "$1" = 1 ]; then echo "PASS $2"; else echo "FAIL $2"; bad=$((bad+1)); fi; }

# names <file>: the words of PROTECTED_PROJECTS in that file only.
names() {
  [ -r "$1" ] || return 0
  env -i HOME="$HOME" PATH="$PATH" bash -c 'set -f; . "$1" >/dev/null 2>&1; for n in ${PROTECTED_PROJECTS:-}; do echo "$n"; done' _ "$1"
}

# scan <repo> <name>...: tracked files whose content (binary too) or path holds a name, any case.
scan() {
  local r=$1 n; shift
  for n in "$@"; do git -C "$r" grep -il -F -e "$n"; git -C "$r" ls-files | grep -i -F -e "$n"; done | sort -u
}

mapfile -t N < <(names "$CONF")
[ "${#N[@]}" -gt 0 ] || { echo "SKIP no-protected-name: PROTECTED_PROJECTS is not set in $CONF"; exit 0; }
[ -z "${NPN_SELFTEST:-}" ] || { echo "FAIL selftest: names read from an empty config"; exit 1; }

T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
printf 'PROTECTED_PROJECTS="acme"\n' > "$T/one.env"; : > "$T/empty.env"
fx="$T/fx"; git init -q "$fx"
g() { GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git -C "$fx" -c user.name=t -c user.email=t "$@"; }
ok "$([ "$(names "$T/one.env")" = acme ] && echo 1)" "selftest: the fixture config names acme"
ok "$([ -z "$(PROTECTED_PROJECTS=acme names "$T/empty.env")" ] && echo 1)" "selftest: a caller PROTECTED_PROJECTS is not read"
echo clean > "$fx/a.txt"; g add a.txt; g commit -qm init
ok "$([ -z "$(scan "$fx" acme)" ] && echo 1)" "selftest: a clean commit passes"
echo acme > "$fx/notes-acme.txt"
ok "$([ -z "$(scan "$fx" acme)" ] && echo 1)" "selftest: an untracked file is not scanned"
echo 'see ACME-services' > "$fx/b.txt"; g add b.txt
ok "$([ "$(scan "$fx" acme)" = b.txt ] && echo 1)" "selftest: a tracked line is caught"
echo clean > "$fx/x-acme-y.md"; g add x-acme-y.md
ok "$([ "$(scan "$fx" acme)" = $'b.txt\nx-acme-y.md' ] && echo 1)" "selftest: a tracked file name is caught"
out="$(NPN_SELFTEST=1 HARNESS_CONFIG="$T/empty.env" bash "${BASH_SOURCE[0]}" "$fx")"; rc=$?
ok "$([ "$rc:$out" = "0:SKIP no-protected-name: PROTECTED_PROJECTS is not set in $T/empty.env" ] && echo 1)" "selftest: an empty config skips with rc 0"

hits="$(scan "$REPO" "${N[@]}")"
if [ -z "$hits" ]; then ok 1 "no protected name in $(basename "$REPO")"
else ok 0 "no protected name in $(basename "$REPO") ($(printf '%s\n' "$hits" | wc -l) files)"; printf '%s\n' "$hits"; fi

[ "$bad" = 0 ] && echo "all no-protected-name cases pass" || echo "$bad FAILURES"
exit $([ "$bad" = 0 ] && echo 0 || echo 1)
