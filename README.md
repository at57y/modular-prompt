# modular-prompt

Modular bash prompt: git branch, last exit code and per-prompt timing exported as CSV, all driven by one JSON file.

## Quick start

```bash
git clone https://github.com/at57y/modular-prompt "$HOME/.dotfiles/prompt"
printf '\n. "$HOME/.dotfiles/prompt/.bashrc"\n' >>"$HOME/.bashrc"
exec bash
```

Then run `false` inside any git work tree:

```
[1] user@host:~/src/api (feature/csv-export*)$
```

`[1]` is the exit segment, `feature/csv-export*` is the branch segment (`*` means dirty tree). A clean exit drops the marker:

```
user@host:~/src/api (feature/csv-export*)$
```

## How it works

`.bashrc` exports `PROMPT_ROOT` and sources `prompt.sh`, which appends `_prompt_build` to `PROMPT_COMMAND`. On every prompt:

1. `_prompt_build` captures `$?` before anything else can clobber it.
2. `config/prompt.json` is re-read (through python3, when present), so edits apply on the next prompt with no reload.
3. `lib/git_segment.sh` returns a branch label; `lib/exit_segment.sh` returns a marker for non-zero codes.
4. PS1 is assembled and the build time is appended to the CSV log, if one is configured.

Without python3 the defaults are used and the prompt still works.

## Configuration

`config/prompt.json`:

| key | default | meaning |
| --- | --- | --- |
| `segments.git` | `true` | show the branch segment |
| `segments.exit_code` | `true` | show the exit code marker |
| `max_branch_chars` | `24` | truncate long branch names with `~` |
| `csv_export` | `""` | path for the timing CSV, empty disables it |

Environment overrides: `PROMPT_ROOT`, `PROMPT_CONFIG`, `PROMPT_CSV`.

## CSV export

Set `csv_export` (or `PROMPT_CSV=/tmp/prompt.csv`) and each prompt appends one row:

```
timestamp,exit_code,branch,elapsed_ms
2024-05-02T09:14:07Z,0,feature/csv-export,4
2024-05-02T09:14:11Z,1,feature/csv-export,3
```

Branch is `none` outside a repo. The header is written once, when the file is empty.

## Layout

```
.bashrc              entry point, exports PROMPT_ROOT
prompt.sh            config loader, PS1 builder, PROMPT_COMMAND hook
lib/git_segment.sh   branch label with truncation and dirty marker
lib/exit_segment.sh  exit code marker and short labels
config/prompt.json   segment toggles, truncation limit, CSV path
```

## Tests

```bash
bash tests/test_segments.sh
python3 -m json.tool config/prompt.json >/dev/null
```

The segment checks assert marker and label formatting without touching your real prompt.

## Limitations

`date +%s%N` needs GNU date; on BSD and macOS the elapsed column is coarser. Timing is wall clock, not CPU time.

## License

MIT. See LICENSE.
