# bview

```text
bview 0.1.0 — text-mode PDF reader

usage: bview [options] FILE.pdf

options:
  -p, --page N       print only page N (1-based)
  -s, --search TEXT  print matching lines with page numbers
  -i, --info         print the page count and exit
  -r, --raw          print extracted text exactly (default)
  -h, --help         show this help
  -v, --version      show the version
```

This is a text-mode PDF reader; it is not a graphical PDF viewer.

## Build and test

```sh
blood check tools/bview
blood lint tools/bview
blood test tools/bview
blood build bview.main -o bview
```

Build and install from the workspace root with `./build.sh` or `./install.sh`.
