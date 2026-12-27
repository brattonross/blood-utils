#!/bin/sh
set -eu
cd "$(dirname "$0")"
if [ "${USE_THORN:-0}" = 1 ]; then
    run_blood() { thorn run -- blood "$@"; }
else
    run_blood() { "${BLOOD:-blood}" "$@"; }
fi
TOOLS="barchive bdirenv bdmi beza bfetch bfm bfw bget bload bman bpac bsmart btimer btldr btorrent bview findcompat grepcompat bcd"
run_blood load .
for tool in $TOOLS; do
    echo "== $tool"
    run_blood check "tools/$tool"
    run_blood lint "tools/$tool"
    run_blood test "tools/$tool"
done
for script in tools/findcompat/differential.sh tools/grepcompat/differential.sh; do
    echo "== $script"
    status=0
    "$script" || status=$?
    if [ "$status" -eq 77 ]; then
        echo "skipped (helper not found)"
    elif [ "$status" -ne 0 ]; then
        exit "$status"
    fi
done
echo "== smoke"
./smoke.sh
