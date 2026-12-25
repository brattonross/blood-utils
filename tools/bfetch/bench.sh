#!/bin/sh
# Compare bfetch against fastfetch; verifies output sanity and requires bfetch to be faster.
set -eu
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
BLOOD=${BLOOD:-blood}
RUNS=${RUNS:-15}
WARMUP=${WARMUP:-3}
WORK=${WORK:-${TMPDIR:-/tmp}/bfetch-bench.$$}
cleanup() { rm -rf -- "$WORK"; }
trap cleanup EXIT INT TERM
mkdir -p "$WORK"
if [ -z "${BFETCH_BIN:-}" ]; then
    (cd "$SCRIPT_DIR" && "$BLOOD" build -o "$WORK/bfetch" >/dev/null)
    BFETCH_BIN="$WORK/bfetch"
fi
exec python3 - "$BFETCH_BIN" "$RUNS" "$WARMUP" <<'PY'
import json, os, shutil, statistics, subprocess, sys, time
bfetch, runs_s, warm_s = sys.argv[1:]
runs, warmup = int(runs_s), int(warm_s)
ff = shutil.which("fastfetch")
if not ff:
    raise SystemExit("fastfetch not found on PATH")
def run_capture(cmd):
    return subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
def validate_json(text):
    d = json.loads(text)
    for k in ("os", "host", "kernel"):
        if k not in d:
            raise SystemExit(f"json missing {k}")
def validate_plain(text):
    if "OS:" not in text and "os" not in text:
        # Some minimal hosts may omit OS; require at least two key/value lines.
        if sum(1 for line in text.splitlines() if ":" in line) < 2:
            raise SystemExit("plain output looks empty/invalid")
my_plain = run_capture([bfetch, "--plain"])
my_json = run_capture([bfetch, "--json"])
if my_plain.returncode != 0 or my_json.returncode != 0:
    raise SystemExit("bfetch failed")
validate_plain(my_plain.stdout.decode("utf-8", "replace"))
validate_json(my_json.stdout)
ff_out = run_capture([ff, "--pipe", "--logo", "none"])
if ff_out.returncode != 0 or not ff_out.stdout.strip():
    raise SystemExit("fastfetch failed")
print(f"bfetch: {bfetch}\nfastfetch: {ff}\nruns={runs} warmup={warmup}\n")
print(f"{'workload':16} {'fastfetch ms':>12} {'bfetch ms':>10} {'speedup':>8}  checks")
def timed(cmd, out=subprocess.DEVNULL):
    t0 = time.perf_counter_ns()
    r = subprocess.run(cmd, stdout=out, stderr=subprocess.DEVNULL)
    dt = (time.perf_counter_ns() - t0) / 1e6
    if r.returncode != 0: raise SystemExit(f"FAIL rc={r.returncode}: {cmd}")
    return dt
failed = False
for label, my_cmd, ff_cmd in [
    ("plain", [bfetch, "--plain"], [ff, "--pipe", "--logo", "none"]),
    ("json", [bfetch, "--json"], None),
]:
    if ff_cmd is None:
        # fastfetch JSON uses a different schema; compare cold startup to its plain output,
        # keeping bfetch's JSON validity/parity check separate.
        ff_cmd = [ff, "--pipe", "--logo", "none"]
    for _ in range(warmup):
        timed(my_cmd); timed(ff_cmd)
    tm, tf = [], []
    for i in range(runs):
        order = [("my", my_cmd, tm), ("ff", ff_cmd, tf)]
        if i % 2: order.reverse()
        for _, cmd, bucket in order:
            bucket.append(timed(cmd))
    mm, mf = statistics.median(tm), statistics.median(tf)
    speed = mf / mm if mm else 0.0
    print(f"{label:16} {mf:12.3f} {mm:10.3f} {speed:7.2f}x  {'PASS' if speed > 1.0 else 'FAIL'}")
    if speed <= 1.0: failed = True
if failed:
    print("\nFAIL: bfetch must be faster than fastfetch")
    sys.exit(1)
print("\nPASS: valid output and faster than fastfetch")
PY
