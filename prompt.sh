#!/usr/bin/env bash
# Modular prompt builder driven by PROMPT_COMMAND.

PROMPT_ROOT="${PROMPT_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"
PROMPT_CONFIG="${PROMPT_CONFIG:-$PROMPT_ROOT/config/prompt.json}"

_prompt_cfg_git=1
_prompt_cfg_exit=1
_prompt_cfg_max_branch=24

for _prompt_module in git_segment exit_segment; do
  if [ -r "$PROMPT_ROOT/lib/$_prompt_module.sh" ]; then
    # shellcheck source=/dev/null
    . "$PROMPT_ROOT/lib/$_prompt_module.sh"
  fi
done
unset _prompt_module

_prompt_load_config() {
  [ -r "$PROMPT_CONFIG" ] || return 0
  command -v python3 >/dev/null 2>&1 || return 0
  local dump
  dump=$(python3 - "$PROMPT_CONFIG" <<'PY'
import json
import sys

try:
    with open(sys.argv[1], encoding="utf-8") as handle:
        data = json.load(handle)
except (OSError, ValueError):
    raise SystemExit(0)

segments = data.get("segments", {})
print(int(bool(segments.get("git", True))))
print(int(bool(segments.get("exit_code", True))))
print(int(data.get("max_branch_chars", 24)))
PY
) || return 0
  {
    read -r _prompt_cfg_git
    read -r _prompt_cfg_exit
    read -r _prompt_cfg_max_branch
  } <<<"$dump"
}

_prompt_build() {
  local code=$?
  local branch="" exit_part="" git_part=""
  local cwd cyan magenta reset
  _prompt_load_config
  cwd="${PWD/#$HOME/~}"
  if [ "$_prompt_cfg_git" = "1" ] && declare -F _git_segment_branch >/dev/null 2>&1; then
    branch=$(_git_segment_branch "$_prompt_cfg_max_branch")
  fi
  if [ "$_prompt_cfg_exit" = "1" ] && declare -F _exit_segment_render >/dev/null 2>&1; then
    exit_part=$(_exit_segment_render "$code")
  fi
  cyan='\[\033[36m\]'
  magenta='\[\033[35m\]'
  reset='\[\033[0m\]'
  if [ -n "$branch" ]; then
    git_part="${magenta}(${branch})${reset} "
  fi
  PS1="${exit_part}${cyan}\u@\h${reset}:${cyan}${cwd}${reset} ${git_part}\$ "
  return "$code"
}

_prompt_load_config
PROMPT_COMMAND="_prompt_build${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
