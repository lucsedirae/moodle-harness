#!/usr/bin/env bash
# mprotected on fixture config files only (temp HARNESS_CONFIG, temp HOME); the machine config is never read.
set -uo pipefail
S="$(cd "$(dirname "$0")/.." && pwd)/scripts/mprotected"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
unset PROTECTED_PROJECTS
export HOME="$T"
printf 'PROTECTED_PROJECTS="Acme globex"\n' > "$T/two.env"; : > "$T/empty.env"
bad=0
check() { if [ "$1" = "$2" ]; then echo "PASS $3"; else echo "FAIL $3 (got '$1')"; bad=1; fi; }
mp() { HARNESS_CONFIG="$1" "$S" "${@:2}" 2>/dev/null; echo "rc=$?"; }

check "$(mp "$T/two.env" names)" $'acme\nglobex\nrc=0' "names: lowercase, one per line"
check "$(mp "$T/two.env" has acme)" rc=0 "has: the name"
check "$(mp "$T/two.env" has ACME-services)" rc=0 "has: any case, inside a longer value"
check "$(mp "$T/two.env" has /x/moodle-envs/acme/www)" rc=0 "has: inside a path"
check "$(mp "$T/two.env" has 5.3)" rc=1 "has: an unrelated value"
check "$(mp "$T/two.env" has '')" rc=1 "has: an empty value"
check "$(mp "$T/none.env" names)" rc=0 "no config file: names prints nothing, rc 0"
check "$(mp "$T/none.env" has acme)" rc=1 "no config file: has is rc 1"
check "$(PROTECTED_PROJECTS=acme mp "$T/empty.env" has acme)" rc=1 "an exported PROTECTED_PROJECTS is ignored"
check "$(mp "$T/two.env")" rc=2 "no argument: rc 2"
check "$(mp "$T/two.env" --help)" $'usage: mprotected names | has <value>...\nrc=0' "--help: usage on stdout, rc 0"

exit $bad
