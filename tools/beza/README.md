# beza

Small pure-Blood `eza`/`ls` replacement.

## Build

Run from the repository root:

```sh
blood build beza.main -o beza
```

## Test and benchmark

```sh
blood check tools/beza
blood test tools/beza
blood test tools/beza --seeds 0:64
blood test tools/beza --fuzz 5s
./tools/beza/bench.sh
```

`bench.sh` checks byte-identical output and speed against `eza` on a generated corpus.
