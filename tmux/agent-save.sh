#!/usr/bin/env bash
# tmux-resurrect post-save-all hook.
#
# Records which tmux panes are running the Cursor agent CLI and the chat ID
# each one is attached to, so tmux-agent-restore.sh can relaunch
# `agent --resume <id>` in the right panes after a restore.
#
# Chat ID detection:
#   1. If the agent process was started with `--resume <id>` / `--resume=<id>`,
#      use that ID.
#   2. Otherwise (fresh chat), fall back to the most recently updated chat in
#      ~/.cursor/chats whose meta.json cwd matches the agent process's cwd.
set -uo pipefail

OUT="$HOME/.tmux/resurrect/agent-chats.tsv"
mkdir -p "$(dirname "$OUT")"
: > "$OUT"

# Snapshot of the process table: "pid ppid args"
PS_OUT="$(ps -eo pid=,ppid=,args=)"

# Print the pid of the Cursor agent process in the process tree rooted at $1.
# The root itself is checked too: after a resurrect restore the agent IS the
# pane process (respawn-pane), not a child of a shell.
find_agent_pid() {
	local root="$1"
	local queue=("$root") cur cur_args pid ppid args
	while ((${#queue[@]})); do
		cur="${queue[0]}"
		queue=("${queue[@]:1}")
		cur_args="$(awk -v p="$cur" '$1 == p { $1=""; $2=""; sub(/^  /, ""); print; exit }' <<<"$PS_OUT")"
		case "$cur_args" in
			*cursorsandbox* | *worker-server*)
				# helper processes, not the interactive agent
				;;
			*cursor-agent/versions/*index.js*)
				echo "$cur"
				return 0
				;;
		esac
		while read -r pid ppid args; do
			[[ "$ppid" == "$cur" ]] && queue+=("$pid")
		done <<<"$PS_OUT"
	done
	return 1
}

# Print the cmdline of pid $1.
args_of() {
	awk -v p="$1" '$1 == p { $1=""; $2=""; sub(/^  /, ""); print }' <<<"$PS_OUT"
}

# Print the working directory of pid $1 (/proc is Linux-only; macOS uses lsof).
pid_cwd() {
	if [[ -e "/proc/$1/cwd" ]]; then
		readlink -f "/proc/$1/cwd"
	else
		lsof -a -p "$1" -d cwd -Fn 2>/dev/null | sed -n 's/^n//p'
	fi
}

# Print the newest chat ID whose meta.json cwd equals $1 (empty if none).
chat_for_cwd() {
	python3 - "$1" <<'PY'
import glob, json, os, sys

cwd = sys.argv[1]
best, best_ts = None, -1
for meta in glob.glob(os.path.expanduser("~/.cursor/chats/*/*/meta.json")):
    try:
        with open(meta) as f:
            d = json.load(f)
    except Exception:
        continue
    if d.get("cwd") == cwd and d.get("updatedAtMs", 0) > best_ts:
        best_ts = d["updatedAtMs"]
        best = os.path.basename(os.path.dirname(meta))
print(best or "")
PY
}

tmux list-panes -a -F '#{session_name}	#{window_index}	#{pane_index}	#{pane_pid}' |
	while IFS=$'\t' read -r session win_idx pane_idx pane_pid; do
		agent_pid="$(find_agent_pid "$pane_pid")" || continue
		[[ -n "$agent_pid" ]] || continue

		chat_id=""
		agent_args="$(args_of "$agent_pid")"
		resume_re='--resume[= ]([0-9a-fA-F-]{36})'
		if [[ "$agent_args" =~ $resume_re ]]; then
			chat_id="${BASH_REMATCH[1]}"
		else
			agent_cwd="$(pid_cwd "$agent_pid")" || agent_cwd=""
			[[ -n "$agent_cwd" ]] && chat_id="$(chat_for_cwd "$agent_cwd")"
		fi
		[[ -n "$chat_id" ]] || continue

		printf '%s\t%s\t%s\t%s\t%s\n' \
			"$session" "$win_idx" "$pane_idx" "$chat_id" "$(pid_cwd "$agent_pid")" >>"$OUT"
	done
