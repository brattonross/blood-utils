# bfetch

Small pure-Blood fastfetch-style system summary (Linux; command-based macOS fallback).

Run from the repository root:

```sh
blood build bfetch.main -o bfetch
./bfetch [--plain] [--json] [--no-logo] [--color=auto|always|never]
```

Shows OS, host, kernel, uptime, shell, terminal, CPU, load, memory, root disk and user when
available, beside the Arch, NixOS, Debian, Ubuntu, Fedora, Gentoo or macOS logo (generic Linux
logo otherwise).

## Test and benchmark

Run from the repository root:

```sh
blood check tools/bfetch
blood test tools/bfetch
blood test tools/bfetch --fuzz 5s
./tools/bfetch/bench.sh
```
