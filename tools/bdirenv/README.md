# bdirenv

Minimal personal direnv-style environment switcher for fish, bash and zsh, written in pure Blood.

It finds the nearest `.envrc` by walking up from the current directory, loads it with
`/bin/sh` when its content hash is allowed, and emits shell commands that the shell
evaluates. Leaving the directory restores the previous values or unsets what was added.

## Build and test

Run from the repository root:

```sh
blood build bdirenv.main -o bdirenv
blood check tools/bdirenv && blood test tools/bdirenv && blood lint tools/bdirenv
blood test tools/bdirenv --fuzz 5s
./tools/bdirenv/bench.sh
```

Put the built binary on `PATH` (for example `~/.local/bin/bdirenv`).

## Fish setup

Add to `~/.config/fish/config.fish`:

```fish
if command -q bdirenv
    bdirenv hook fish | source
end
```

`hook fish` defines `__bdirenv_hook` on `--on-variable PWD` and `--on-event fish_prompt`.
It runs `bdirenv hook exec --session $fish_pid | source`, so each fish shell tracks its
own loaded environment. Re-sourcing is safe.

## Bash setup

Add to `~/.bashrc`:

```bash
if command -v bdirenv >/dev/null 2>&1; then
    eval "$(bdirenv hook bash)"
fi
```

`hook bash` registers `__bdirenv_hook` in `PROMPT_COMMAND` and runs
`bdirenv hook exec --shell bash --session $$`. Re-sourcing is safe.

## Zsh setup

Add to `~/.zshrc`:

```zsh
if command -v bdirenv >/dev/null 2>&1; then
    eval "$(bdirenv hook zsh)"
fi
```

`hook zsh` registers `__bdirenv_hook` with `add-zsh-hook precmd` and runs
`bdirenv hook exec --shell zsh --session $$`. Re-sourcing is safe.

## Commands

| Command | Meaning |
|---|---|
| `bdirenv allow [PATH]` | Allow the nearest `.envrc` (or a `.envrc` file / directory given as `PATH`) at its current content hash. |
| `bdirenv disallow [PATH]` | Remove the allow record. Loaded variables are restored on the next hook run. |
| `bdirenv status [PATH]` | Print path, content hash, allowed hash, and state (`allowed`, `not allowed`, `changed since allowed`). |
| `bdirenv prune` | Remove allow records whose `.envrc` file no longer exists. |
| `bdirenv hook fish\|bash\|zsh` / `init` | Print the hook for that shell. |
| `bdirenv hook exec [--shell fish\|bash\|zsh] [--session ID]` | Emit shell commands for the current directory. Used by the hooks; also works manually. |

`--shell` defaults to `fish`; `--session` defaults to `$BDIRENV_SESSION`, then `default`.

## Storage

- Allows: `$XDG_DATA_HOME/bdirenv/allows` (default `~/.local/share/bdirenv/allows`).
  Each file is keyed by the BLAKE3 hash of the absolute `.envrc` path and stores the
  allowed content hash.
- Session state: `$XDG_STATE_HOME/bdirenv` (default `~/.local/state/bdirenv`), files are
  `0600`, directories `0700`. Old values are hex-encoded in the state file.
- Overrides: `BDIRENV_DATA_DIR`, `BDIRENV_STATE_DIR`.

## Behavior and limits

- An unallowed or changed `.envrc` is never executed: any previously loaded variables are
  restored and a one-line warning is printed to stderr once for that file and hash.
  Re-run `bdirenv allow` after editing `.envrc`.
- `.envrc` is sourced by `/bin/sh` with the working directory set to the `.envrc`'s
  directory. Exports, `unset`, command substitution, and `PATH` edits work. Its stdout
  is discarded; stderr is captured and only a short failure warning is shown. A nonzero
  status or `exit` refuses the load and leaves the previous environment.
- Requires `/bin/sh` and `env -0` (GNU `env`, e.g. Linux). This is not a macOS/BSD or
  Windows tool.
- Only exported environment variables are captured. Shell functions, aliases, options,
  and working-directory changes in `.envrc` do not carry over.
- direnv's bash helper library (`PATH_add`, `layout`, `use`, `dotenv`, etc.) is not
  provided; write plain POSIX shell in `.envrc`.
- Shell-managed variables `PWD`, `OLDPWD`, `SHLVL`, and `_` are ignored. Variables whose
  names are not valid identifiers and non-UTF-8 environment entries are skipped.
- Changes to `.envrc` are noticed on the next prompt or directory change.
- Hook output necessarily contains the values being exported (the shell must evaluate
  them); warnings and logs never include them. The state file keeps old values and is
  mode `0600`.
