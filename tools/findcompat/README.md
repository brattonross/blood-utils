# findcompat

Blood front-end that translates common GNU `find` expressions to `bfd` arguments and execs
`bfd`. Unsupported expressions exit 2 before output so the `find` shim can fall back to GNU
`find`.

```sh
find . -maxdepth 3 -type f -name '*.blood'
find src -iname '*.rs' -not -path '*/.git/*'
```

## Test

```sh
blood check
blood test
```
