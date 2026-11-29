#!/usr/bin/env bash
# change-class classifies a plugin's uncommitted diff for mci auto.
set -euo pipefail
SD="$(cd "$(dirname "$0")/.." && pwd)/scripts"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
P="$T/plugin"
mkdir -p "$P"; git -C "$P" init -q
git -C "$P" config user.name test; git -C "$P" config user.email test@example.invalid
printf '%s\n' '<?php $plugin->component = "local_x";' > "$P/version.php"
git -C "$P" add version.php; git -C "$P" commit -qm base

check() { [ "$1" = "$2" ] && echo "PASS $3" || { echo "FAIL $3 (got '$1')"; exit 1; }; }
class() { "$SD/change-class" --repo "$P" | sed -n 's/^class: //p'; }

check "$(class)" none "clean plugin is none"
mkdir -p "$P/lang/en"; printf '%s\n' '<?php' > "$P/lang/en/local_x.php"
check "$(class)" docs "language change is docs"
git -C "$P" add -A; git -C "$P" commit -qm lang
mkdir -p "$P/templates"; printf '%s\n' '{{#x}}x{{/x}}' > "$P/templates/example.mustache"
check "$(class)" ui "template change is ui"
git -C "$P" add -A; git -C "$P" commit -qm template
mkdir -p "$P/classes"; printf '%s\n' '<?php class x {}' > "$P/classes/x.php"
check "$(class)" logic "PHP implementation change is logic"
printf '%s\n' '<?php require_capability("x", $context);' > "$P/classes/x.php"
check "$(class)" security "capability change is security"
git -C "$P" add -A; git -C "$P" commit -qm security
mkdir -p "$P/db"; printf '%s\n' '<XMLDB/>' > "$P/db/install.xml"
check "$(class)" schema "database change is schema"
git -C "$P" add -A; git -C "$P" commit -qm schema
printf '%s\n' 'unclassified' > "$P/other.json"
check "$(class)" full "unclassified change is full"
