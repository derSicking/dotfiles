#!/usr/bin/env bash
# Print a read-only JSON snapshot of the nvim next to this tmux pane.
# Usage: nvim-context.sh [socket]
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
run="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"

query() {
  timeout 5 nvim --server "$1" --remote-expr "luaeval('dofile(_A)', '$here/context.lua')" || {
    echo "nvim at $1 did not answer (it may be waiting at a prompt)" >&2
    return 1
  }
}

if [ $# -gt 0 ]; then query "$1"; exit; fi

shopt -s nullglob
all=() near=()
panes=" "
if [ -n "${TMUX_PANE:-}" ]; then
  panes=" $(tmux list-panes -t "$TMUX_PANE" -F '#{pane_pid}' | tr '\n' ' ') "
fi
for sock in "$run"/nvim.*.*; do
  [ -S "$sock" ] || continue
  pid="${sock##*/nvim.}"; pid="${pid%%.*}"
  kill -0 "$pid" 2>/dev/null || continue
  all+=("$sock")
  # Walk up the process tree to see whether it lives in a pane of this window.
  while [ -n "$pid" ] && [ "$pid" -gt 1 ]; do
    case "$panes" in *" $pid "*) near+=("$sock"); break ;; esac
    pid="$(ps -o ppid= -p "$pid" | tr -d ' ')"
  done
done

if [ ${#near[@]} -eq 1 ]; then query "${near[0]}"; exit; fi
if [ ${#near[@]} -eq 0 ] && [ ${#all[@]} -eq 1 ]; then query "${all[0]}"; exit; fi
if [ ${#all[@]} -eq 0 ]; then echo "no running nvim found in $run" >&2; exit 1; fi
echo "several nvim instances, pass one socket as argument:" >&2
[ ${#near[@]} -gt 0 ] && all=("${near[@]}")
for sock in "${all[@]}"; do
  echo "$sock  $(timeout 5 nvim --server "$sock" --remote-expr 'getcwd()." ".expand("%:p")')" >&2
done
exit 2
