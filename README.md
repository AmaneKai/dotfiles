# Dotfiles

Shell, terminal and editor configs for macOS, managed with GNU stow. The Linux setup lives on the `linux` branch. The two branches never merge.

## Stow packages

| Package | Configures | Target |
| --- | --- | --- |
| aerospace | AeroSpace tiling, tabbed (accordion) by default like the g14-i3 session | `~/.config/aerospace/aerospace.toml` |
| emacs | Emacs, adapted from [rexim/dotfiles](https://github.com/rexim/dotfiles) | `~/.emacs.d/` |
| ghostty | ghostty terminal | `~/.config/ghostty/config` |
| git | git user and aliases | `~/.gitconfig` |
| nvim | Neovim | `~/.config/nvim/` |
| scripts | fconv, git-purge, organize-downloads, organize-screenshots, cleanup-dsstore | `~/.local/bin/` |
| superfile | superfile (`spf`) | `~/Library/Application Support/superfile/` |
| tmux | tmux | `~/.tmux.conf` |
| zsh | zsh with oh-my-zsh | `~/.zshrc` |

Not stowed: `bin/` (added to `PATH` by zsh), `discord/` (copy by hand), `aerospace-tabs/` (menu bar list of the windows in the current AeroSpace workspace, and `alt+h/l` to cycle them; build with `aerospace-tabs/build.sh`, AeroSpace starts it at login).

## Quick start

1. Install packages: [docs/install-macos.md](docs/install-macos.md).
2. Clone to `~/Dotfiles`. zsh and tmux resolve the real path from the symlinks.
3. Run `mkdir -p ~/.config ~/.local/bin ~/.emacs.d`.
4. From `~/Dotfiles`, run `stow emacs ghostty git nvim scripts tmux zsh`.
5. Run `exec zsh`, then start `nvim` once so lazy.nvim installs plugins.
6. Run the verify table at the end of the install guide.

## Docs

| File | Content |
| --- | --- |
| [docs/packages.md](docs/packages.md) | tool to Homebrew name matrix, single source of truth |
| [docs/install-macos.md](docs/install-macos.md) | fresh install on macOS |
| [docs/emacs.md](docs/emacs.md) | Emacs beginner guide and keys |
| [docs/neovim.md](docs/neovim.md) | Neovim plugins, languages, keymaps |
| [docs/fconv.md](docs/fconv.md) | fconv converter usage |
| [docs/troubleshooting.md](docs/troubleshooting.md) | symptom, cause, fix |
| [docs/known-issues.md](docs/known-issues.md) | bugs and hardcoded values in configs |
