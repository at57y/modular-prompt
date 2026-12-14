#!/usr/bin/env bash
# Regression tests for the prompt segment helpers.
set -u

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$(dirname "$here")"

# shellcheck source=/dev/null
. "$root/lib/exit_segment.sh"
# shellcheck source=/dev/null
. "$root/lib/git_segment.sh"

failures=0

check() {
  local label="$1" expected="$2" actual="$3"
  if [ "$expected" = "$actual" ]; then
    printf 'ok   %s\n' "$label"
  else
    printf 'fail %s: expected [%s] got [%s]\n' "$label" "$expected" "$actual"
    failures=$((failures + 1))
  fi
}

check "clean exit is empty" "" "$(_exit_segment_render 0)"
check "exit one is marked" "$(printf '\[\033[31m\][1]\[\033[0m\] ')" "$(_exit_segment_render 1)"
check "signal range is marked" "$(printf '\[\033[31m\][sig:130]\[\033[0m\] ')" "$(_exit_segment_render 130)"
check "label 127" "not-found" "$(_exit_segment_label 127)"
check "label 130" "interrupted" "$(_exit_segment_label 130)"
check "label other" "error-2" "$(_exit_segment_label 2)"
check "branch outside repo" "" "(cd /tmp && _git_segment_branch 24)"

if [ "$failures" -ne 0 ]; then
  printf '%s failing\n' "$failures"
  exit 1
fi

printf 'all segment checks passed\n'
