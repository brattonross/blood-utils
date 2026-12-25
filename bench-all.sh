#!/bin/sh
set -eu
cd "$(dirname "$0")"
status=0
have() { command -v "$1" >/dev/null 2>&1; }
run() {
    name=$1
    shift
    echo "== $name"
    if "$@"; then
        :
    else
        status=1
    fi
}
if [ -x /usr/bin/tar ] && [ -x /usr/bin/unzip ] && have zip; then
    run barchive ./tools/barchive/bench.sh
else
    echo "skip barchive: needs GNU tar, unzip and zip"
fi
if have direnv && have fish; then
    run bdirenv ./tools/bdirenv/bench.sh
else
    echo "skip bdirenv: needs direnv and fish"
fi
EZA_BIN=${EZA:-/usr/bin/eza}
if [ ! -x "$EZA_BIN" ] && have eza; then
    EZA_BIN=$(command -v eza)
fi
if [ -x "$EZA_BIN" ]; then
    EZA="$EZA_BIN" run beza ./tools/beza/bench.sh
else
    echo "skip beza: needs eza"
fi
if have fastfetch; then
    run bfetch ./tools/bfetch/bench.sh
else
    echo "skip bfetch: needs fastfetch"
fi
if [ -x /usr/bin/find ] && have bfd; then
    run findcompat ./tools/findcompat/bench.sh
else
    echo "skip findcompat: needs GNU find and bfd"
fi
if [ -x /usr/bin/grep ] && have bgrep; then
    run grepcompat ./tools/grepcompat/bench.sh
else
    echo "skip grepcompat: needs GNU grep and bgrep"
fi
if [ -n "${BBENCH:-}" ] && [ -x "${BBENCH:-}" ] && [ -n "${BASELINE_BIN:-}" ] && [ -x "${BASELINE_BIN:-}" ] && [ -n "${BASELINE_DATA_ENV:-}" ]; then
    run transfusion ./tools/transfusion/bench.sh
else
    echo "skip transfusion: set BBENCH, BASELINE_BIN and BASELINE_DATA_ENV"
fi
exit "$status"
