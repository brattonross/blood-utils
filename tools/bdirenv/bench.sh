#!/bin/sh
# Compare bdirenv hook loading against direnv export; verifies exported values and speed.
set -eu
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
BLOOD=${BLOOD:-blood}
RUNS=${RUNS:-15}
WARMUP=${WARMUP:-3}
WORK=${WORK:-${TMPDIR:-/tmp}/bdirenv-bench.$$}
cleanup() { rm -rf -- "$WORK"; }
trap cleanup EXIT INT TERM
mkdir -p "$WORK"
if [ -z "${BDIRENV_BIN:-}" ]; then
    (cd "$SCRIPT_DIR" && "$BLOOD" build -o "$WORK/bdirenv" >/dev/null)
    BDIRENV_BIN="$WORK/bdirenv"
fi
exec python3 - "$BDIRENV_BIN" "$WORK" "$RUNS" "$WARMUP" <<'PY'
import os, shutil, statistics, subprocess, sys, time
bdirenv, work, runs_s, warm_s = sys.argv[1:]
runs, warmup = int(runs_s), int(warm_s)
direnv = shutil.which("direnv")
fish = shutil.which("fish")
if not direnv or not fish:
    raise SystemExit("direnv and fish are required for this benchmark")
proj = os.path.join(work, "proj")
os.makedirs(os.path.join(proj, "bin"), exist_ok=True)
with open(os.path.join(proj, ".envrc"), "w") as f:
    f.write("export FOO=bar\nexport BAZ='hello world'\nexport PATH=\"$PWD/bin:$PATH\"\n")

base = os.environ.copy()
b_env = base.copy()
b_env["BDIRENV_DATA_DIR"] = os.path.join(work, "bdata")
b_env["BDIRENV_STATE_DIR"] = os.path.join(work, "bstate")
d_env = base.copy()
d_env["XDG_DATA_HOME"] = os.path.join(work, "ddata")
d_env["XDG_CONFIG_HOME"] = os.path.join(work, "dconfig")
d_env["XDG_CACHE_HOME"] = os.path.join(work, "dcache")
d_env.pop("DIRENV_DIFF", None)
d_env.pop("DIRENV_DIR", None)
d_env.pop("DIRENV_FILE", None)
d_env.pop("DIRENV_WATCHES", None)
for k in ("DIRENV_DIFF", "DIRENV_DIR", "DIRENV_FILE", "DIRENV_WATCHES"):
    b_env.pop(k, None)

# Allow in both tools.
r = subprocess.run([bdirenv, "allow", "."], cwd=proj, env=b_env, capture_output=True, text=True)
if r.returncode != 0:
    raise SystemExit(f"bdirenv allow failed: {r.stderr}")
r = subprocess.run([direnv, "allow", "."], cwd=proj, env=d_env, capture_output=True, text=True)
if r.returncode != 0:
    raise SystemExit(f"direnv allow failed: {r.stderr}")

def eprint(*a): print(*a, file=sys.stderr)
def check_fish_bdirenv():
    state = os.path.join(work, "check_state")
    shutil.rmtree(state, ignore_errors=True)
    env = b_env.copy(); env["BDIRENV_STATE_DIR"] = state
    hook = subprocess.run([bdirenv, "hook", "exec", "--session", "check"], cwd=proj, env=env, capture_output=True, text=True)
    script = hook.stdout + '\nprintf "%s|%s|" $FOO $BAZ\nstring match -q "*/proj/bin*" "$PATH"; echo $status\n'
    r = subprocess.run([fish, "-c", script], cwd=proj, env=env, capture_output=True, text=True)
    return r.returncode, r.stdout.strip(), r.stderr

def check_fish_direnv():
    env = d_env.copy()
    out = subprocess.run([direnv, "export", "fish"], cwd=proj, env=env, capture_output=True, text=True)
    if out.returncode != 0:
        return out.returncode, out.stdout, out.stderr
    script = out.stdout + '\nprintf "%s|%s|" $FOO $BAZ\nstring match -q "*/proj/bin*" "$PATH"; echo $status\n'
    r = subprocess.run([fish, "-c", script], cwd=proj, env=env, capture_output=True, text=True)
    return r.returncode, r.stdout.strip(), r.stderr

b_rc, b_out, b_err = check_fish_bdirenv()
d_rc, d_out, d_err = check_fish_direnv()
if b_rc != 0 or d_rc != 0 or b_out != d_out or not b_out.endswith("|0"):
    raise SystemExit(f"env parity failed: bdirenv=({b_rc},{b_out!r}) direnv=({d_rc},{d_out!r})")

def timed_bdirenv(i):
    env = b_env.copy()
    env["BDIRENV_STATE_DIR"] = os.path.join(work, f"state_{i % 8}")
    cmd = [bdirenv, "hook", "exec", "--session", f"s{i}"]
    t0 = time.perf_counter_ns()
    r = subprocess.run(cmd, cwd=proj, env=env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    dt = (time.perf_counter_ns() - t0) / 1e6
    if r.returncode != 0: raise SystemExit("bdirenv failed")
    return dt

def timed_direnv(i):
    env = d_env.copy()
    for k in ("DIRENV_DIFF", "DIRENV_DIR", "DIRENV_FILE", "DIRENV_WATCHES"):
        env.pop(k, None)
    t0 = time.perf_counter_ns()
    r = subprocess.run([direnv, "export", "fish"], cwd=proj, env=env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    dt = (time.perf_counter_ns() - t0) / 1e6
    if r.returncode != 0: raise SystemExit("direnv failed")
    return dt

for i in range(warmup):
    timed_bdirenv(1000 + i); timed_direnv(1000 + i)
tb, td = [], []
for i in range(runs):
    if i % 2 == 0:
        tb.append(timed_bdirenv(i)); td.append(timed_direnv(i))
    else:
        td.append(timed_direnv(i)); tb.append(timed_bdirenv(i))
mb, md = statistics.median(tb), statistics.median(td)
speed = md / mb if mb else 0.0
print(f"bdirenv: {bdirenv}\ndirenv: {direnv}\nruns={runs} warmup={warmup}\n")
print(f"{'workload':18} {'direnv ms':>10} {'bdirenv ms':>11} {'speedup':>8}  parity")
print(f"{'hook env load':18} {md:10.3f} {mb:11.3f} {speed:7.2f}x  PASS ({b_out})")
if speed <= 1.0:
    print("\nFAIL: bdirenv must be faster than direnv")
    sys.exit(1)
print("\nPASS: same exported env and faster than direnv")
PY
