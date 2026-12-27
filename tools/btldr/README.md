# btldr

```text
btldr 0.1.0 — fast tldr pages client

usage: btldr [options] <command>...

options:
  -f, --render FILE        render a specific markdown page
  -l, --list               list all page names
  -p, --platform NAME      search platform first (repeatable)
      --pages-dir DIR      pages root (default: tealdeer cache pages.en)
  -r, --raw                print raw markdown
      --short-options      show short option aliases
      --long-options       show long option aliases (default)
      --color WHEN         accept always/auto/never (output stays plain)
  -q, --quiet              suppress informational messages
      --version            show the version
  -h, --help               show this help
```

## Build and test

```sh
blood check tools/btldr
blood lint tools/btldr
blood test tools/btldr
blood build btldr.main -o btldr
```

Build and install from the workspace root with `./build.sh` or `./install.sh`.
