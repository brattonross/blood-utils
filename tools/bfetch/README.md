# bfetch

Small pure-Blood fastfetch-style system summary (Linux; command-based macOS fallback).

```sh
blood build -o bfetch
bfetch [--plain] [--json] [--no-logo] [--color=auto|always|never]
```

Shows OS, host, kernel, uptime, shell, terminal, CPU, load, memory, root disk and user when
available, beside the Arch, NixOS or macOS logo (generic Linux logo otherwise).

## Test and benchmark

```sh
blood check
blood test
blood test --fuzz 5s
./bench.sh
```
