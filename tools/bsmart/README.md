# bsmart

```text
bsmart 0.1.0 — rootless drive information from sysfs

usage: bsmart [options] [DEVICE]

options:
      --scan       list detected drives in smartctl --scan format
  -h, --help       show this help
  -v, --version    show the version
```

## Build and test

```sh
blood check tools/bsmart
blood lint tools/bsmart
blood test tools/bsmart
blood build bsmart.main -o bsmart
```

Build and install from the workspace root with `./build.sh` or `./install.sh`.
