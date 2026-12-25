# grepcompat

Blood front-end that translates GNU `grep` flags to `bgrep`'s ripgrep-style flags and execs
`bgrep`.

```sh
blood build -o grepcompat
grep -E 'a|b' file
```

Handles common grep flags (`-E`, `-r`, `-R`, `-s`, `-h`, `-L`, `-z`, `-Z`, `--color`, etc.).

## Test and benchmark

```sh
blood check
blood test
blood test --fuzz 5s
./bench.sh
```
