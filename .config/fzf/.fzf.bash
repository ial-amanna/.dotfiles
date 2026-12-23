# Setup fzf
# ---------
# Prefer a user-installed fzf over an apt/packaged one.
# $HOME/.fzf is the default of fzf's install script; $HOME/tools/fzf is also used.
for _fzf_bin in "$HOME/tools/fzf/bin" "$HOME/.fzf/bin"; do
    if [[ -d "$_fzf_bin" && ":$PATH:" != *":$_fzf_bin:"* ]]; then
        PATH="$_fzf_bin:$PATH"
    fi
done
unset _fzf_bin

if [[ -f "$HOME/.config/fzf/fzf-git.sh" ]]; then
    source "$HOME/.config/fzf/fzf-git.sh"
fi

# Convenience wrappers around the shared preview script
treefit()             { "$HOME/.config/fzf/preview.sh" tree "${1:-.}"; }
fzf_preview_f_or_d()  { "$HOME/.config/fzf/preview.sh" "$1"; }

# fzf preview/option settings (preview logic lives in preview.sh)
export FZF_DEFAULT_OPTS="--height=90% --layout=reverse --info=inline --bind change:first"
export FZF_CTRL_T_OPTS="$FZF_DEFAULT_OPTS \
  --preview='[ -z {q} ] && \"\$HOME/.config/fzf/preview.sh\" tree . || \"\$HOME/.config/fzf/preview.sh\" {}' \
  --bind shift-up:preview-page-up,shift-down:preview-page-down \
  --bind 'ctrl-a:select-all'"
export FZF_ALT_C_OPTS="$FZF_DEFAULT_OPTS \
  --preview='[ -z {q} ] && \"\$HOME/.config/fzf/preview.sh\" tree . || \"\$HOME/.config/fzf/preview.sh\" tree {}' \
  --bind shift-up:preview-page-up,shift-down:preview-page-down"
# without fd, fzf uses its own file search
command -v fd >/dev/null && export FZF_CTRL_T_COMMAND='fd -HI --ignore-file $HOME/.config/fzf/.fzffdignore'
command -v fd >/dev/null && export FZF_ALT_C_COMMAND='fd -HI --type d --ignore-file $HOME/.config/fzf/.fzffdignore'

# `fzf --bash` requires fzf >= 0.48. On machines with only the older
# apt-packaged fzf, fall back to its bundled bindings instead of erroring.
if _fzf_integration="$(fzf --bash 2>/dev/null)"; then
    eval "$_fzf_integration"
    unset _fzf_integration
else
    [[ -f /usr/share/doc/fzf/examples/completion.bash ]] && source /usr/share/doc/fzf/examples/completion.bash
    [[ -f /usr/share/doc/fzf/examples/key-bindings.bash ]] && source /usr/share/doc/fzf/examples/key-bindings.bash
fi
