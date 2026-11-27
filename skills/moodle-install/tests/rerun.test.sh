#!/usr/bin/env bash
# Rerun selftest: fixture HOME, fake docker/git/php/sleep, no network; a failed composer step is retried, the same command resumes a half-made env, and a named env's config keeps Behat's host.
set -u
S="$(cd "$(dirname "$0")/.." && pwd)/install.sh"
FX="$(mktemp -d)"; trap 'rm -rf "$FX"' EXIT
printf 'PROTECTED_PROJECTS="acme"\n' > "$FX/config.env"
mkdir -p "$FX/bin" "$FX/moodle-envs" "$FX/app"
touch "$FX/projects"
cat > "$FX/bin/docker" <<'F'
#!/usr/bin/env bash
a="$*"; echo "${a//$'\n'/ }" >> "$FAKE_OUT/docker.log"
case "$*" in
    "compose ls -a -q") cat "$FAKE_OUT/projects" ;;
    *" up -d") sed -n 's/^name: //p' "$3" >> "$FAKE_OUT/projects" ;;
    *psql*) cat "$FAKE_OUT/tables" 2>/dev/null || echo 0 ;;
    *install_database.php*) echo 400 > "$FAKE_OUT/tables" ;;
    *"exec -T app sh -c"*) cd "$FAKE_OUT/app" && exec sh -c "${@: -1}" ;;
esac
F
cat > "$FX/bin/php" <<'F'
#!/usr/bin/env bash
case "$2" in
    --version) exit 0 ;;
    install) n=$(( $(cat "$FAKE_OUT/tries" 2>/dev/null || echo 0) + 1 )); echo "$n" > "$FAKE_OUT/tries"
        echo "install $n" >> "$FAKE_OUT/php.log"; [ "$n" -gt "$(cat "$FAKE_OUT/fails")" ] ;;
esac
F
cat > "$FX/bin/sleep" <<'F'
#!/usr/bin/env bash
echo "sleep $*" >> "$FAKE_OUT/sleep.log"
F
cat > "$FX/bin/git" <<'F'
#!/usr/bin/env bash
mkdir -p "${@: -1}" && touch "${@: -1}/version.php"
F
printf '#!/bin/sh\n' > "$FX/bin/ss"
echo GOODPHAR > "$FX/app/composer.phar"
chmod +x "$FX/bin/"*
box=(env PATH="$FX/bin:$PATH" FAKE_OUT="$FX" HOME="$FX" MOODLE_ENVS="$FX/moodle-envs" HARNESS_CONFIG="$FX/config.env"
    MOODLE_DB_PASSWORD=fixture MOODLE_ADMIN_PASSWORD=fixture
    bwrap --unshare-net --ro-bind / / --dev /dev --proc /proc --tmpfs /run --bind "$FX" "$FX")
fail=0
check() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; fail=1; fi; }
# run <composer failures> <args...>
run() { echo "$1" > "$FX/fails"; shift; rm -f "$FX/tries" "$FX/php.log" "$FX/sleep.log"; : > "$FX/docker.log"
    "${box[@]}" "$S" "$@" > "$FX/out" 2>&1; rc=$?; }
tries() { [ "$(cat "$FX/tries" 2>/dev/null)" = "$1" ]; }

check "selftest: docker is the fake" '[ "$("${box[@]}" bash -c "command -v docker")" = "$FX/bin/docker" ]'
check "selftest: sandbox has no network" '! "${box[@]}" python3 -c "import socket; socket.create_connection((\"1.1.1.1\", 443), 3)" 2>/dev/null'

run 2 5.3 --name ra
check "composer failing twice is retried after a pause" '[ "$rc" = 0 ] && tries 3 && [ "$(wc -l < "$FX/sleep.log")" = 2 ]'

e="$FX/moodle-envs/rb"
run 99 5.3 --name rb
check "composer failing every try stops the install" '[ "$rc" != 0 ] && tries 3 && ! grep -q "^== ready" "$FX/out"'
cp "$e/docker-compose.yml" "$FX/compose.1"; cp "$e/www/config.php" "$FX/config.1"
run 0 5.3 --name rb
check "the same command resumes the half-made env" '[ "$rc" = 0 ] && ! grep -q "^refused" "$FX/out" && grep -q "^== ready" "$FX/out" && tries 1'
check "the resume keeps the ports, compose and config" 'cmp -s "$FX/compose.1" "$e/docker-compose.yml" && cmp -s "$FX/config.1" "$e/www/config.php"'
check "the resume skips the finished database install" '! grep -q install_database.php "$FX/docker.log"'
run 0 5.3 --name rb
check "a finished env is refused again" '[ "$rc" = 3 ] && grep -q "^refused" "$FX/out" && ! grep -q composer "$FX/docker.log"'

# wwwroot <config.php> <HTTP_HOST>: the wwwroot the config's host block sets for a web request to that host.
wwwroot() { sed -n "/^\$CFG->wwwroot/,/^}/p" "$1" > "$FX/block.php"
    php -r '$CFG = new stdClass(); $_SERVER["HTTP_HOST"] = $argv[1]; eval(file_get_contents($argv[2])); echo $CFG->wwwroot;' "$2" "$FX/block.php"; }
run 0 5.3 --name rc
c="$FX/moodle-envs/rc/www/config.php"
site="$(sed -n "s/^\$CFG->wwwroot   = '\(.*\)';/\1/p" "$c")"
check "a named env keeps Behat's own host" 'grep -q "behat_wwwroot = '"'"'http://moodlerc'"'"';" "$c" && [ -n "$site" ] && [ "$(wwwroot "$c" moodlerc)" = "$site" ]'
check "a named env still follows any other host" '[ "$(wwwroot "$c" 10.0.0.5:8053)" = http://10.0.0.5:8053 ]'
[ "$fail" = 0 ] && echo "rerun.test: ok"
exit "$fail"
