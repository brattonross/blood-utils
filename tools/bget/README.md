# bget

```text
bget 0.1.0 — HTTP/HTTPS file downloader

usage: bget [options] URL

options:
  -O, --output-document FILE   write body to FILE ('-' for stdout)
  -q, --quiet                  suppress progress output
      --timeout-ms N           overall timeout in milliseconds (0 = default)
  -h, --help                   show this help
  -v, --version                show the version
```

## Build and test

```sh
blood check tools/bget
blood lint tools/bget
blood test tools/bget
blood build bget.main -o bget
```

Build and install from the workspace root with `./build.sh` or `./install.sh`.
