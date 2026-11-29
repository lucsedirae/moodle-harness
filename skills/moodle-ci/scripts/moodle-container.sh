#!/usr/bin/env bash
# Print the running PHP container and mounted dirroot for a Moodle path.
set -euo pipefail

case "${1:-}" in
    -h|--help) echo "usage: moodle-container.sh [host-path-inside-moodle]"; exit 0;;
    -*) echo "usage: moodle-container.sh [host-path-inside-moodle]" >&2; exit 2;;
esac
path="${1:-$PWD}"
command -v docker >/dev/null 2>&1 || exit 1
root=""
while [ "$path" != / ]; do
    if [ -f "$path/vendor/bin/phpunit" ] || { [ -f "$path/config.php" ] && { [ -d "$path/vendor" ] || [ -f "$path/composer.json" ]; }; }; then
        root="$path"
        break
    fi
    path="$(dirname "$path")"
done
[ -n "$root" ] || exit 1
for container in $(docker ps --format '{{.Names}}' 2>/dev/null); do
    while IFS=$'\t' read -r source destination; do
        case "$root/" in
            "$source/"*)
                docker exec "$container" sh -c 'command -v php' >/dev/null 2>&1 || continue
                printf '%s\t%s%s\n' "$container" "$destination" "${root#"$source"}"
                exit 0
                ;;
        esac
    done < <(docker inspect -f '{{range .Mounts}}{{.Source}}{{"\t"}}{{.Destination}}{{"\n"}}{{end}}' "$container" 2>/dev/null)
done
exit 1
