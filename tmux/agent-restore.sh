#!/usr/bin/env bash
# tmux-resurrect post-restore-all hook.
#
# Relaunches `agent --resume <id>` in the panes recorded by tmux-agent-save.sh.
# resurrect restores those panes with a plain shell (the agent CLI is not in
# its default process whitelist), so we respawn them with the agent command.
set -uo pipefail

IN="$HOME/.tmux/resurrect/agent-chats.tsv"
AGENT_BIN="$HOME/.local/bin/agent"

[[ -s "$IN" ]] || exit 0
[[ -x "$AGENT_BIN" ]] || exit 0

while IFS=$'\t' read -r session win_idx pane_idx chat_id cwd; do
	[[ -n "$session" && -n "$chat_id" ]] || continue
	target="$session:$win_idx.$pane_idx"
	# pane must exist in the restored layout
	tmux list-panes -t "$session:$win_idx" -F '#{pane_index}' 2>/dev/null |
		grep -qx "$pane_idx" || continue
	if [[ -n "$cwd" && -d "$cwd" ]]; then
		tmux respawn-pane -k -t "$target" -c "$cwd" "$AGENT_BIN --resume $chat_id" 2>/dev/null
	else
		tmux respawn-pane -k -t "$target" "$AGENT_BIN --resume $chat_id" 2>/dev/null
	fi
done <"$IN"

# tmux-window-name normally owns @resurrect-hook-post-restore-all; since we
# override it (see .tmux.conf), chain to its rename script so window names
# are still restored.
WINDOW_NAME_HOOK="$HOME/.tmux/plugins/tmux-window-name/scripts/rename_session_windows.py"
[[ -x "$WINDOW_NAME_HOOK" ]] && "$WINDOW_NAME_HOOK" --post_restore >/dev/null 2>&1 || true

exit 0
