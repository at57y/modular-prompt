#!/usr/bin/env bash
# Exit code segment: compact marker plus a short label for common codes.

_exit_segment_render() {
  local code="${1:-0}"
  [ "$code" -ne 0 ] || return 0
  if [ "$code" -gt 128 ]; then
    printf '\[\033[31m\][sig:%s]\[\033[0m\] ' "$code"
    return 0
  fi
  printf '\[\033[31m\][%s]\[\033[0m\] ' "$code"
}

_exit_segment_label() {
  local code="${1:-0}"
  case "$code" in
    0) printf 'ok' ;;
    127) printf 'not-found' ;;
    130) printf 'interrupted' ;;
    *) printf 'error-%s' "$code" ;;
  esac
}
