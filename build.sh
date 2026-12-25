#!/bin/sh
set -eu
cd "$(dirname "$0")"
if [ "${USE_THORN:-0}" = 1 ]; then
    run_blood() { thorn run -- blood "$@"; }
else
    run_blood() { "${BLOOD:-blood}" "$@"; }
fi
OUTDIR=${OUTDIR:-$PWD/bin}
mkdir -p "$OUTDIR"
build_one() {
    name=$1
    entry=$2
    run_blood build "$entry" -o "$OUTDIR/$name"
}
build_one barchive barchive.main
build_one bdirenv bdirenv.main
build_one beza beza.main
build_one bfetch bfetch.main
build_one findcompat findcompat.main
build_one grepcompat grepcompat.main
build_one tf transfusion.main
