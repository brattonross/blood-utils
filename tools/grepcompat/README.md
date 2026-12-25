# grepcompat

Blood front-end that translates GNU `grep` flags and BRE patterns to `bgrep`'s ripgrep-style
flags/regex syntax and execs `bgrep`.

```sh
blood build -o grepcompat
grep -E 'a|b' file
```

Handles common grep flags (`-E`, `-F`, `-P`, `-G`, `-r`, `-R`, `-I`, `-s`, `-h`, `-L`, `-z`, `-Z`,
`--include`, `--exclude`, `--exclude-dir`, `--color`, etc.) and translates GNU BRE syntax such as
`\|`, `\(...\)`, `\+`, `\?`, and `\{m,n\}`.

## Test and benchmark

```sh
blood check
blood test
blood test --fuzz 5s
./bench.sh
```
