#!/usr/bin/env bash
# Guard selftest on a fixture HOME: real env paths are refused, the throwaway path is allowed.
set -u
S="$(cd "$(dirname "$0")/.." && pwd)/rehearse.sh"
FX="$(mktemp -d)"; trap 'rm -rf "$FX"' EXIT
printf 'PROTECTED_PROJECTS="acme"\n' > "$FX/config.env"; export HARNESS_CONFIG="$FX/config.env"
mkdir -p "$FX/moodle-envs/"{4.5,acme,acme-services,5.3,shared,4.5-rehearsal}
fail=0
refused() { HOME="$FX" REHEARSAL_DIR="${1:-$FX/moodle-envs/4.5-rehearsal}" REHEARSAL_PROJECT="${2:-moodle45r}" "$S" nocmd 2>&1 | grep -q '^refused'; }
for d in 4.5 acme acme/moodle acme-services 5.3 shared; do
    refused "$FX/moodle-envs/$d" || { echo "FAIL: $d not refused"; fail=1; }
done
for p in moodle45 moodle53 acme-services moodle-shared; do
    refused "" "$p" || { echo "FAIL: project $p not refused"; fail=1; }
done
refused && { echo "FAIL: throwaway path refused"; fail=1; }
mkdir -p "$FX/lone/moodle-upgrade-rehearsal"; cp -p "$S" "$FX/lone/moodle-upgrade-rehearsal/"
HOME="$FX" REHEARSAL_DIR="$FX/moodle-envs/4.5-rehearsal" "$FX/lone/moodle-upgrade-rehearsal/rehearse.sh" nocmd 2>&1 | grep -q '^refused' \
    || { echo "FAIL: missing mprotected not refused"; fail=1; }
[ "$fail" = 0 ] && echo "guard.test: ok"
exit "$fail"
