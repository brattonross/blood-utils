#!/bin/sh
# Compare grepcompat (bgrep) with GNU grep; verifies sorted output parity and speed.
set -eu
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
BLOOD=${BLOOD:-blood}
RUNS=${RUNS:-11}
WARMUP=${WARMUP:-3}
WORK=${WORK:-${TMPDIR:-/tmp}/grepcompat-bench.$$}
cleanup() { rm -rf -- "$WORK"; }
trap cleanup EXIT INT TERM
mkdir -p "$WORK"
if [ -z "${GREPCOMPAT_BIN:-}" ]; then
    (cd "$SCRIPT_DIR" && "$BLOOD" build -o "$WORK/grepcompat" >/dev/null)
    GREPCOMPAT_BIN="$WORK/grepcompat"
fi
exec python3 - "$GREPCOMPAT_BIN" "$WORK" "$RUNS" "$WARMUP" <<'PY'
import os, shutil, statistics, subprocess, sys, time
gc, work, runs_s, warm_s = sys.argv[1:]
runs, warmup = int(runs_s), int(warm_s)
gnu = "/usr/bin/grep" if os.path.exists("/usr/bin/grep") else shutil.which("grep")
if not gnu:
    raise SystemExit("GNU grep not found on PATH")
root = os.path.join(work, "tree")
for d in ("a", "b", "c", "d"):
    os.makedirs(os.path.join(root, d), exist_ok=True)
for i in range(500):
    p = os.path.join(root, "abcd"[i % 4], f"f{i:04d}.txt")
    with open(p, "w") as f:
        for j in range(600):
            if (i * 7 + j) % 211 == 0:
                f.write(f"needle {i} filler text abcdefghijklmnopqrstuvwxyz\n")
            else:
                f.write("nothing here just filler text for the search corpus\n")
workloads = [
    ("-r -l needle", ["-r", "-l", "needle", "tree"]),
    ("-r -c needle", ["-r", "-c", "needle", "tree"]),
    ("-r -F -l needle", ["-r", "-F", "-l", "needle", "tree"]),
]
print(f"grepcompat: {gc}\ngrep: {gnu}\nruns={runs} warmup={warmup}\n")
print(f"{'workload':18} {'grep ms':>10} {'grepcompat ms':>13} {'speedup':>8}  parity")
def capture(bin_, args):
    r = subprocess.run([bin_, *args], cwd=work, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    return r.returncode, sorted(r.stdout.splitlines())
def timed(bin_, args):
    t0 = time.perf_counter_ns()
    r = subprocess.run([bin_, *args], cwd=work, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    dt = (time.perf_counter_ns() - t0) / 1e6
    if r.returncode != 0: raise SystemExit(f"FAIL rc={r.returncode}: {bin_} {args}")
    return dt
failed = False
for label, args in workloads:
    p1 = capture(gnu, args)
    p2 = capture(gc, args)
    parity = p1 == p2
    if not parity:
        print(f"{label:18} DIFFER")
        failed = True
        continue
    for _ in range(warmup):
        timed(gnu, args); timed(gc, args)
    tg, tm = [], []
    for i in range(runs):
        if i % 2 == 0:
            tg.append(timed(gnu, args)); tm.append(timed(gc, args))
        else:
            tm.append(timed(gc, args)); tg.append(timed(gnu, args))
    mg, mm = statistics.median(tg), statistics.median(tm)
    speed = mg / mm if mm else 0.0
    print(f"{label:18} {mg:10.3f} {mm:13.3f} {speed:7.2f}x  PASS")
    if speed <= 1.0: failed = True
if failed:
    print("\nFAIL: grepcompat must match sorted GNU grep output and be faster")
    sys.exit(1)
print("\nPASS: matching sorted output and faster than GNU grep")
PY
