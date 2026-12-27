#!/bin/sh
set -eu
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
BLOOD=${BLOOD:-blood}
OUT=${OUT:-${TMPDIR:-/tmp}/bcd-bench.$$}
ENTRIES=${ENTRIES:-20000}
RUNS=${RUNS:-12}
WARMUP=${WARMUP:-3}

cleanup() { rm -rf -- "$OUT"; }
trap cleanup EXIT INT TERM

mkdir -p "$OUT/data" "$OUT/real-data" "$OUT/home" "$OUT/add-baseline" "$OUT/add-bcd" "$OUT/work/target-dir"
if [ -z "${BCD_BIN:-}" ]; then
    (cd "$SCRIPT_DIR" && "$BLOOD" build bcd.main -o "$OUT/bcd")
    BCD_BIN="$OUT/bcd"
fi
if [ -z "${BBENCH:-}" ] || [ ! -x "$BBENCH" ]; then
    echo "bcd bench: set BBENCH to a built bbench binary" >&2
    exit 2
fi
BASELINE_BIN=${BASELINE_BIN:-}
BASELINE_DATA_ENV=${BASELINE_DATA_ENV:-}
if [ -z "$BASELINE_BIN" ] || [ ! -x "$BASELINE_BIN" ]; then
    echo "bcd bench: set BASELINE_BIN to an executable reference jumper" >&2
    exit 2
fi
if [ -z "$BASELINE_DATA_ENV" ]; then
    echo "bcd bench: set BASELINE_DATA_ENV to the reference jumper's data-directory env variable" >&2
    exit 2
fi

awk -v n="$ENTRIES" 'BEGIN {
    split("git personal projects bcd compiler apps docs src tests vendor node_modules config cache build target media music photos downloads archive alpha beta gamma delta omega", w, " ");
    for (i = 0; i < n; i++) {
        p = "";
        for (j = 0; j < 4; j++) {
            p = p "/" w[((i * 7 + j * 5) % 25) + 1]
        }
        printf "%d\t%010.2f\t%s/dir-%d\n", 1700000000 + i * 100, (i % 100) + 1, p, i
    }
}' > "$OUT/data/db.txt"

awk -v root="$OUT" 'BEGIN {
    split("git personal projects bcd compiler apps docs src tests vendor node_modules config cache build target media music photos downloads archive alpha beta gamma delta omega", w, " ");
    for (i = 0; i < 200; i++) {
        p = root "/real";
        for (j = 0; j < 3; j++) {
            p = p "/" w[((i * 3 + j * 5) % 25) + 1]
        }
        printf "%d\t%010.2f\t%s/dir-%d\n", 1700000000 + i * 7, (i % 50) + 1, p, i
        print p "/dir-" i > "/dev/stderr"
    }
}' > "$OUT/real-data/db.txt" 2> "$OUT/real-dirs.txt"
while IFS= read -r d; do
    mkdir -p "$d"
done < "$OUT/real-dirs.txt"
rm -f "$OUT/real-dirs.txt"
cp "$OUT/data/db.txt" "$OUT/add-baseline/db.txt"
cp "$OUT/data/db.txt" "$OUT/add-bcd/db.txt"

run_pair() {
    label=$1
    bcmd=$2
    tcmd=$3
    echo
    echo "== $label =="
    "$BBENCH" -r "$RUNS" -w "$WARMUP" -n baseline "$bcmd" -n bcd "$tcmd"
}

BASE_ENV="env $BASELINE_DATA_ENV=$OUT/data HOME=$OUT/home"
BCD_ENV="env BCD_DATA_DIR=$OUT/data HOME=$OUT/home"
BASE_REAL="env $BASELINE_DATA_ENV=$OUT/real-data HOME=$OUT/home"
BCD_REAL="env BCD_DATA_DIR=$OUT/real-data HOME=$OUT/home"
run_pair "query --all keyword" \
    "$BASE_ENV $BASELINE_BIN query --all personal dir" \
    "$BCD_ENV $BCD_BIN query --all personal dir"
run_pair "query --all keyword --score" \
    "$BASE_ENV $BASELINE_BIN query --all --score personal dir" \
    "$BCD_ENV $BCD_BIN query --all --score personal dir"
run_pair "query existing directories (200 entries)" \
    "$BASE_REAL $BASELINE_BIN query real dir" \
    "$BCD_REAL $BCD_BIN query real dir"
run_pair "add (20k entry database)" \
    "env $BASELINE_DATA_ENV=$OUT/add-baseline HOME=$OUT/home $BASELINE_BIN add $OUT/work/target-dir" \
    "env BCD_DATA_DIR=$OUT/add-bcd HOME=$OUT/home $BCD_BIN add $OUT/work/target-dir"
