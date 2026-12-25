#!/bin/sh
set -eu
cd "$(dirname "$0")"
if [ "${USE_THORN:-0}" = 1 ]; then
    run_blood() { thorn run -- blood "$@"; }
else
    run_blood() { "${BLOOD:-blood}" "$@"; }
fi
TOOLS="barchive bdirenv beza bfetch findcompat grepcompat transfusion"
run_blood load .
for tool in $TOOLS; do
    echo "== $tool"
    run_blood check "tools/$tool"
    run_blood lint "tools/$tool"
    run_blood test "tools/$tool"
done
