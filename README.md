# beza

Small pure-Blood `eza`/`ls` replacement.

## Build

```sh
blood build -o beza
```

## Test and benchmark

```sh
blood test
blood test --seeds 0:64
blood test --fuzz 5s
./bench.sh
```

`bench.sh` checks byte-identical output and speed against `eza` on a generated corpus.
