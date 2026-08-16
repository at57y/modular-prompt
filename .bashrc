#!/usr/bin/env bash
# Shell entry point: wires PROMPT_COMMAND to the modular prompt.

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"
PROMPT_ROOT="${PROMPT_ROOT:-$DOTFILES_DIR/prompt}"

export PROMPT_ROOT
export PROMPT_CONFIG="${PROMPT_CONFIG:-$PROMPT_ROOT/config/prompt.json}"

if [ -r "$PROMPT_ROOT/prompt.sh" ]; then
  # shellcheck source=/dev/null
  . "$PROMPT_ROOT/prompt.sh"
else
  PS1='\u@\h:\w\$ '
fi

HISTCONTROL=ignoreboth
HISTSIZE=5000
HISTFILESIZE=10000
shopt -s histappend checkwinsize

reload_prompt() {
  # shellcheck source=/dev/null
  . "$HOME/.bashrc"
}
