# bman

```text
bman 0.1.0 — man page reader

usage: bman [options] [SECTION] NAME

options:
  -w, --where      print the page path instead of rendering it
  -h, --help       show this help
  -v, --version    show the version
```

## Build and test

```sh
blood check tools/bman
blood lint tools/bman
blood test tools/bman
blood build bman.main -o bman
```

Build and install from the workspace root with `./build.sh` or `./install.sh`.
