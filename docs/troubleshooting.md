# Troubleshooting

Symptom, cause, fix.

## Shell

| Symptom | Cause | Fix |
| --- | --- | --- |
| `zsh: command not found: eza` or `zoxide` | Not installed | `brew install eza zoxide`. See `docs/packages.md` |
| `tmux-sessionizer: command not found` | `~/Dotfiles/bin` not on `PATH`, or repo cloned elsewhere | `.zshrc` resolves the repo from its own symlink. Run `exec zsh` and check `echo $DOTFILES` |
| `ls` prints an eza error about `--icons` | Old alias `eza --icons` on a newer eza | Repo uses `--icons=auto`. Restow zsh if an old copy is linked |
| `git purge` only deletes the local branch | A `purge` git alias shadows the `git-purge` script | Remove the alias from `~/.gitconfig`. The repo config has none |
| Files in `~/Downloads` move by themselves | `.zshrc` runs `tidy` once a day, which sorts files older than a day | Expected. Remove `tidy` from the end of `.zshrc` to stop it |
| `~/Pictures` top-level files move into `other/` | `organize-screenshots` sorts everything left at the top level | Expected behavior of the config |

## tmux

| Symptom | Cause | Fix |
| --- | --- | --- |
| Selection does not reach the macOS clipboard | Older config piped to `xclip` | Restow tmux. The config pipes to `pbcopy` |
| `prefix t` popup closes at once | hopes is missing | Run `hopes` in a shell: the error names the path it expects |
| `prefix f` or the jump keys do nothing | `$DOTFILES` unset in tmux | `tmux source-file ~/.tmux.conf`. The config sets it from the `~/.tmux.conf` symlink |
| `prefix L` opens nothing | `~/Projects` does not exist | Create it or remove the binding |

## Windows and launcher

| Symptom | Cause | Fix |
| --- | --- | --- |
| A rifo key does nothing | A mistake in the config, or another app took the key | Run `rifo reload-config`, then read the end of `~/Library/Logs/rifo.log` |
| `⌘Space` opens Spotlight | Spotlight still has the shortcut | Turn it off in System Settings, Keyboard, Keyboard Shortcuts, Spotlight |
| `C-SPC` does nothing in Emacs | macOS uses it to switch input sources | Turn off "Select the previous input source" in the same place, under Input Sources |

## Keyboard

| Symptom | Cause | Fix |
| --- | --- | --- |
| `\` and Backspace are not swapped | `hidutil` has no Input Monitoring permission. macOS still reports the swap as set | Allow it as in the [install guide](install-macos.md#3-allow-the-key-swaps), then run `remap-keys` |
| No key is swapped | The login job did not run, or this Mac's keyboard has another ID | Run `remap-keys`. If nothing changes, find the ID with `hidutil list` and change it in both files in `keyboard/` |
| The keys are too strange right now | | `remap-keys --reset`: every key is normal until the next login |

## Neovim

| Symptom | Cause | Fix |
| --- | --- | --- |
| lazy.nvim errors on plenary or rockspec | luarocks missing | `brew install luarocks`, or set `rocks = { enabled = false }` in `lazy.setup` |
| nvim-treesitter fails to build parsers | Neovim below 0.12, tree-sitter-cli below 0.26.1, or no C compiler | `brew upgrade neovim tree-sitter-cli`, `xcode-select --install` |
| `<leader>f` formats nothing | Formatter missing (ruff, prettier, eslint_d) | Install per `docs/packages.md` |
| No completion or hover from a language server | Server not installed, or not attached | `:Mason` to install, `:LspInfo` to check the attached servers |
| Java has no completion or diagnostics | `jdtls` not on `PATH`, or no project root marker found | `brew install jdtls`, then open the file from a Maven, Gradle or git project. Clear a broken index with `rm -rf ~/.cache/nvim/jdtls` |
| `<leader>cc` says no configuration for the filetype | No adapter defined for that language | Supported: C, C++, Rust, Python, Go, JS, TS, C#. See `docs/neovim.md` |
| Debug session starts and exits at once | Adapter not installed or not at the expected path | Check `dlv version`, `netcoredbg --version`, `ls ~/.local/share/nvim/js-debug/src/dapDebugServer.js`, `~/.local/share/nvim/debugpy/bin/python -c "import debugpy"` |
| C, C++ or Rust debugging cannot start | `gdb` does not run on Apple silicon | No fix in the repo. lldb is not configured |
| C, C++ or Rust breakpoints never hit | Binary built without debug info | Build with `-g` (C, C++) or a debug profile (`cargo build`) |
| ipynb-peek fails to open | Server dependencies missing | `cd ~/.local/share/nvim/lazy/ipynb-peek.nvim/server && bun install` |
| Notebook kernel not found | No kernel for the project `.venv` | In the project: `uv pip install ipykernel && .venv/bin/python -m ipykernel install --user --name <name>` |

## Stow

| Symptom | Cause | Fix |
| --- | --- | --- |
| `existing target is neither a link nor a directory` | Real file at the target | Move the file away, then stow |
| Conflict on a dangling symlink | Old link to a moved or deleted repo | Remove the link, then stow |
| Links broken after moving or renaming the repo | Links are relative to the old path | `stow -D <pkgs>` first, then move, then `stow <pkgs>` |
| Editing a stowed file with `sed -i ''` replaced the link | `sed -i` writes a new file | Edit through the repo path, not the link |
| New files show up inside the repo | Stow folded a whole directory (for example `~/.local/bin`) into a link | `stow -D <pkg>`, move non-repo files out, `mkdir -p` the real directory, stow again |
| `.DS_Store` files show in `git status` | Finder | Already in `.gitignore`. `cleanup-dsstore` deletes them under `$HOME` |
