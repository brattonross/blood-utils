# transfusion (`tf`)

> **Status: work in progress.** The CLI, storage format, and behavior may change without notice.

Pure-Blood directory jumper: records visited directories and jumps to the best match for arbitrary query text.

This project is heavily inspired by and based on [zoxide](https://github.com/ajeetdsouza/zoxide). It is not meant as a total zoxide replacement. It is just meant to work nicely for my own uses.

## Build and install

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

Tab completion uses the same matcher.

## CLI

The binary exposes subcommands for scripting and maintenance. In fish, `tf` dispatches these reserved subcommands to the binary; use `command tf` to bypass the jump wrapper anywhere:

```sh
tf add [--score N] PATH...
tf query [--all] [--interactive] [--list] [--score] [--exclude PATH] [--base-dir PATH] [KEYWORDS...]
tf remove PATH...
tf init [--hook pwd|prompt|none] bash|fish|zsh
```

## Files and environment

- Database: `$TF_DATA_DIR/db.txt`, else `$XDG_DATA_HOME/transfusion/db.txt`, else `~/.local/share/transfusion/db.txt`.
- `TF_EXCLUDE_DIRS`: colon-separated path globs to ignore.
- `TF_MAXAGE`: rank budget applied when pruning entries.
- `TF_RESOLVE_SYMLINKS=1`: canonicalize directories when recording them.

## Verification and benchmarks

```sh
blood test
blood test --seeds 0:64 -k 'seeded stateful model'
blood test --fuzz 5s
blood bench --samples 5
BASELINE_BIN=/path/to/reference BASELINE_DATA_ENV=REFERENCE_DATA_DIR RUNS=12 sh bench.sh
```

`bench.sh` builds a synthetic 20k-entry database and compares `tf` against the reference binary through `bbench` (set `BBENCH`), checking stdout hash and exit-code parity.

### Benchmark results

Measured 2026-12-24 on an AMD Ryzen 7 3700X (Linux 7.3.10, Blood 0.0.20): 10 paired ABBA runs after 2 warmups, 20k-entry database unless noted. Every run passed stdout-hash and exit-code parity.

| Workload | Baseline | `tf` | Speedup |
|---|---:|---:|---:|
| `query --all --list` | 19.48 ms | **7.24 ms** | **2.72x** (2.61–2.78) |
| `query --all --list --score` | 24.76 ms | **8.46 ms** | **2.94x** (2.85–2.97) |
| `query --all keyword` | 11.02 ms | **6.92 ms** | **1.62x** (1.44–1.65) |
| `query --all` missing | 12.55 ms | **6.48 ms** | **1.92x** (1.88–1.94) |
| existing directories (200 entries) | 1.377 ms | **1.294 ms** | **1.08x** (1.03–1.12) |
| `add` (20k-entry database) | 1.229 ms | **0.978 ms** | **1.25x** (1.20–1.30) |
