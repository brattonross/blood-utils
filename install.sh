#!/bin/sh
set -eu
cd "$(dirname "$0")"
BINDIR=${BINDIR:-$HOME/.local/bin}
tmp=$(mktemp -d "${TMPDIR:-/tmp}/blood-utils-install.XXXXXX")
cleanup() {
    status=$?
    trap - EXIT INT TERM
    rm -rf -- "$tmp"
    exit "$status"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
OUTDIR="$tmp" ./build.sh
mkdir -p "$BINDIR"
for name in barchive bdirenv bdmi beza bfetch bfm bfw bget bload bman bpac bsmart btimer btldr btorrent bview findcompat grepcompat bcd; do
    install -m 0755 "$tmp/$name" "$BINDIR/$name"
done
for wrapper in wrappers/*; do
    base=${wrapper##*/}
    install -m 0755 "$wrapper" "$BINDIR/$base"
done
