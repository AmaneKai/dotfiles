# Dotfiles

Command line tools and shell, editor and git configs, managed with GNU stow. No desktop, window manager or theming.

## Stow packages

| Package | Configures | Target |
| --- | --- | --- |
| fish | fish shell | `~/.config/fish/` |
| git | git user and aliases | `~/.gitconfig` |
| nvim | Neovim | `~/.config/nvim/` |
| scripts | fconv, git-purge, organize-downloads, organize-screenshots, cleanup-dsstore, ss-path | `~/.local/bin/` |
| tmux | tmux | `~/.tmux.conf` |
| zsh | zsh with oh-my-zsh | `~/.zshrc` |

Not stowed: `bin/` (added to PATH by zsh and fish), `extras/` (tools for other machines, see `extras/g14-power`).

## Quick start

1. Clone and check out `g14`. `~/Dotfiles` is the default location; zsh, fish and tmux resolve the real path from the symlinks.
2. Run `mkdir -p ~/.config ~/.local/bin`.
3. From `~/Dotfiles`, run `stow <packages>`.

## Docs

| File | Content |
| --- | --- |
| [docs/neovim.md](docs/neovim.md) | Neovim plugins, languages, keymaps |
| [docs/fconv.md](docs/fconv.md) | fconv converter usage |
