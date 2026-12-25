# blood-utils

Personal collection of pure-Blood CLI rewrites, as a single Blood workspace.

| Tool | What it is |
|---|---|
| [`barchive`](tools/barchive/) | `tar`/`unzip` replacement for extraction, listing, and creation |
| [`bdirenv`](tools/bdirenv/) | Minimal direnv-style environment switcher for fish, bash, and zsh |
| [`beza`](tools/beza/) | Small `eza`/`ls` replacement |
| [`bfetch`](tools/bfetch/) | Small fastfetch-style system summary |
| [`findcompat`](tools/findcompat/) | GNU `find` front-end that execs `bfd` and falls back for unsupported expressions |
| [`grepcompat`](tools/grepcompat/) | GNU `grep` flag and BRE pattern front-end that execs `bgrep` |
| [`transfusion`](tools/transfusion/) | `tf`, a directory jumper inspired by zoxide |

Each tool's `README.md` covers its CLI, shell setup, tests, and benchmarks. All commands
below run from the repository root; the workspace shares one `.blood` store.

## Build and test

```sh
blood load .
./check.sh
blood check tools/<tool>
blood lint tools/<tool>
blood test tools/<tool>
blood build <tool>.main -o <tool>
```

`./check.sh` runs `blood check`, `blood lint`, and `blood test` for every workspace member;
set `USE_THORN=1` to run the same checks through Thorn with the pinned compiler.
`transfusion` builds `tf`: `blood build transfusion.main -o tf`.

## Thorn (optional)

[Thorn](https://github.com/anomalyco/thorn) 0.3 or newer can pin the Blood compiler through
[`project.js`](project.js) and [`thorn.lock`](thorn.lock):

```sh
thorn run -- blood load .
thorn run -- blood test tools/<tool>
thorn run -- blood build <tool>.main -o <tool>
USE_THORN=1 ./check.sh
```

[`blood-bin.js`](blood-bin.js) unpacks the Blood 0.0.23 release compiler unchanged and
wraps it so native builds find Clang in the usual system locations when `BLOOD_CC` is
unset; `blood test --engine vm` works without Clang. The registry `blood-bin` recipe is
not used here because Thorn's RPATH relocation changes the executable hash Blood uses to
validate its bundled `std-store`.

`findcompat` and `grepcompat` exec `bfd` and `bgrep` from `PATH` (exiting 127 when the
helper is missing) and exit 2 for unsupported expressions, so `blood-tools` shims can fall
back to GNU `find`/`grep`.

## License

MIT; see [`LICENSE`](LICENSE).
