# Packages

Single source of truth for Homebrew names. `docs/install-macos.md` must match this file.

Verified 2026-09-29 against the Homebrew API (`brew info --json=v2`) on Homebrew 7.0.6. Formulae are installed with `brew install`, casks with `brew install --cask`.

Legend:

| Mark | Meaning |
| --- | --- |
| formula | `brew install <name>` |
| cask | `brew install --cask <name>` |
| `manual` | Not in Homebrew. See the Manual installs table |
| UNVERIFIED | Behavior not confirmed |

## Base

| Tool | Used by | Where | Kind | Name |
| --- | --- | --- | --- | --- |
| git | lazy.nvim bootstrap, clone | `nvim/.config/nvim/lua/callo/lazy.lua` | formula | git |
| stow | install | all packages | formula | stow |
| Xcode command line tools | C compiler for treesitter parsers | `nvim/.config/nvim/lua/plugins/treesitter.lua` | manual | `xcode-select --install` |

## zsh

| Tool | Used by | Where | Kind | Name |
| --- | --- | --- | --- | --- |
| oh-my-zsh | framework | `zsh/.zshrc` | manual | see Manual installs |
| zoxide | `zoxide init` | `zsh/.zshrc` | formula | zoxide |
| eza | `ls`, `ll`, `la`, `l` aliases | `zsh/.zshrc` | formula | eza |
| yt-dlp | `ytdl-mp4` | `zsh/.zshrc` | formula | yt-dlp |
| openjdk | Java, on PATH from `/opt/homebrew/opt/openjdk/bin` | `zsh/.zshrc` | formula | openjdk |
| go | `GOPATH/bin` on PATH | `zsh/.zshrc` | formula | go |
| bun | PATH, completions | `zsh/.zshrc` | formula | bun |
| rustup | `~/.cargo/env` | `zsh/.zshrc` | formula | rustup |
| uv | Python environments and notebook kernels | `docs/troubleshooting.md` | formula | uv |
| Emacs | `emacs`, which runs `/Applications/Emacs.app` | `zsh/.zshrc` | cask | emacs-app |
| ctags | `ctags` alias to `/opt/homebrew/bin/ctags` | `zsh/.zshrc` | formula | universal-ctags |
| node, npm | `~/.npm-global/bin` on PATH | `zsh/.zshrc` | formula | node |

## emacs

| Tool | Used by | Where | Kind | Name |
| --- | --- | --- | --- | --- |
| cmake, libtool | building vterm, the terminal in Emacs | `rc/terminal-rc.el` | formula | cmake, libtool |
| Xcode command line tools | C compiler for vterm and the Typst grammar | `rc/terminal-rc.el`, `init.el` | manual | `xcode-select --install` |

## tmux

| Tool | Used by | Where | Kind | Name |
| --- | --- | --- | --- | --- |
| tmux | multiplexer | `tmux/.tmux.conf` | formula | tmux |
| fzf | tmux-sessionizer picker | `bin/tmux-sessionizer` | formula | fzf |
| hopes | `prefix t` popup | `bin/hopes` | manual | `github.com/AmaneKai/hopes`, expected at `~/go/bin/hopes` |

`pbcopy` ships with macOS.

## rifo and pobu

| Tool | Used by | Where | Kind | Name |
| --- | --- | --- | --- | --- |
| Rifo | tabbed windows | `rifo/.config/rifo/config` | formula | amanekai/tap/rifo |
| Pobu | launcher | `pobu/.config/pobu/config` | formula | amanekai/tap/pobu |

## ghostty

| Tool | Used by | Where | Kind | Name |
| --- | --- | --- | --- | --- |
| Ghostty | terminal | `ghostty/.config/ghostty/config` | cask | ghostty |
| JetBrains Mono Nerd Font | `font-family`, eza icons | `ghostty/.config/ghostty/config` | cask | font-jetbrains-mono-nerd-font |

## nvim

| Tool | Used by | Where | Kind | Name |
| --- | --- | --- | --- | --- |
| Neovim 0.12+ | editor, nvim-treesitter `main` | `nvim/.config/nvim` | formula | neovim |
| tree-sitter-cli | nvim-treesitter `main` parser builds | `lua/plugins/treesitter.lua` | formula | tree-sitter-cli |
| ripgrep | telescope live grep | `lua/plugins/telescope.lua` | formula | ripgrep |
| fd | telescope find files | `lua/plugins/telescope.lua` | formula | fd |
| luarocks | lazy.nvim rockspecs | `lua/callo/lazy.lua` | formula | luarocks |
| ruff | `ruff_format` | `lua/plugins/conform.lua` | formula | ruff |
| prettier | JSON, CSS, HTML, Markdown, Svelte formatting | `lua/plugins/conform.lua` | formula | prettier |
| eslint_d | JS, TS, Svelte formatting | `lua/plugins/conform.lua` | formula | eslint_d |
| ipython | iron.nvim REPL | `lua/plugins/python.lua` | formula | ipython |
| jupytext | `.ipynb` as `.py` | `lua/plugins/python.lua` | formula | jupytext |
| bun | ipynb-peek server | `lua/plugins/ipynb-peek.lua` | formula | bun |
| node, npm | js-debug | `lua/plugins/dap.lua` | formula | node |
| gdb | C, C++, Rust debugging | `lua/plugins/dap.lua` | formula | gdb, does not run on Apple silicon, UNVERIFIED on Intel |
| jdtls | Java language server | `after/ftplugin/java.lua` | formula | jdtls |
| delve | Go debugging | `lua/plugins/dap.lua` | formula | delve |
| debugpy | Python debugging | `lua/plugins/dap.lua` | manual | see Manual installs |
| js-debug | JavaScript, TypeScript debugging | `lua/plugins/dap.lua` | manual | see Manual installs |
| netcoredbg | C# debugging | `lua/plugins/dap.lua` | manual | see Manual installs |

Language servers other than jdtls are installed by mason.nvim (`lua/plugins/lsp.lua`). Lombok is optional: place `lombok.jar` at `~/.local/share/lombok/lombok.jar`. Debug adapter paths in `dap.lua` match the Manual installs recipes.

## scripts

| Tool | Used by | Where | Kind | Name |
| --- | --- | --- | --- | --- |
| fconv | Converting media and documents | its own repo, [AmaneKai/fconv](https://github.com/AmaneKai/fconv) | go | `go install github.com/AmaneKai/fconv@latest` |
| ffmpeg, ffprobe | fconv | media | formula | ffmpeg |
| ImageMagick | fconv | WebP, as Homebrew's ffmpeg is built without it | formula | imagemagick |
| LibreOffice | fconv | documents | cask | libreoffice |

`git-purge`, `tidy`, `organize-downloads`, `organize-screenshots` and `cleanup-dsstore` use only git and macOS tools. So does `remap-keys` in the `keyboard` package.

## README diagram

| Tool | Used by | Where | Kind | Name |
| --- | --- | --- | --- | --- |
| Typst | drawing the diagram, only needed to change it | `docs/images/setup.typ` | formula | typst |

## Manual installs

| Tool | Command |
| --- | --- |
| Homebrew | `/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"` |
| oh-my-zsh | `sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended --keep-zshrc` |
| Rust toolchain | `rustup default stable` after `brew install rustup` |
| npm global prefix | `mkdir -p ~/.npm-global && npm config set prefix ~/.npm-global` |
| debugpy | `python3 -m venv ~/.local/share/nvim/debugpy && ~/.local/share/nvim/debugpy/bin/pip install debugpy` |
| js-debug | `mkdir -p ~/.local/share/nvim && curl -fsSL https://github.com/microsoft/vscode-js-debug/releases/download/v1.140.0/js-debug-dap-v1.140.0.tar.gz \| tar -xz -C ~/.local/share/nvim` (creates `js-debug/`) |
| netcoredbg | `curl -fsSL -o /tmp/netcoredbg.zip https://github.com/Samsung/netcoredbg/releases/latest/download/netcoredbg-osx-arm64.zip && unzip -oq /tmp/netcoredbg.zip -d ~/.local/share && ln -sf ~/.local/share/netcoredbg/netcoredbg ~/.local/bin/netcoredbg` (Apple silicon only) |
