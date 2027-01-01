<div align="center">
  <h1 align="center">Dotfiles</h1>
  <p><i>one repo, one <code>stow</code></i>: my shell, terminal, editors and window keys for macOS.</p>

<a href="https://www.apple.com/macos/"><img src="https://img.shields.io/badge/macOS-Apple%20silicon-000000?style=flat-square&logo=apple&logoColor=white" alt="macOS" /></a>
<a href="https://www.gnu.org/software/stow/"><img src="https://img.shields.io/badge/GNU-Stow-A42E2B?style=flat-square&logo=gnu&logoColor=white" alt="GNU Stow" /></a>
<a href="https://neovim.io/"><img src="https://img.shields.io/badge/Neovim-0.12%2B-57A143?style=flat-square&logo=neovim&logoColor=white" alt="Neovim" /></a>
<a href="https://www.gnu.org/software/emacs/"><img src="https://img.shields.io/badge/Emacs-31-7F5AB6?style=flat-square&logo=gnuemacs&logoColor=white" alt="Emacs" /></a>

</div>

---

## What This Is

The settings I use every day, kept in git and linked into place with GNU Stow.

1. Each folder is a **package** that mirrors the home folder. `stow zsh` links
   `zsh/.zshrc` to `~/.zshrc`.
2. Editing a file here changes the live one, because the live one is a link to it.
3. The keys are planned together, so the window manager, the launcher, tmux and Emacs rarely
   want the same one.

This branch is for macOS. The Linux setup is on the `linux` branch, and the two never merge.

## Design

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/setup-dark.svg">
  <img src="docs/images/setup-light.svg" alt="stow links ~/Dotfiles into ~ and ~/.config, which
  sets up windows (rifo, pobu), the terminal (ghostty, tmux, zsh) and editors (Neovim, Emacs)">
</picture>

- **Command moves windows, Option belongs to Emacs:** rifo and pobu use `⌘`, so left Option is
  free to be Meta. The one exception is `⌥Enter`.
- **One tmux session per project:** `⌃F` in the shell picks a folder and opens or returns to
  its session.
- **Two editors, familiar keys:** in Emacs, `C-c` stands in for Neovim's `Space` leader, so
  `C-c p f` finds a file as `<leader>pf` does.

## Packages

| Package | Configures | Linked to |
| :------ | :--------- | :-------- |
| `emacs` | Emacs, adapted from [rexim/dotfiles](https://github.com/rexim/dotfiles) | `~/.emacs.d/` |
| `ghostty` | Ghostty, the terminal | `~/.config/ghostty/` |
| `git` | Name, email and aliases | `~/.gitconfig` |
| `keyboard` | The MacBook's HHKB-style key layout, using macOS's own `hidutil` | `~/.local/bin/remap-keys`, `~/Library/LaunchAgents/` |
| `nvim` | Neovim | `~/.config/nvim/` |
| `pobu` | [Pobu](https://github.com/AmaneKai/pobu), the launcher | `~/.config/pobu/config` |
| `rifo` | [Rifo](https://github.com/AmaneKai/rifo), tabbed windows | `~/.config/rifo/config` |
| `scripts` | Small commands, listed below | `~/.local/bin/` |
| `superfile` | superfile (`spf`), the file manager | `~/Library/Application Support/superfile/` |
| `tmux` | tmux | `~/.tmux.conf` |
| `zsh` | zsh with oh-my-zsh | `~/.zshrc` |

`bin/` is not a package: zsh puts it on `PATH`.

## Keys

**Windows and apps**

| Keys | Action |
| :--- | :----- |
| `⌘H` / `⌘L` | Previous / next tab |
| `⌘⇧H` / `⌘⇧L` | Move the tab left / right |
| `⌘⇧Space` | Float the window, or put it back |
| `⌘⇧Q` | Close the tab |
| `⌘⇧\` / `⌘⇧-` | Split side by side / stacked |
| `⌥Enter` | New terminal |
| `⌘Space` | Launcher |

**MacBook keyboard**, by the key's printed label

| Key | Types |
| :-- | :---- |
| Caps Lock | Control |
| left Control | Caps Lock |
| `\` | Backspace |
| Backspace | `\` |

`remap-keys` turns this on and `remap-keys --reset` turns it off. It runs at every login and leaves
other keyboards alone. macOS must allow it once: see the
[install guide](docs/install-macos.md#3-allow-the-key-swaps).

**tmux**, after the prefix `⌃A`

| Keys | Action |
| :--- | :----- |
| `h` `j` `k` `l` | Go to the pane in that direction; with `⌥`, resize |
| `"` / `%` | Split stacked / side by side |
| `f` | Pick a project |
| `G` `C` `O` `D` `H` `L` | Go to `~/Github`, `~/College`, `~/Codes`, `~/Downloads`, this repo, `~/Projects` |
| `g` | Scratch terminal that keeps running when hidden |
| `e` / `t` | File manager / hopes, in a popup |
| `r` | Reload the config |

The editors have their own guides: [Emacs](docs/emacs.md) and [Neovim](docs/neovim.md).

## Commands

| Command | What it does |
| :------ | :----------- |
| `git purge <branch>` | Deletes a branch here and on the remote |
| `tmux-sessionizer` | The project picker behind `⌃F` |
| `tidy` | Runs the three below, at most once a day; `tidy --now` runs them right away |
| `organize-downloads` | Sorts `~/Downloads` into folders by file type, leaving files newer than a day |
| `organize-screenshots` | Sorts the files in `~/Pictures` |
| `cleanup-dsstore` | Deletes `.DS_Store` files under the home folder |

The converter, [fconv](https://github.com/AmaneKai/fconv), has its own repo.

**`tidy` starts by itself** with the first shell of the day. Remove it from the end of
`zsh/.zshrc` if you do not want files moved for you.

## Quick Setup

**Prerequisites:** Apple silicon and [Homebrew](https://brew.sh). On a new Mac, follow the
[install guide](docs/install-macos.md) instead: it also installs every tool.

```bash
git clone https://github.com/AmaneKai/dotfiles.git ~/Dotfiles
cd ~/Dotfiles
mkdir -p ~/.config/{rifo,pobu} ~/.local/bin ~/.emacs.d ~/Library/LaunchAgents
stow emacs ghostty git keyboard nvim pobu rifo scripts tmux zsh
~/.local/bin/remap-keys
exec zsh
```

Change `git/.gitconfig` first if you are not me. Stow stops if a real file is in the way: move
that file, then run it again.

| Task | Command |
| :--- | :------ |
| Preview the links | `stow -n -v <package>` |
| Remove a package's links | `stow -D <package>` |
| Reload zsh | `exec zsh` |
| Reload tmux | `⌃A` then `r` |
| Reload rifo or pobu | `rifo reload-config`, `pobu reload-config` |

## Limitations

- Apple silicon only: some paths assume Homebrew is in `/opt/homebrew`.
- Some folders, such as `~/College`, are specific to my Mac. They are listed in the
  [known issues](docs/known-issues.md).
- `⌘Space` needs Spotlight's shortcut turned off, and `C-SPC` in Emacs needs the input source
  shortcut turned off. Both are in System Settings › Keyboard › Keyboard Shortcuts.
- `⌘H` and `⌘L` no longer hide the app or focus the browser's address bar.

## Documentation

| File | Content |
| :--- | :------ |
| [install-macos.md](docs/install-macos.md) | A new Mac, from nothing |
| [packages.md](docs/packages.md) | Every tool, what uses it and its Homebrew name |
| [emacs.md](docs/emacs.md) | Emacs guide for beginners |
| [neovim.md](docs/neovim.md) | Neovim plugins, languages and keys |
| [troubleshooting.md](docs/troubleshooting.md) | Symptom, cause, fix |
| [known-issues.md](docs/known-issues.md) | Open problems and values to change |
