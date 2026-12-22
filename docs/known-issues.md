# Known issues

Open problems in the configs, and values that only fit this Mac.

## Problems

| Item | Effect |
| --- | --- |
| `superfile` is not linked | superfile keeps its own copy of `config.toml`, which differs from the repo. To use the repo's, move that copy away and run `stow superfile` |
| `credential.helper = store` in `git/.gitconfig` | Saves tokens as plain text in `~/.git-credentials`. `osxkeychain` is the safer choice on macOS |
| gdb | C, C++ and Rust debugging in Neovim does not run on Apple silicon |

## Hardcoded values

| File | Value |
| --- | --- |
| `zsh/.zshrc` | `Python/3.14`, `/opt/homebrew/opt/openjdk`, `/opt/homebrew/bin/ctags`, `/Applications/Emacs.app` |
| `zsh/.zshrc` | `schd` opens `~/College/Schedule/Y2T3/image.png` |
| `bin/tmux-sessionizer` | Folders searched: `~/Github`, `~/Codes`, `~/College`, `~/Downloads`, `~/Pictures/*`, `~/Projects/*` |
| `bin/hopes` | Where each build of hopes is |
| `tmux/.tmux.conf` | Jump keys for the same folders, and `~/Dotfiles/bin/hopes` |
| `emacs/.emacs.d/rc/org-mode-rc.el` | `~/Documents/Agenda/` |
| `nvim/.config/nvim/lua/callo/set.lua` | `shell = "/bin/bash"` |
| `nvim/.config/nvim/lua/plugins/dap.lua` | Debug adapters under `~/.local/share/nvim` |
| `git/.gitconfig` | Name and email |

## Kept on purpose

| Item | Reason |
| --- | --- |
| `<leader>s` and `<leader>j` in Neovim | They are also the start of the spell (`<leader>ss`) and iron.nvim (`<leader>j*`) keys, so they wait for `timeoutlen`. Kept for muscle memory |
| `organize-screenshots` moves every other top-level file in `~/Pictures` into `other/` | Intended |
| `discord/nocturnal-mod-old.theme.css` imports remote CSS | The theme needs it |
