# barchive

Pure-Blood `tar`/`zip`/`unzip` replacement for creation, extraction and listing.

Run from the repository root:

```sh
blood build barchive.main -o barchive

./barchive tar -xf archive.tar.xz -C out --strip-components 1
./barchive tar -tf archive.tar.gz
./barchive unzip -d out archive.zip
./barchive unzip -l archive.zip
./barchive unzip -t archive.zip
./barchive zip -r bundle.zip src/
./barchive zip -r -C src bundle.zip .
```

- Tar: create uncompressed, gzip, xz, zstd and lz4; extract/list uncompressed, gzip, xz, zstd, lz4 and `.br` Brotli. Accepts GNU old-style option bundles such as `tzf` and `xzOf`, archive data from stdin for extract/list (omitted `-f` or `-f -`), and `-O`/`--to-stdout` extraction to stdout. Creation rejects bzip2 and Brotli extensions instead of writing mislabeled data. Files, directories, symlinks, hardlinks and modes; creation records uid/gid/mtime and extraction restores file/symlink/directory mtimes. xz uses liblzma with a pure-Blood fallback. No bzip2 yet.
- Zip: create recursively (`zip [-r] [-C DIR] ARCHIVE PATH...`), extract, list, test (`-t`) and pipe (`-p`), stored and deflate, Unix modes/symlinks, overwrite (`-o`) / no-clobber (`-n`).
- Path traversal (`..`, absolute paths, backslashes) is rejected, and extraction refuses entries whose parent path is an existing or archive-created symlink.

## Shims

`blood-tools` registers `tar` and `unzip` → `barchive`; the shim exports `BLOOD_SHIM_TOOL` so `barchive` knows which CLI to parse (`zip` is also recognized when set). Unsupported flags exit 2 so the shim falls back to the real tool.

## Limits

Archives are read fully into memory and decompressed output is capped at 2 GiB. Zip
archives are capped at 4 GiB on disk, 2 GiB per entry, 2 GiB per decompression and 8 GiB
total inflated size.

## Test and benchmark

Run from the repository root:

```sh
blood check tools/barchive
blood test tools/barchive
blood test tools/barchive --fuzz 5s
./tools/barchive/bench.sh
```

`bench.sh` verifies extracted-tree parity against system `tar`/`unzip` and requires barchive to be faster.
