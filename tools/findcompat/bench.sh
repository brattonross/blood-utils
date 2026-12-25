#!/bin/sh
# Compare findcompat (bfd) with GNU find; verifies sorted output parity and speed.
set -eu
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
BLOOD=${BLOOD:-blood}
RUNS=${RUNS:-11}
WARMUP=${WARMUP:-3}
WORK=${WORK:-${TMPDIR:-/tmp}/findcompat-bench.$$}
cleanup() { rm -rf -- "$WORK"; }
trap cleanup EXIT INT TERM
mkdir -p "$WORK"
if [ -z "${FINDCOMPAT_BIN:-}" ]; then
    (cd "$SCRIPT_DIR" && "$BLOOD" build -o "$WORK/findcompat" >/dev/null)
    FINDCOMPAT_BIN="$WORK/findcompat"
fi
exec python3 - "$FINDCOMPAT_BIN" "$WORK" "$RUNS" "$WARMUP" <<'PY'
import os, shutil, statistics, subprocess, sys, time
fc, work, runs_s, warm_s = sys.argv[1:]
runs, warmup = int(runs_s), int(warm_s)
gnu = "/usr/bin/find" if os.path.exists("/usr/bin/find") else shutil.which("find")
if not gnu:
    raise SystemExit("GNU find not found on PATH")
if not shutil.which("bfd") and not os.path.exists("/home/ross/.local/bin/bfd"):
    raise SystemExit("bfd not found on PATH")
root = os.path.join(work, "tree")
for d in ("a", "b", "c", "d"):
    os.makedirs(os.path.join(root, d), exist_ok=True)
for i in range(8000):
    p = os.path.join(root, "abcd"[i % 4], f"f{i:04d}.txt")
    with open(p, "w") as f:
        f.write("x\n")
workloads = [
    ("-type f -name '*.txt'", ["tree", "-type", "f", "-name", "*.txt"]),
    ("-iname '*.TXT'", ["tree", "-iname", "*.TXT"]),
    ("-maxdepth 2 -type f", ["tree", "-maxdepth", "2", "-type", "f", "-name", "f01*"]),
]
print(f"findcompat: {fc}\nfind: {gnu}\nruns={runs} warmup={warmup}\n")
print(f"{'workload':24} {'find ms':>10} {'findcompat ms':>15} {'speedup':>8}  parity")
def capture(bin_, args):
    r = subprocess.run([bin_, *args], cwd=work, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    lines = sorted(line.rstrip(b"/") or line for line in r.stdout.splitlines())
    return r.returncode, lines
def timed(bin_, args):
    t0 = time.perf_counter_ns()
    r = subprocess.run([bin_, *args], cwd=work, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    dt = (time.perf_counter_ns() - t0) / 1e6
    if r.returncode != 0: raise SystemExit(f"FAIL rc={r.returncode}: {bin_} {args}")
    return dt
failed = False
for label, args in workloads:
    p1 = capture(gnu, args)
    p2 = capture(fc, args)
    parity = p1 == p2
    if not parity:
        print(f"{label:24} DIFFER")
        failed = True
        continue
    for _ in range(warmup):
        timed(gnu, args); timed(fc, args)
    tg, tm = [], []
    for i in range(runs):
        if i % 2 == 0:
            tg.append(timed(gnu, args)); tm.append(timed(fc, args))
        else:
            tm.append(timed(fc, args)); tg.append(timed(gnu, args))
    mg, mm = statistics.median(tg), statistics.median(tm)
    speed = mg / mm if mm else 0.0
    print(f"{label:24} {mg:10.3f} {mm:15.3f} {speed:7.2f}x  PASS")
    if speed <= 1.0: failed = True
if failed:
    print("\nFAIL: findcompat must match sorted GNU find output and be faster")
    sys.exit(1)
print("\nPASS: matching sorted output and faster than GNU find")
PY
