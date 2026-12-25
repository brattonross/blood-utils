# blood-utils

Personal collection of pure-Blood CLI rewrites, as a single Blood workspace.

| Tool | What it is |
|---|---|
| [`barchive`](tools/barchive/) | `tar`/`unzip` replacement for extraction, listing, and creation |
| [`bdirenv`](tools/bdirenv/) | Minimal direnv-style environment switcher for fish, bash, and zsh |
| [`beza`](tools/beza/) | Small `eza`/`ls` replacement |
| [`bfetch`](tools/bfetch/) | Small fastfetch-style system summary |
| [`findcompat`](tools/findcompat/) | GNU `find` front-end that execs `bfd` and falls back for unsupported expressions |
| [`grepcompat`](tools/grepcompat/) | GNU `grep` flag and BRE pattern front-end that execs `bgrep` |
| [`transfusion`](tools/transfusion/) | `tf`, a directory jumper inspired by zoxide |

Each tool's `README.md` covers its CLI, shell setup, tests, and benchmarks.

## Build and test

Run from the repository root; the workspace shares one `.blood` store.

```sh
blood load .
blood test tools/<tool>
blood check tools/<tool>
blood lint tools/<tool>
blood build <tool>.main -o <tool>
```

`transfusion` builds `tf`: `blood build transfusion.main -o tf`.
