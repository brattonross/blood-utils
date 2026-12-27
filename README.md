# blood-utils

Personal collection of pure-Blood CLI tools and rewrites, as a single Blood workspace.

| Tool | What it is |
|---|---|
| [`barchive`](tools/barchive/) | `tar`/`zip`/`unzip` replacement for creation, extraction, and listing |
| [`bdirenv`](tools/bdirenv/) | Minimal direnv-style environment switcher for fish, bash, and zsh |
| [`bdmi`](tools/bdmi/) | Rootless SMBIOS/DMI reader compatible with `dmidecode -s` |
| [`beza`](tools/beza/) | Small `eza`/`ls` replacement |
| [`bfetch`](tools/bfetch/) | Small fastfetch-style system summary |
| [`bfm`](tools/bfm/) | Terminal file manager |
| [`bfw`](tools/bfw/) | Compile simple firewall rules to nftables |
| [`bget`](tools/bget/) | HTTP/HTTPS file downloader |
| [`bload`](tools/bload/) | Systemd zram generator configuration tool |
| [`bman`](tools/bman/) | Man page reader |
| [`bpac`](tools/bpac/) | Package dependency tree, update check, and version comparison helpers |
| [`bsmart`](tools/bsmart/) | Rootless drive information from sysfs |
| [`btimer`](tools/btimer/) | Countdown timer and stopwatch |
| [`btldr`](tools/btldr/) | Fast `tldr` pages client |
| [`btorrent`](tools/btorrent/) | BitTorrent torrent inspector and piece verifier |
| [`bview`](tools/bview/) | Text-mode PDF reader |
| [`findcompat`](tools/findcompat/) | GNU `find` front-end that execs `bfd` and falls back for unsupported expressions |
| [`grepcompat`](tools/grepcompat/) | GNU `grep` flag and BRE pattern front-end that execs `bgrep` |
| [`bcd`](tools/bcd/) | `bcd`, a directory jumper inspired by zoxide |

Each tool's `README.md` covers its CLI, shell setup, tests, and benchmarks where present. All commands
below run from the repository root; the workspace shares one `.blood` store.

## Build and test

```sh
blood load .
./check.sh
./build.sh
./install.sh
blood check tools/<tool>
blood lint tools/<tool>
blood test tools/<tool>
blood build <tool>.main -o <tool>
```

`./check.sh` runs `blood check`, `blood lint`, and `blood test` for every workspace member,
then runs the `findcompat`/`grepcompat` differential scripts against GNU `find`/`grep`
(skipped when `bfd`/`bgrep` is not installed) and a CLI smoke check (`./smoke.sh`).
`./build.sh` builds all nineteen binaries into
`./bin` (`OUTDIR` overrides); `./install.sh` builds and installs them plus the compatibility
wrappers in `wrappers/` into `~/.local/bin` (`BINDIR` overrides); `./bench-all.sh` runs every
tool benchmark whose reference binary is installed (bcd needs `BBENCH`,
`BASELINE_BIN` and `BASELINE_DATA_ENV`). Set `USE_THORN=1` on `check.sh`, `build.sh` or
`install.sh` to use Thorn with the pinned compiler. `bcd` builds `bcd`:
`blood build bcd.main -o bcd`.

The compatibility wrappers resolve sibling Blood binaries from the wrapper's own directory
(falling back to `PATH`) and resolve system fallbacks from `PATH` and the standard system
locations. They forward historical command names (`man`, `yazi`, `tldr`, `dmidecode`,
`pactree`, `checkupdates`, `vercmp`, `fastfetch`, `qs ipc call`, and the old `tf` name) to
the Blood tools and fall back to the system commands for unsupported invocations:

- `man` only routes simple page lookups and `-w`/`--where` to `bman`; other options, help,
  version, and unsupported invocation shapes go to system `man`.
- `yazi` only routes no arguments or an existing directory to `bfm`; files, options, and
  other arguments go to system `yazi`.
- `dmidecode` routes `-s`/`--string` (including `--string=FIELD`, `-q` combinations, and
  attached `-sFIELD`) to `bdmi`, falling back to system `dmidecode` if `bdmi` cannot answer.
- `tldr` and `pactree` use `btldr`/`bpac` for their supported modes and fall back to the
  system commands for unsupported flags, help/version, and invalid arity.
- `checkupdates` only uses `bpac updates` for plain invocations and `--sync-dir`/`--config`;
  all other flags go to system `checkupdates`. `vercmp` uses `bpac vercmp` only for two
  non-option version arguments.
- `fastfetch` with no arguments uses `bfetch`; arguments go to system `fastfetch`.
- `qs ipc call ...` uses `bshell` from the sibling directory or `PATH` and falls back to
  system `qs` with the original arguments.
- The `tf` wrapper forwards `bcd` subcommands; interactive `z`/`tf` jumper functions are
  provided by the shell setup (`bcd init` and the fish aliases).

## Requirements

- [Blood](https://github.com/anomalyco/blood) 0.0.25 (or Thorn 0.3+ with `USE_THORN=1`)
- Clang 16+ for native builds/tests (`BLOOD_CC` overrides the Clang path)
- `liblzma` development library for `barchive`'s xz FFI
- `bfd` and `bgrep` on `PATH` for `findcompat`/`grepcompat` and their differential tests
- Python 3 for benchmarks and differential scripts

## Updating Blood

The compiler version is pinned in three places: `package.lock` (workspace dependency tag),
`blood-bin.js` (Thorn release download) and `thorn.lock` (archive hashes). Bump all three
together and run `thorn lock` after editing `blood-bin.js`.

## Thorn (optional)

[Thorn](https://github.com/anomalyco/thorn) 0.3 or newer can pin the Blood compiler through
[`project.js`](project.js) and [`thorn.lock`](thorn.lock):

```sh
thorn run -- blood load .
thorn run -- blood test tools/<tool>
thorn run -- blood build <tool>.main -o <tool>
USE_THORN=1 ./check.sh
```

[`blood-bin.js`](blood-bin.js) unpacks the Blood 0.0.25 release compiler unchanged and
wraps it so native builds find Clang in the usual system locations when `BLOOD_CC` is
unset; set `BLOOD_CC=/path/to/clang` for Nix, mise or other non-standard installs, or use
`blood test --engine vm` to test without Clang. The registry `blood-bin` recipe is not used
here because Thorn's RPATH relocation changes the executable hash Blood uses to validate
its bundled `std-store`.

`findcompat` and `grepcompat` exec `bfd` and `bgrep` from `PATH` (exiting 127 when the
helper is missing) and exit 2 for unsupported expressions, so `blood-tools` shims can fall
back to GNU `find`/`grep`.

## License

MIT; see [`LICENSE`](LICENSE).
