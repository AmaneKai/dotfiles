# Neovim

Config in `nvim/.config/nvim`. Plugin manager: lazy.nvim. Leader: `Space`. Local leader: `\`. LSP through mason.nvim and nvim-lspconfig, Java through nvim-jdtls; debugging through nvim-dap. External tools: see `docs/packages.md`.

## Plugins

| Plugin | Purpose | Spec |
| --- | --- | --- |
| folke/lazy.nvim | plugin manager | `lua/callo/lazy.lua` |
| nvim-lua/plenary.nvim | library | `lua/plugins/init.lua` |
| mason-org/mason.nvim, mason-org/mason-lspconfig.nvim, neovim/nvim-lspconfig | language servers, installed and enabled | `lua/plugins/lsp.lua` |
| mfussenegger/nvim-jdtls | Java language server | `lua/plugins/java.lua`, `after/ftplugin/java.lua` |
| mfussenegger/nvim-dap, rcarriga/nvim-dap-ui, nvim-neotest/nvim-nio | debugger, UI | `lua/plugins/dap.lua` |
| mfussenegger/nvim-dap-python, leoluz/nvim-dap-go | Python, Go debug configs | `lua/plugins/dap.lua` |
| saghen/blink.cmp, friendly-snippets, blink-cmp-spell | completion (lsp, path, snippets, buffer) | `lua/plugins/blink.lua` |
| stevearc/conform.nvim | formatting | `lua/plugins/conform.lua` |
| nvim-treesitter/nvim-treesitter (`main`) | parsers, highlight | `lua/plugins/treesitter.lua` |
| nvim-telescope/telescope.nvim | fuzzy finder | `lua/plugins/telescope.lua` |
| ThePrimeagen/harpoon (`harpoon2`) | file marks | `lua/plugins/harpoon.lua` |
| tpope/vim-fugitive | git | `lua/plugins/fugitive.lua` |
| nvim.undotree (built in) | undo tree | `lua/callo/remap.lua` |
| stevearc/oil.nvim | file explorer with Emacs dired keys | `lua/plugins/oil.lua`, `lua/callo/dired/` |
| lewis6991/gitsigns.nvim | git signs, blame on the current line | `lua/plugins/gitsigns.lua` |
| stevearc/quicker.nvim | editable quickfix list | `lua/plugins/quicker.lua` |
| nvim-mini/mini.surround | add, delete, replace surroundings | `lua/plugins/surround.lua` |
| windwp/nvim-autopairs, nvim-ts-autotag | brackets, HTML tags | `lua/plugins/autopairs.lua` |
| mattn/emmet-vim | HTML expansion | `lua/plugins/emmet.lua` |
| NvChad/nvim-colorizer.lua | color previews | `lua/plugins/tailwind.lua` |
| rose-pine/neovim, folke/tokyonight.nvim | colorschemes (rose-pine active) | `lua/plugins/colors.lua` |
| Vigemus/iron.nvim, goerz/jupytext.vim | Python REPL, notebooks as `.py` | `lua/plugins/python.lua` |
| AmaneKai/ipynb-peek.nvim | notebook preview | `lua/plugins/ipynb-peek.lua` |
| iamcco/markdown-preview.nvim | Markdown preview in browser | `lua/plugins/markdown.lua` |
| brianhuster/live-preview.nvim | live preview of HTML, Markdown, AsciiDoc and SVG | `lua/plugins/live-preview.lua` |
| spell-config (local) | prose keymaps, built-in `spell` off (ltex_plus checks instead) | `lua/plugins/spell.lua` |

## Languages

| Language | Debug adapter | Formatter | Indent |
| --- | --- | --- | --- |
| C | gdb (`gdb --interpreter=dap`) | none | 4 spaces |
| C++ | gdb | none | 2 spaces |
| Rust | gdb | none | 4 spaces |
| Python | debugpy (nvim-dap-python) | ruff_format | 4 spaces |
| Go | delve (nvim-dap-go) | none | 4 spaces |
| JavaScript, TypeScript | js-debug (`pwa-node`) | eslint_d | 2 spaces |
| C# | netcoredbg | none | 4 spaces |
| Svelte | none | prettier, eslint_d | 2 spaces |
| HTML, CSS, JSON | none | prettier | 2 spaces |
| Markdown | none | prettier | 4 spaces |
| Java | none | none | 4 spaces |
| everything else | none | none | 4 spaces |

Language servers:

| Server | Languages | Source |
| --- | --- | --- |
| clangd, gopls, pyright, lua_ls, ts_ls, tinymist | C and C++, Go, Python, Lua, JavaScript and TypeScript, Typst | mason (`ensure_installed`), enabled with `vim.lsp.enable` |
| ltex_plus (ltex-ls-plus) | grammar and spelling for Markdown and Typst | mason (`ensure_installed`), enabled with `vim.lsp.enable` |
| jdtls | Java | `jdtls` on `PATH`, started per buffer by `after/ftplugin/java.lua` |

ltex_plus is LanguageTool: `en-US`, picky rules on (`enablePickyRules` in `lua/plugins/lsp.lua`). Custom words go in `nvim/.config/nvim/spell/ltex-dictionary.txt`, one per line, read at startup. "Add to dictionary" in the code action lasts only for the session. The first start is slow while the server loads.

jdtls uses one workspace per project under `~/.cache/nvim/jdtls/`, heap 1g to 4g, and loads `~/.local/share/lombok/lombok.jar` when present. Root markers: `pom.xml`, `build.gradle`, `build.gradle.kts`, `settings.gradle`, `mvnw`, `gradlew`, `.git`.

Adapter locations:

| Adapter | Expected at |
| --- | --- |
| gdb, delve (`dlv`), netcoredbg, node | on `PATH` |
| js-debug | `~/.local/share/nvim/js-debug/src/dapDebugServer.js` |
| debugpy | `~/.local/share/nvim/debugpy/bin/python` venv, else system `python3` with debugpy |

Launch configs: C, C++, Rust and C# prompt for the program path (C# starts in `bin/Debug/`). JavaScript and TypeScript launch the current file or attach to a process. Python and Go use the configs from nvim-dap-python and nvim-dap-go.

Treesitter parsers: vimdoc, javascript, typescript, lua, rust, jsdoc, bash, html, css, tsx, json, go, markdown, markdown_inline, kotlin, svelte, python, c, cpp, c_sharp.

## Keymaps: general

| Key | Mode | Action |
| --- | --- | --- |
| `<leader>pv` | n | dired (oil.nvim) in the current folder |
| `<leader>pr` | n | dired in the project root |
| `<leader>nf` | n | new file relative to current file |
| `<leader>nF` | n | new file from cwd |
| `J`, `K` | v | move selection down, up |
| `J` | n | join lines, keep cursor |
| `U` | n | redo |
| `<C-d>`, `<C-u>`, `n`, `N` | n | scroll or search, centered |
| `<leader>p` | x | paste without yanking |
| `<leader>y`, `<leader>Y` | n, v | yank to clipboard |
| `<leader>d` | n, v | delete to void register |
| `<C-c>` | i | Esc |
| `<leader>s` | n | substitute word under cursor |
| `<leader>x` | n | `chmod +x` current file |
| `<leader>nh` | n | clear search highlight |
| `<leader>+`, `<leader>-` | n | increment, decrement |
| `<C-k>`, `<C-j>` | n | quickfix next, prev |
| `<leader>k`, `<leader>j` | n | location list next, prev |
| `<leader>ee` | n | Go `if err != nil` snippet |
| `<leader><leader>` | n | source current file |
| `<leader>tt` | n | terminal split |
| `<leader>gr`, `<leader>gb`, `<leader>gt` | n | `./gradlew` run, build, test |
| `<leader>u` | n | undotree |
| `<leader>f` | n | format with conform |

## Keymaps: LSP

Set on attach, buffer-local.

| Key | Action |
| --- | --- |
| `gd`, `<leader>gd` | go to definition |
| `<leader>gD` | go to declaration |
| `<leader>gi` | go to implementation |
| `<leader>gR` | references |
| `<leader>rn` | rename |
| `<leader>ca` | code action |
| `<leader>gl` | line diagnostics |

## Keymaps: navigation

| Key | Action |
| --- | --- |
| `<leader>pf` | find files |
| `<C-p>` | git files |
| `<leader>ps` | live grep |
| `<leader>pws` | grep word under cursor |
| `<leader>pb` | buffers |
| `<leader>vh` | help tags |
| `<leader>a` | harpoon add |
| `<C-e>` | harpoon menu |
| `<C-h>`, `<C-n>`, `<C-s>`, `<C-t>` | harpoon 1 to 4 |

## Keymaps: dired

`<leader>pv` opens the folder as a list with Emacs dired's single-key commands.

| Key | Action |
| --- | --- |
| `R`, `C` | rename, copy |
| `+` | make a directory |
| `%` | new file |
| `i` or `<C-x><C-q>` | edit the names as text |
| `<C-c><C-c>`, `<C-c><C-k>` | save, abort the edit |

Deleted files go to the Trash. The rest of the keys are in `lua/callo/dired/init.lua`.

## Keymaps: debug

| Key | Action |
| --- | --- |
| `<leader>b` | toggle breakpoint |
| `<leader>B` | conditional breakpoint |
| `<leader>cc` | start or continue |
| `<leader>cn` | step over |
| `<leader>ci` | step into |
| `<leader>co` | step out |
| `<leader>cl` | run last config |
| `<leader>cq` | stop |
| `<leader>cr` | toggle REPL |
| `<leader>cu` | toggle UI (opens and closes automatically with the session) |

## Keymaps: git

| Key | Action |
| --- | --- |
| `<leader>gs` | fugitive status |
| `<leader>p` | push (fugitive buffer) |
| `<leader>P` | pull --rebase (fugitive buffer) |
| `<leader>t` | `:Git push -u origin ` (fugitive buffer) |
| `gu`, `gh` | diffget left, right |

## Keymaps: previews and REPL

| Key | Action | Scope |
| --- | --- | --- |
| `<leader>md` | markdown-preview toggle | Markdown |
| `<leader>ls`, `<leader>lc` | live preview start, stop | global |
| `<leader>jj`, `<leader>jf` | iron send line, file | global |
| `<leader>jr` | iron send selection (v) | global |
| `<leader>jc`, `<leader>ja` | iron send `# %%` cell, all cells | global |
| `<leader>jt`, `<leader>jo`, `<leader>jh` | iron toggle, open, hide REPL | global |
| `<leader>jR`, `<leader>jq`, `<leader>jl` | iron restart, exit, clear | global |
| `<leader>j<space>` | iron interrupt | global |
| `<leader>io`, `<leader>ic`, `<leader>ir`, `<leader>iR`, `<leader>iK` | ipynb-peek open, close, run cell, run all, restart kernel | `.ipynb` |
| `<leader>ss`, `<leader>sc` | grammar and spell diagnostics toggle, fix suggestion (code action) | typst, markdown, text, tex |
| `]s`, `[s` | next, previous issue | typst, markdown, text, tex |
| `<C-y>` | emmet leader | HTML, CSS, JS, JSX, TSX |
| `<C-Space>` | completion menu, docs | insert |

## Settings

| Option | Value |
| --- | --- |
| Indent | 4 spaces. 2 spaces for webdev (JS, TS, JSX, TSX, HTML, CSS, SCSS, JSON, Svelte, Vue) and C++. Go and YAML runtime styles disabled so they follow the rule |
| Numbers | relative |
| Color column | 100 |
| Clipboard | `unnamedplus` (needs xclip on X11, wl-clipboard on Wayland) |
| Undo | persistent, `~/.vim/undodir` |
| Swap, backup | off |
| Shell | `/bin/bash` |
| Providers | python3, node, perl, ruby disabled |

## Auto-save

| Files | Trigger |
| --- | --- |
| `*.html`, `*.css`, `*.js` | text change, insert leave |

## Commands

| Command | Action |
| --- | --- |
| `:Lazy` | plugin manager |
| `:DapContinue` | start or continue debugging |
| `:checkhealth` | diagnostics |
| `:TSUpdate` | update parsers |
| `:MarkdownPreviewToggle` | browser preview |
| `:Mason` | language server manager |
| `:LspInfo` | attached language servers |
| `:LivePreview start`, `:LivePreview close` | live preview |
| `:IronRepl` | ipython REPL |
