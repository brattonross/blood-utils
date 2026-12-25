# blood-utils

Personal collection of pure-Blood CLI rewrites, as a single Blood workspace.

| Tool | What it is |
|---|---|
| [`barchive`](tools/barchive/) | `tar`/`unzip` replacement for extraction, listing, and creation |
| [`bdirenv`](tools/bdirenv/) | Minimal direnv-style environment switcher for fish, bash, and zsh |
| [`beza`](tools/beza/) | Small `eza`/`ls` replacement |
| [`bfetch`](tools/bfetch/) | Small fastfetch-style system summary |
| [`grepcompat`](tools/grepcompat/) | GNU `grep` flag front-end that execs `bgrep` |
| [`transfusion`](tools/transfusion/) | `tf`, a directory jumper inspired by zoxide |

Each tool's `README.md` covers its CLI, shell setup, tests, and benchmarks.

## Build and test

Run from the repository root; the workspace shares one `.blood` store.

```sh
blood load .
blood test tools/<tool>
blood check tools/<tool>
blood lint tools/<tool>
blood build tools/<tool>/<tool>.main -o <tool>
```

`transfusion` builds `tf`: `blood build tools/transfusion/transfusion.main -o tf`.
