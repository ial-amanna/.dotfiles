# Dotfiles

A fork of [nikxk/.dotfiles](https://github.com/nikxk/.dotfiles) by Nikhil Sethukumar, set up for Ubuntu with bash.

```bash
sudo apt install tmux tree fd-find bat vim wl-clipboard
git clone https://github.com/ial-amanna/.dotfiles.git ~/.dotfiles
~/.dotfiles/install.sh
```

Open a new terminal and type `t` to start tmux. `install.sh --remove` undoes the setup.

Other Linux systems work too: install the same tools with your package manager. Only git, curl and tmux are required.

Differences from the original:

- `install.sh` sets up tmux, its plugins, gitmux and fzf. It keeps your own `.bashrc` and adds one marked block to it.
- Windows are named by tmux itself, so no Python package is needed.
- The `muxile` plugin is left out, because it shares the terminal through an outside server.
- gitmux is found in `~/.local/bin` as well as `~/go/bin`.

The original README follows.

---
# Setting up this repo

After [connecting to GitHub with SSH](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent), 

```bash
git clone git@github.com:nikxk/.dotfiles.git ~/.dotfiles
```
Then add symlinks to necessary dotfiles:
```bash
ln -s $HOME/.dotfiles/<filename> <filename>
```
In particular, consider [.bashrc](./.bashrc), [.zshrc](./.zshrc), [.tmux.conf](./.tmux.conf), [.bash_logout](./.bash_logout), [.config/fzf](./.config/fzf), [.config/gitui](./.config/gitui) and [.config/nvim](./.config/nvim).

> Note: `.config/fzf` is required by both `.bashrc` and `.zshrc` (it holds `.fzf.bash` / `.fzf.zsh` and the shared `preview.sh`). For anything under `~/.config/`, use an absolute path — `ln -s ~/.dotfiles/.config/fzf ~/.config/fzf` — since relative symlinks resolve from the symlink's own directory, not your cwd.

Add the essential packages listed below. 
To set up tmux, install the [tmux plugin manager](https://github.com/tmux-plugins/tpm) and [gitmux](https://github.com/arl/gitmux).

# Useful packages

Here are some useful packages.

- Essentials

   ```
   tree git vim tmux htop 
   net-tools openssh-client openssh-server neofetch curl 
   ```
- After installing [rust](https://rust-lang.org/tools/install/) (`curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh`), install using `cargo install --locked`:
  - [`ripgrep`](https://github.com/BurntSushi/ripgrep) - `rg`, alternative to grep
  - [`fd-find`](https://github.com/sharkdp/fd) - `fd`, alternative to find
  - [`bat`](https://github.com/sharkdp/bat) - `bat`, alternative to cat
  - [`dua-cli`](https://github.com/Byron/dua-cli) - `dua i`, tracking memory usage per file/directory with a nice terminal interface
  - [`bottom`](https://github.com/ClementTsang/bottom) - `btm`, resource usage visualizer
  - [`tlrc`](https://github.com/tldr-pages/tldr) - `tldr`, quick help for usual commands
  - [`gitui`](https://github.com/gitui-org/gitui) - `gitui`, terminal UI for git

- [`copyq`](https://github.com/hluk/CopyQ) for a clipboard manager. For adding to Wayland-GNOME, add a keyboard shortcut "Super + V" as `copyq toggle` (also see [this issue](https://github.com/hluk/CopyQ/issues/1243))

- [fzf](https://github.com/junegunn/fzf) for fuzzy finding, navigating through the file system. The user install is looked up at `$HOME/.fzf` (the default location used by fzf's install script) and `$HOME/tools/fzf`, and is preferred over an apt-packaged fzf; if only an older apt fzf (< 0.48, no `fzf --bash`/`--zsh`) is present, its bundled key bindings are used as a fallback.

  `C-t` for getting files, `M-c` for changing directories and `C-r` for using bash commands in bash history. Some add-ons are provided [here](./.config/fzf/.fzf.bash). Helps with [git](https://github.com/junegunn/fzf-git.sh) as well.

- [texlive](https://www.tug.org/texlive/quickinstall.html) for compiling LaTeX documents

Also check out 
- [peek](https://github.com/phw/peek) for recording the screen to gifs
- [broot](https://github.com/Canop/broot) as a file explorer
- [scrcpy](https://github.com/Genymobile/scrcpy) for interacting with Android phones
- [kwin-gestures](https://github.com/taj-ny/InputActions) for additional touchpad gestures on KDE Plasma, add [this](https://github.com/peterfajdiga/kwin4_effect_geometry_change) to smoothen
- `gnome-shell-extension-system-monitor`
- `gnome-tweaks`

---
# TMUX config

The `prefix` is `C-Space`.

1. Copy mode:
   
   Enter the vi copy mode using `prefix + [`. Use `v` to select (then `C-v` for rectangle selection) or `V` to select lines, `y` to yank and quit.
1. Use `prefix + C-s` to save the tmux sessions, windows and pane paths and positions. This is reloaded across system reboots or on `prefix + C-r`.
1. Use `prefix + I` to install new plugins, and `prefix + R` to re-source the tmux config file.

## Pane/Window/Session management

### Creation

They open in the same path as the current pane.

- Pane: `prefix + -` to split vertically, `prefix + =` to split horizontally
- Window: `prefix + c`
- Session: `prefix + C` and enter the name of the new session

### Switching

1. Switch panes: `M-Left`, `M-Right`, `M-Up`, `M-Down` or `M-h`, `M-l`, `M-k`, `M-j` to go left, right, up or down respectively.
1. Switch windows: `M-J` for previous, `M-K` for next, `C-\` for last
1. Switch sessions: `M-H` for previous, `M-L` for next

### Kill

`C-d` on a terminal closes it. Otherwise:

- Kill pane: `prefix + x`
- Kill window: `prefix + k`
- Kill session: `prefix + K`

### Breaking

- Break pane into window: `prefix + b`
- Break window into session: `prefix + B` and enter session name

### Other

- Maximize/minimize pane: `C-q`


---
`C-x` means Ctrl+x pressed together, `M-x` means Alt+x pressed together
