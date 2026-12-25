# transfusion (`tf`)

Pure-Blood directory jumper: records visited directories and jumps to the best match for arbitrary query text.

This project is heavily inspired by and based on [zoxide](https://github.com/ajeetdsouza/zoxide). It is not meant as a total zoxide replacement. It is just meant to work nicely for my own uses.

## Build and install

Run from the repository root:

```sh
blood build transfusion.main -o tf
install -m 0755 tf ~/.local/bin/tf
```

## Fish setup

```fish
eval "$(tf init fish)"
```

`tf` is the jump command. `tf [query]` takes arbitrary text (one or more words), matches it against recorded directories, and visits the best result:

```fish
tf                    # home directory
tf per                # best match for "per", e.g. ~/personal
tf blood comp         # multi-word query
tf -                  # previous directory
tf /some/dir          # enter an existing directory
```

Tab completion covers subcommands, options, and directories. Bash and zsh are also supported:

```sh
eval "$(tf init bash)"
eval "$(tf init zsh)"
```

## CLI

The binary exposes subcommands for scripting and maintenance. The shell integration dispatches these reserved subcommands to the binary; use `command tf` to bypass the jump wrapper anywhere:

```sh
tf add [--score N] PATH...
tf query [--all] [--score] [--visit] [--exclude PATH] [--base-dir PATH] [KEYWORDS...]
tf remove PATH...
tf prune [--dry-run]
tf doctor [--repair]
tf init [--hook pwd|prompt|none] bash|fish|zsh
```

Relative `--base-dir` and `--exclude` paths are resolved against the current directory. When scores tie, matches are ordered deterministically by the later database entry. `--visit` records the selected directory as accessed; the shell jump wrapper uses it automatically. Manual directory changes are recorded asynchronously by the shell hooks.

## Maintenance

- `tf prune` removes entries whose directories no longer exist and prints them. `--dry-run` prints them without modifying the database.
- `tf doctor` validates the database and prints `ok: N entries`. `--repair` backs up a corrupt database to `db.txt.bak`, keeps its valid lines, and reports how many malformed lines were dropped.

## Files and environment

- Database: `$TF_DATA_DIR/db.txt`, else `$XDG_DATA_HOME/transfusion/db.txt`, else `~/.local/share/transfusion/db.txt`. `TF_DATA_DIR` must be an absolute path. A persistent `db.txt.lock` beside the database serializes concurrent updates.
- `TF_EXCLUDE_DIRS`: colon-separated path globs to ignore. Defaults to `$HOME` when unset; set it to an empty value to exclude nothing.
- `TF_MAXAGE`: total rank budget applied when pruning entries. Defaults to `10000`; `0` disables aging.
- `TF_RESOLVE_SYMLINKS=1`: canonicalize directories when recording them.

## Verification and benchmarks

Run from the repository root:

```sh
blood check tools/transfusion
blood test tools/transfusion
blood test tools/transfusion --seeds 0:64 -k 'seeded stateful model'
blood test tools/transfusion --fuzz 5s
blood bench --samples 5
BBENCH=/path/to/bbench BASELINE_BIN=/usr/bin/zoxide BASELINE_DATA_ENV=_ZO_DATA_DIR RUNS=12 sh tools/transfusion/bench.sh
```

`bench.sh` builds a synthetic 20k-entry database and compares `tf` against the reference binary through `bbench` (set `BBENCH`), checking stdout hash and exit-code parity.

### Benchmark results

Measured 2026-12-25 on an AMD Ryzen 7 3700X (Linux 7.3.10, Blood 0.0.23): 12 paired ABBA runs after 3 warmups, 20k-entry database unless noted. Baseline is zoxide 0.11.0. Every run passed BLAKE3 stdout and exit-code parity.

| Workload | Baseline | `tf` | Speedup |
|---|---:|---:|---:|
| `query --all keyword` | 10.60 ms | **9.63 ms** | **1.10x** (1.09–1.12) |
| `query --all keyword --score` | 10.50 ms | **9.47 ms** | **1.11x** (1.09–1.14) |
| existing directories (200 entries) | 1.327 ms | **1.022 ms** | **1.30x** (1.28–1.32) |
| `add` (20k-entry database) | 1.194 ms | **0.951 ms** | **1.25x** (1.23–1.26) |
