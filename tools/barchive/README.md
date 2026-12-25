# barchive

Pure-Blood `tar`/`unzip` replacement for extraction and listing.

```sh
blood build -o barchive

barchive tar -xf archive.tar.xz -C out --strip-components 1
barchive tar -tf archive.tar.gz
barchive unzip -d out archive.zip
barchive unzip -l archive.zip
barchive unzip -t archive.zip
```

- Tar: extract/list/create uncompressed, gzip, xz, zstd, lz4 and `.br` Brotli; files, directories, symlinks, hardlinks and modes. xz uses liblzma with a pure-Blood fallback. No bzip2 yet.
- Zip: extract, list, test (`-t`) and pipe (`-p`), stored and deflate, Unix modes/symlinks, overwrite (`-o`) / no-clobber (`-n`).
- Path traversal (`..`, absolute paths, backslashes) is rejected.

## Shims

`blood-tools` registers `tar` and `unzip` → `barchive`; the shim exports `BLOOD_SHIM_TOOL` so `barchive` knows which CLI to parse. Unsupported flags exit 2 so the shim falls back to the real tool.

## Test and benchmark

```sh
blood check
blood test
blood test --fuzz 5s
./bench.sh
```

`bench.sh` verifies extracted-tree parity against system `tar`/`unzip` and requires barchive to be faster.
