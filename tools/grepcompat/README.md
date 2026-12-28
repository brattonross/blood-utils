# grepcompat

Blood front-end that translates GNU `grep` flags and BRE patterns to `bgrep`'s ripgrep-style
flags/regex syntax and execs `bgrep`.

Run from the repository root:

```sh
blood build grepcompat.main -o grepcompat
grep -E 'a|b' file
```

Handles common grep flags (`-E`, `-F`, `-P`, `-G`, `-r`, `-R`, `-I`, `-s`, `-h`, `-L`, `-z`, `-Z`,
`-d skip`, `-D skip`, `--include`, `--exclude`, `--exclude-dir`, `--exclude-from`,
`--binary-files`, `--directories`, `--devices`, `--group-separator`, `--color`, etc.) and
translates GNU BRE syntax such as `\|`, `\(...\)`, `\+`, `\?`, and `\{m,n\}`.

## Test and benchmark

Run from the repository root:

```sh
blood check tools/grepcompat
blood test tools/grepcompat
blood test tools/grepcompat --fuzz 5s
./tools/grepcompat/differential.sh
./tools/grepcompat/bench.sh
```

The differential script compares supported flags and BRE/ERE patterns against GNU `grep`
(skipped when `bgrep` is unavailable).
