#!/bin/bash
# Sourced for its variables, so most look unused to shellcheck.
# shellcheck disable=SC2034
#
# Every tput call tolerates failure: callers such as pull-request run under
# `set -euo pipefail`, and tput exits non-zero for a capability the terminal
# lacks (screen-256color has no sitm) or when TERM is unset or unknown, which
# used to kill the caller without a word.

ncolors=
if command -v tput >/dev/null 2>&1; then
  ncolors=$(tput colors 2>/dev/null || true)
fi
if [ -t 1 ] && [ -n "$ncolors" ] && [ "$ncolors" -ge 8 ]; then
  BLACK="$(tput setaf 0 2>/dev/null || true)"
  RED="$(tput setaf 1 2>/dev/null || true)"
  GREEN="$(tput setaf 2 2>/dev/null || true)"
  YELLOW="$(tput setaf 3 2>/dev/null || true)"
  BLUE="$(tput setaf 4 2>/dev/null || true)"
  MAGENTA="$(tput setaf 5 2>/dev/null || true)"
  CYAN="$(tput setaf 6 2>/dev/null || true)"
  WHITE="$(tput setaf 7 2>/dev/null || true)"
  BOLD="$(tput bold 2>/dev/null || true)"
  ITALIC=$(tput sitm 2>/dev/null || true)
  NORMAL="$(tput sgr0 2>/dev/null || true)"
  NC="$(tput sgr0 2>/dev/null || true)"
else
  BLACK=""
  RED=""
  GREEN=""
  YELLOW=""
  BLUE=""
  MAGENTA=""
  CYAN=""
  WHITE=""
  BOLD=""
  ITALIC=""
  NORMAL=""
  NC=""
fi
