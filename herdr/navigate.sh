#!/bin/sh
# Usage: navigate.sh <left|down|up|right> <key>
# If the focused pane runs (n)vim, forward the key so vim-tmux-navigator style
# keymaps in nvim handle it; otherwise move herdr focus.
unset HERDR_PANE_ID
info=$(herdr pane process-info) || exit 1
pane=$(printf '%s' "$info" | sed -n 's/.*"pane_id":"\([^"]*\)".*/\1/p')
case $info in
  *'"name":"nvim"'* | *'"name":"vim"'*) herdr pane send-keys "$pane" "$2" ;;
  *) herdr pane focus --pane "$pane" --direction "$1" ;;
esac
