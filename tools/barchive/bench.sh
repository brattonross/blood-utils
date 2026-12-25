#!/bin/sh
# Compare barchive extraction against system tar/unzip with tree-parity checks.
set -eu
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
BLOOD=${BLOOD:-blood}
BARCHIVE_BIN=${BARCHIVE_BIN:-}
RUNS=${RUNS:-11}
WARMUP=${WARMUP:-3}
WORK=${WORK:-${TMPDIR:-/tmp}/barchive-bench.$$}
cleanup() { rm -rf -- "$WORK"; }
trap cleanup EXIT INT TERM
mkdir -p "$WORK"
if [ -z "$BARCHIVE_BIN" ]; then
    (cd "$SCRIPT_DIR" && "$BLOOD" build -o "$WORK/barchive" >/dev/null)
    BARCHIVE_BIN="$WORK/barchive"
fi
exec python3 - "$BARCHIVE_BIN" "$WORK" "$RUNS" "$WARMUP" <<'PY'
import hashlib, os, random, shutil, stat, subprocess, sys, time
barchive, work, runs_s, warm_s = sys.argv[1:]
SYS_TAR, SYS_UNZIP = "/usr/bin/tar", "/usr/bin/unzip"
SYS_ZIP = shutil.which("zip") or "/usr/bin/zip"
runs, warmup = int(runs_s), int(warm_s)
src = os.path.join(work, "tree")
os.makedirs(os.path.join(src, "sub", "dir"), exist_ok=True)
rng = random.Random(20261225)
for i in range(160):
    d = src + (("/sub/dir" if i % 5 == 0 else "/sub" if i % 3 == 0 else ""))
    p = f"{d}/file-{i:03d}.txt"
    with open(p, "w") as f:
        f.write((f"line {i} filler text\n") * (20 + i % 30))
    os.chmod(p, 0o644 if i % 7 else 0o755)
with open(os.path.join(src, "big.log"), "w") as f:
    for i in range(4000):
        f.write(f"2026-12-25T12:00:{i % 60:02d} INFO request id={i} path=/api/v1/items ok\n")
os.symlink("big.log", os.path.join(src, "link"))
os.symlink("../big.log", os.path.join(src, "sub", "up"))
os.chmod(os.path.join(src, "sub"), 0o755)

archives = {}
def make(name, cmd):
    p = os.path.join(work, name)
    subprocess.run(cmd, cwd=src, check=True)
    archives[name] = p
make("bench.tar.gz", [SYS_TAR, "-czf", "../bench.tar.gz", "."])
make("bench.tar.xz", [SYS_TAR, "-cJf", "../bench.tar.xz", "."])
make("bench.zip", [SYS_ZIP, "-qry", "../bench.zip", "."])

def tree_state(root):
    out = {}
    for d, dirs, files in os.walk(root):
        for n in dirs + files:
            p = os.path.join(d, n)
            rel = os.path.relpath(p, root)
            st = os.lstat(p)
            if stat.S_ISLNK(st.st_mode):
                out[rel] = ("link", os.readlink(p))
            elif stat.S_ISDIR(st.st_mode):
                out[rel] = ("dir", 0)
            else:
                h = hashlib.sha256()
                with open(p, "rb") as f:
                    for chunk in iter(lambda: f.read(65536), b""):
                        h.update(chunk)
                out[rel] = ("file", h.hexdigest(), stat.S_IMODE(st.st_mode))
    return out

def sys_cmd(kind, archive, out):
    if kind == "tar":
        return [SYS_TAR, "-xf", archive, "-C", out]
    return [SYS_UNZIP, "-q", archive, "-d", out]

def my_cmd(kind, archive, out):
    if kind == "tar":
        return [barchive, "tar", "-xf", archive, "-C", out]
    return [barchive, "unzip", "-d", out, archive]

def prep_out(out):
    shutil.rmtree(out, ignore_errors=True)
    os.makedirs(out, exist_ok=True)

def timed(cmd):
    t0 = time.perf_counter_ns()
    r = subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    dt = (time.perf_counter_ns() - t0) / 1e6
    if r.returncode != 0:
        raise SystemExit(f"FAIL rc={r.returncode}: {' '.join(cmd)}")
    return dt

workloads = [("tar.gz extract", "tar", archives["bench.tar.gz"]), ("tar.xz extract", "tar", archives["bench.tar.xz"]), ("zip extract", "zip", archives["bench.zip"])]
print(f"barchive: {barchive}\nruns={runs} warmup={warmup}\n")
print(f"{'workload':18} {'system ms':>10} {'barchive ms':>11} {'speedup':>8}  parity")
failed = False
for label, kind, archive in workloads:
    out_sys = os.path.join(work, "out_sys")
    out_my = os.path.join(work, "out_my")
    prep_out(out_sys); subprocess.run(sys_cmd(kind, archive, out_sys), check=True)
    prep_out(out_my); subprocess.run(my_cmd(kind, archive, out_my), check=True)
    parity = tree_state(out_sys) == tree_state(out_my)
    if not parity:
        print(f"{label:18} DIFFER")
        failed = True
        continue
    for _ in range(warmup):
        prep_out(out_sys); timed(sys_cmd(kind, archive, out_sys))
        prep_out(out_my); timed(my_cmd(kind, archive, out_my))
    ts, tm = [], []
    for i in range(runs):
        order = [("sys", ts, out_sys), ("my", tm, out_my)]
        if i % 2: order.reverse()
        for which, bucket, outdir in order:
            prep_out(outdir)
            cmd = sys_cmd(kind, archive, outdir) if which == "sys" else my_cmd(kind, archive, outdir)
            bucket.append(timed(cmd))
    ms, mm = sorted(ts)[len(ts)//2], sorted(tm)[len(tm)//2]
    speed = ms / mm if mm else 0.0
    print(f"{label:18} {ms:10.3f} {mm:11.3f} {speed:7.2f}x  {'PASS' if parity else 'DIFFER'}")
    if speed <= 1.0: failed = True
if failed:
    print("\nFAIL: barchive must match extracted trees and be faster")
    sys.exit(1)
print("\nPASS: identical extracted trees and faster than system tools")
PY
