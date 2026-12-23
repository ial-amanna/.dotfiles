#!/bin/sh
# Prints the git state of folder $1 for the tmux status bar.
# It is a script because plugins rewrite status-right and garble any "$" in it.
PATH="$HOME/.local/bin:$HOME/go/bin:$PATH"
command -v gitmux >/dev/null && exec gitmux -cfg "$HOME/.dotfiles/.gitmux.conf" "$1"
