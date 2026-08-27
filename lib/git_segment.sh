#!/usr/bin/env bash
# Git branch segment: short branch label, or empty outside a work tree.

_git_segment_branch() {
  local limit="${1:-24}"
  local name="" marker=""
  command -v git >/dev/null 2>&1 || return 0
  name=$(git rev-parse --abbrev-ref HEAD 2>/dev/null) || return 0
  [ -n "$name" ] || return 0
  if [ "$name" = "HEAD" ]; then
    name=$(git rev-parse --short HEAD 2>/dev/null) || return 0
  fi
  if [ -n "$(git status --porcelain 2>/dev/null)" ]; then
    marker="*"
  fi
  if [ "${#name}" -gt "$limit" ]; then
    name="${name:0:$((limit - 1))}~"
  fi
  printf '%s%s' "$name" "$marker"
}

_git_segment_root() {
  command -v git >/dev/null 2>&1 || return 0
  git rev-parse --show-toplevel 2>/dev/null
}
