#!/bin/sh
set -eu
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/../.." && pwd)
BLOOD=${BLOOD:-blood}
WORK=${WORK:-$(mktemp -d "${TMPDIR:-/tmp}/grepcompat-diff.XXXXXX")}
cleanup() { rm -rf -- "$WORK"; }
trap cleanup EXIT INT TERM
if [ -z "${GREPCOMPAT_BIN:-}" ]; then
    if [ "${USE_THORN:-0}" = 1 ]; then
        (cd "$ROOT" && thorn run -- blood build grepcompat.main -o "$WORK/grepcompat" >/dev/null)
    else
        (cd "$ROOT" && "$BLOOD" build grepcompat.main -o "$WORK/grepcompat" >/dev/null)
    fi
    GREPCOMPAT_BIN="$WORK/grepcompat"
fi
python3 - "$GREPCOMPAT_BIN" "$WORK" <<'PY'
import os, shutil, subprocess, sys
gc, work = sys.argv[1:]
gnu = "/usr/bin/grep"
if not os.path.exists(gnu):
    raise SystemExit(77)
if not shutil.which("bgrep"):
    raise SystemExit(77)
root = os.path.join(work, "tree")
os.makedirs(os.path.join(root, "sub"), exist_ok=True)
os.makedirs(os.path.join(root, "skip"), exist_ok=True)
files = {
    "a.txt": "alpha foo\nbeta bar\nfoo bar baz\nUPPER needle\n",
    "sub/b.txt": "foo in sub\nonly bar\nNEEDLE\n",
    "skip/c.txt": "alpha foo\nbeta bar\nfoo bar baz\nUPPER needle\n",
}
for rel, body in files.items():
    with open(os.path.join(root, rel), "w") as f:
        f.write(body)
with open(os.path.join(work, "patterns.txt"), "w") as f:
    f.write("foo\nbar\n")
cases = [
    ["-r", "foo", "tree"],
    ["-r", "-n", "foo", "tree"],
    ["-r", "-l", "foo", "tree"],
    ["-r", "-c", "foo", "tree"],
    ["-r", "-F", "foo", "tree"],
    ["-r", "-i", "needle", "tree"],
    ["-r", "-v", "foo", "tree"],
    ["-r", "-E", "foo|bar", "tree"],
    ["-r", "-E", "foo|bar", "--include", "*.txt", "tree"],
    ["-r", "-G", "foo\\|bar", "tree"],
    ["-r", "-L", "needle", "tree"],
    ["-A", "1", "foo", "tree/a.txt"],
    ["-B", "1", "foo", "tree/a.txt"],
    ["-C", "1", "foo", "tree/a.txt"],
    ["-o", "foo", "tree/a.txt"],
    ["-r", "--exclude-dir", "skip", "foo", "tree"],
    ["-e", "foo", "-e", "bar", "tree/a.txt"],
    ["-r", "-e", "foo", "-e", "bar", "tree"],
    ["--regexp", "foo", "tree/a.txt"],
    ["-f", "patterns.txt", "tree/a.txt"],
    ["-r", "-f", "patterns.txt", "--include", "*.txt", "tree"],
    ["--null-data", "foo", "tree/a.txt"],
    ["-G", "\\(foo\\|bar\\)", "tree/a.txt"],
    ["-G", "fo\\{1,3\\}", "tree/a.txt"],
    ["-n", "foo", "tree/a.txt"],
    ["-i", "needle", "tree/a.txt"],
    ["-c", "foo", "tree/a.txt"],
    ["-l", "foo", "tree/a.txt"],
    ["-F", "foo", "tree/a.txt"],
    ["-E", "foo|bar", "tree/a.txt"],
    ["-w", "foo", "tree/a.txt"],
    ["-h", "foo", "tree/a.txt"],
    ["-q", "foo", "tree/a.txt"],
]
def capture(bin_, args):
    r = subprocess.run([bin_, *args], cwd=work, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    return r.returncode, sorted(r.stdout.splitlines())
failed = False
for args in cases:
    expected = capture(gnu, args)
    actual = capture(gc, args)
    if expected != actual:
        print(f"DIFF grepcompat {' '.join(args)}")
        print(f"  gnu:    rc={expected[0]} {expected[1][:4]}")
        print(f"  compat: rc={actual[0]} {actual[1][:4]}")
        failed = True
    else:
        print(f"ok grepcompat {' '.join(args)}")
if failed:
    raise SystemExit(1)
print(f"PASS: {len(cases)} differential cases match GNU grep")
PY
