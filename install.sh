#!/usr/bin/env bash
# Sets up tmux, its plugins, gitmux and fzf for the current user. Safe to run again.
# Use --remove to undo it.
set -euo pipefail

repo="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
start="# >>> dotfiles >>>"
end="# <<< dotfiles <<<"
links=("$HOME/.dotfiles|$repo" "$HOME/.tmux.conf|$repo/.tmux.conf" "$HOME/.config/fzf|$repo/.config/fzf")

clean_bashrc() {
	[ -f ~/.bashrc ] && grep -qF "$start" ~/.bashrc || return 0
	sed -i "/^$start\$/,/^$end\$/d" ~/.bashrc
}

if [ "${1:-}" = "--remove" ]; then
	clean_bashrc
	for pair in "${links[@]}"; do
		if [ -L "${pair%%|*}" ]; then rm "${pair%%|*}"; fi
	done
	echo "Removed the links and the .bashrc block. Plugins in ~/.tmux and ~/.fzf were kept."
	exit 0
fi

# ~/.tmux/resurrect must exist from the start, or the first saved session lands elsewhere
mkdir -p ~/.config ~/.local/bin ~/.tmux/plugins ~/.tmux/resurrect

for pair in "${links[@]}"; do
	to="${pair%%|*}" from="${pair#*|}"
	[ "$to" = "$from" ] && continue
	if [ -e "$to" ] && [ ! -L "$to" ]; then
		mv "$to" "$to.before-dotfiles"
		echo "Kept your old $to as $to.before-dotfiles"
	fi
	ln -sfn "$from" "$to"
done

# Debian and Ubuntu call these fdfind and batcat
if [ -f /etc/debian_version ]; then
	[ -e ~/.local/bin/fd ] || ln -sfn /usr/bin/fdfind ~/.local/bin/fd
	[ -e ~/.local/bin/bat ] || ln -sfn /usr/bin/batcat ~/.local/bin/bat
fi

grep -oP "^set -g @plugin '\K[^']+" "$repo/.tmux.conf" | while read -r plugin; do
	dir=~/.tmux/plugins/"${plugin#*/}"
	[ -d "$dir" ] || git clone -q --depth 1 --recurse-submodules "https://github.com/$plugin" "$dir"
done

if [ ! -x ~/.fzf/bin/fzf ]; then
	[ -d ~/.fzf ] || git clone -q --depth 1 https://github.com/junegunn/fzf.git ~/.fzf
	~/.fzf/install --bin >/dev/null
fi

if [ ! -x ~/.local/bin/gitmux ] && [ "$(uname -sm)" = "Linux x86_64" ]; then
	version=v0.11.5
	tmp="$(mktemp -d)"
	url="https://github.com/arl/gitmux/releases/download/$version"
	curl -fsSL --output-dir "$tmp" -O "$url/checksums.txt" -O "$url/gitmux_${version}_linux_amd64.tar.gz"
	(cd "$tmp" && sha256sum --quiet --ignore-missing -c checksums.txt)
	tar xzf "$tmp/gitmux_${version}_linux_amd64.tar.gz" -C "$tmp" gitmux
	install -m 755 "$tmp/gitmux" ~/.local/bin/gitmux
	rm -r "$tmp"
fi

[ -f ~/.bashrc ] && [ ! -e ~/.bashrc.before-dotfiles ] && cp ~/.bashrc ~/.bashrc.before-dotfiles
clean_bashrc
cat >> ~/.bashrc <<EOF
$start
if [[ \$- == *i* && -d ~/.dotfiles ]]; then
	export INPUTRC=~/.dotfiles/bash_files/.inputrc
	. ~/.dotfiles/bash_files/.history_settings
	. ~/.dotfiles/bash_files/.bash_aliases
	. ~/.config/fzf/.fzf.bash
fi
$end
EOF

echo "Done. Open a new terminal and type: t"
command -v tmux >/dev/null || echo "tmux is missing: sudo apt install tmux tree fd-find bat vim wl-clipboard"
