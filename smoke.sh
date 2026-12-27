#!/bin/sh
set -eu
cd "$(dirname "$0")"
WORK=$(mktemp -d "${TMPDIR:-/tmp}/blood-utils-smoke.XXXXXX")
cleanup() {
    status=$?
    trap - EXIT INT TERM
    rm -rf -- "$WORK"
    exit "$status"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
OUTDIR="$WORK" ./build.sh >/dev/null
TOOLS="barchive bdirenv bdmi beza bfetch bfm bfw bget bload bman bpac bsmart btimer btldr btorrent bview findcompat grepcompat bcd"
failed=0
for tool in $TOOLS; do
    for flag in --help --version; do
        if ! out=$("$WORK/$tool" "$flag" 2>"$WORK/err"); then
            echo "FAIL $tool $flag: non-zero exit"
            failed=1
            continue
        fi
        if [ -z "$out" ]; then
            echo "FAIL $tool $flag: empty stdout"
            failed=1
        fi
        if [ -s "$WORK/err" ]; then
            echo "FAIL $tool $flag: wrote to stderr"
            failed=1
        fi
    done
    if [ "$tool" = grepcompat ] && ! command -v bgrep >/dev/null 2>&1; then
        continue
    fi
    if "$WORK/$tool" --definitely-bad >"$WORK/out" 2>"$WORK/err"; then
        rc=0
    else
        rc=$?
    fi
    if [ "$rc" -ne 2 ]; then
        echo "FAIL $tool --definitely-bad: exit $rc, expected 2"
        failed=1
    fi
done
if [ "$failed" -ne 0 ]; then exit 1; fi
echo "ok: smoke checks passed"
