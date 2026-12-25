#!/bin/sh
set -eu
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/../.." && pwd)
BLOOD=${BLOOD:-blood}
WORK=${WORK:-$(mktemp -d "${TMPDIR:-/tmp}/findcompat-diff.XXXXXX")}
cleanup() { rm -rf -- "$WORK"; }
trap cleanup EXIT INT TERM
if [ -z "${FINDCOMPAT_BIN:-}" ]; then
    if [ "${USE_THORN:-0}" = 1 ]; then
        (cd "$ROOT" && thorn run -- blood build findcompat.main -o "$WORK/findcompat" >/dev/null)
    else
        (cd "$ROOT" && "$BLOOD" build findcompat.main -o "$WORK/findcompat" >/dev/null)
    fi
    FINDCOMPAT_BIN="$WORK/findcompat"
fi
python3 - "$FINDCOMPAT_BIN" "$WORK" <<'PY'
import os, shutil, subprocess, sys
fc, work = sys.argv[1:]
gnu = "/usr/bin/find"
if not os.path.exists(gnu):
    raise SystemExit(77)
if not shutil.which("bfd"):
    raise SystemExit(77)
root = os.path.join(work, "tree")
for d in ("", "sub", "skip"):
    os.makedirs(os.path.join(root, d), exist_ok=True)
files = {
    "a.txt": "alpha foo\nbeta bar\nfoo bar baz\nUPPER needle\n",
    "sub/b.txt": "foo in sub\nonly bar\nNEEDLE\n",
    "skip/c.txt": "alpha foo\nbeta bar\nfoo bar baz\nUPPER needle\n",
}
for rel, body in files.items():
    with open(os.path.join(root, rel), "w") as f:
        f.write(body)
os.symlink("a.txt", os.path.join(root, "link.txt"))
cases = [
    ["tree", "-type", "f"],
    ["tree", "-type", "f", "-name", "*.txt"],
    ["tree", "-type", "f", "-iname", "*.TXT"],
    ["tree", "-maxdepth", "2", "-type", "f"],
    ["tree", "-mindepth", "2", "-type", "f"],
    ["tree", "-type", "f,l"],
    ["tree", "-type", "f", "-not", "-name", "c.txt"],
    ["tree", "-type", "f", "-not", "-path", "*/skip/*"],
    ["tree", "-path", "*/skip/*"],
    ["tree", "-wholename", "*/sub/*"],
    ["tree", "-type", "f", "-name", "a*"],
    ["-L", "tree", "-type", "f"],
    ["tree", "-type", "f", "-print0"],
]
def capture(bin_, args):
    r = subprocess.run([bin_, *args], cwd=work, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    if "-print0" in args:
        lines = sorted(x for x in r.stdout.split(b"\0") if x)
    else:
        lines = sorted(r.stdout.splitlines())
    return r.returncode, lines
failed = False
for args in cases:
    expected = capture(gnu, args)
    actual = capture(fc, args)
    if expected != actual:
        print(f"DIFF findcompat {' '.join(args)}")
        print(f"  gnu:    rc={expected[0]} {expected[1][:4]}")
        print(f"  compat: rc={actual[0]} {actual[1][:4]}")
        failed = True
    else:
        print(f"ok findcompat {' '.join(args)}")
if failed:
    raise SystemExit(1)
print(f"PASS: {len(cases)} differential cases match GNU find")
PY
