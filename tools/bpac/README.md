# bpac

```text
bpac 0.1.0 — fast package dependency tools

usage: bpac tree [options] <package>
       bpac updates [options]
       bpac vercmp <ver1> <ver2>
       bpac --version

tree options:
  -a, --ascii          use ASCII tree characters
  -d, --depth N        limit recursion depth (-1 for unlimited)
  -l, --linear         linear output
  -r, --reverse        list packages that depend on the named package
  -u, --unique         show each package once (implies -l)
  -b, --dbpath PATH    alternate pacman database root
updates options:
      --sync-dir PATH  pacman sync database directory
      --config PATH    pacman configuration file
  -h, --help           show this help
  -v, --version        show the version
```

## Build and test

```sh
blood check tools/bpac
blood lint tools/bpac
blood test tools/bpac
blood build bpac.main -o bpac
```

Build and install from the workspace root with `./build.sh` or `./install.sh`.
