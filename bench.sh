#!/bin/sh
# Benchmark beza against eza with output-parity verification.
# Usage: ./bench.sh [DIR ...]
# Default: a generated deterministic corpus. RUNS/WARMUP env override iteration counts.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
BLOOD=${BLOOD:-blood}
EZA=${EZA:-/usr/bin/eza}
RUNS=${RUNS:-21}
WARMUP=${WARMUP:-3}
WORK=${WORK:-${TMPDIR:-/tmp}/beza-bench.$$}

cleanup() { rm -rf -- "$WORK"; }
trap cleanup EXIT INT TERM

mkdir -p "$WORK"
if [ -z "${BEZA_BIN:-}" ]; then
    (cd "$SCRIPT_DIR" && "$BLOOD" build -o "$WORK/beza" >/dev/null)
    BEZA_BIN="$WORK/beza"
fi

exec python3 - "$BEZA_BIN" "$EZA" "$WORK/tree" "$RUNS" "$WARMUP" "$@" <<'PY'
import os
import random
import statistics
import subprocess
import sys
import time

beza, eza, tree, runs_s, warm_s, *dirs = sys.argv[1:]
runs = int(runs_s)
warmup = int(warm_s)
if dirs:
    targets = dirs
else:
    root = tree
    os.makedirs(root, exist_ok=True)
    rng = random.Random(20261225)
    exts = ["txt", "md", "rs", "go", "py", "zig", "json", "toml", "png", "zip", "sh", "blood", "lua", "c"]
    dirs_to_make = [root, os.path.join(root, "alpha"), os.path.join(root, "beta", "sub"), os.path.join(root, "gamma"), os.path.join(root, "empty"), os.path.join(root, ".hidden_dir")]
    for d in dirs_to_make:
        os.makedirs(d, exist_ok=True)
    for i in range(320):
        if i % 5 == 0:
            d = os.path.join(root, "alpha")
        elif i % 7 == 0:
            d = os.path.join(root, "beta", "sub")
        elif i % 11 == 0:
            d = os.path.join(root, "gamma")
        else:
            d = root
        name = f"file-{i:03d}.{rng.choice(exts)}"
        if i % 23 == 0:
            name = "." + name
        p = os.path.join(d, name)
        size = rng.choice([0, 1, 17, 999, 1500, 12345, 1048576])
        with open(p, "wb") as f:
            f.write(b"x" * size)
        os.chmod(p, rng.choice([0o644, 0o755, 0o600, 0o444]))
        t = rng.choice([1700000000, 1760000000, 1600000000, 1500000000])
        os.utime(p, (t, t))
    for name, target in [("link-ok", "file-001.md"), ("link-broken", "missing-target"), ("link-dir", "alpha")]:
        lp = os.path.join(root, name)
        if not os.path.lexists(lp):
            os.symlink(target, lp)
    os.chmod(os.path.join(root, "alpha"), 0o755)
    os.chmod(os.path.join(root, "gamma"), 0o700)
    targets = [root]

workloads = [
    ("grid -G -w 120", ["-G", "-w", "120", "--color=never", "."]),
    ("one-line -1a", ["-1a", "--color=never", "."]),
    ("long -l", ["-l", "--color=never", "."]),
    ("long -la", ["-la", "--color=never", "."]),
    ("tree -T", ["-T", "--color=never", "."]),
]

def capture(cmd, cwd):
    return subprocess.run(cmd, cwd=cwd, stdout=subprocess.PIPE, stderr=subprocess.PIPE)

def timed(cmd, cwd, devnull):
    t0 = time.perf_counter_ns()
    rc = subprocess.call(cmd, cwd=cwd, stdout=devnull, stderr=subprocess.DEVNULL)
    dt = (time.perf_counter_ns() - t0) / 1e6
    return dt, rc

failed = False
print(f"beza: {beza}\neza:  {eza}\nruns={runs} warmup={warmup}")
print()
print(f"{'target':34} {'workload':18} {'eza ms':>9} {'beza ms':>9} {'speedup':>8}  parity")
for target in targets:
    for label, args in workloads:
        a = capture([eza, *args], target)
        b = capture([beza, *args], target)
        parity = (a.returncode == b.returncode and a.stdout == b.stdout)
        if not parity:
            print(f"{target:34} {label:18} {'':>9} {'':>9} {'':>8}  DIFFER (eza={a.returncode} beza={b.returncode} bytes {len(a.stdout)}/{len(b.stdout)})")
            failed = True
            continue
        with open(os.devnull, "wb") as dn:
            for _ in range(warmup):
                subprocess.call([eza, *args], cwd=target, stdout=dn, stderr=subprocess.DEVNULL)
                subprocess.call([beza, *args], cwd=target, stdout=dn, stderr=subprocess.DEVNULL)
            ta, tb = [], []
            for i in range(runs):
                if i % 2 == 0:
                    d, rc = timed([eza, *args], target, dn)
                    if rc != 0: failed = True
                    ta.append(d)
                    d, rc = timed([beza, *args], target, dn)
                    if rc != 0: failed = True
                    tb.append(d)
                else:
                    d, rc = timed([beza, *args], target, dn)
                    if rc != 0: failed = True
                    tb.append(d)
                    d, rc = timed([eza, *args], target, dn)
                    if rc != 0: failed = True
                    ta.append(d)
        ma = statistics.median(ta)
        mb = statistics.median(tb)
        speed = ma / mb if mb > 0 else 0.0
        verdict = "PASS" if parity else "DIFFER"
        print(f"{target:34} {label:18} {ma:9.3f} {mb:9.3f} {speed:7.2f}x  {verdict}")
        if not parity or speed <= 1.0:
            failed = True

if failed:
    print("\nFAIL: beza must match eza output and be faster on every workload")
    sys.exit(1)
print("\nPASS: identical output and faster than eza on every workload")
PY
