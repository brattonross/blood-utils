# bfm

```text
bfm 0.1.0 — terminal file manager

usage: bfm [options] [PATH]

options:
      --hidden         show hidden entries
  -h, --help           show this help
  -v, --version        show the version

keys:
  j/k or Up/Down move     Enter or l open directory / file
  h/Backspace/Left parent  g/G first/last      PgUp/PgDn page
  / filter                . toggle hidden      r reload
  o open with xdg-open    q quit
```

## Build and test

```sh
blood check tools/bfm
blood lint tools/bfm
blood test tools/bfm
blood build bfm.main -o bfm
```

Build and install from the workspace root with `./build.sh` or `./install.sh`.
