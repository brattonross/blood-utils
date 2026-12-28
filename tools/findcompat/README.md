# findcompat

Blood front-end that walks with `bfd` and evaluates common GNU `find` expressions, including
`-name`/`-iname`, `-path`/`-ipath`, `-type`, `-maxdepth`/`-mindepth`, `-not`, `-o`/`-or`,
parentheses, `-empty`, `-size`, `-print`/`-print0`, `-printf`, and `-exec ... ;`. Unsupported
expressions exit 2 before output so the `find` shim can fall back to GNU `find`.

Run from the repository root:

```sh
blood build findcompat.main -o findcompat
./findcompat . -maxdepth 3 -type f -name '*.blood'
./findcompat src -iname '*.rs' -not -path '*/.git/*'
./findcompat . -path '*/skip/*'
```

## Shims

`blood-tools` registers `find` → `findcompat`; `findcompat` exits 2 for unsupported
expressions so the shim falls back to GNU `find`.

## Test and benchmark

Run from the repository root:

```sh
blood check tools/findcompat
blood test tools/findcompat
./tools/findcompat/differential.sh
./tools/findcompat/bench.sh
```

The differential script compares supported expressions against GNU `find` (skipped when
`bfd` is unavailable). The benchmark compares sorted output and speed on a generated tree.
