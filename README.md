<div align="center">
  <h1 align="center">Dotfiles</h1>
  <p><i>one repo, one <code>stow</code></i>: my desktop, shell, terminal and editors for Linux.</p>

<a href="https://archlinux.org/"><img src="https://img.shields.io/badge/Arch-Linux-1793D1?style=flat-square&logo=archlinux&logoColor=white" alt="Arch Linux" /></a>
<a href="https://i3wm.org/"><img src="https://img.shields.io/badge/i3-X11-52C0FF?style=flat-square&logo=i3&logoColor=white" alt="i3" /></a>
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
3. On Arch, `bootstrap.sh` sets up a new machine with one command.

This branch is for Linux. The macOS setup is on the `master` branch, and the two never merge.

## Design

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/setup-dark.svg">
  <img src="docs/images/setup-light.svg" alt="stow links ~/Dotfiles into ~ and ~/.config, which
  sets up the desktop (i3, dunst), the terminal (ghostty, tmux, zsh) and editors (Neovim, Emacs)">
</picture>

- **Super moves windows, Alt belongs to Emacs:** every i3 shortcut uses `Super`, so `Alt` is free
  to be Meta. The one exception is ``Alt+` ``, which switches Japanese input.
- **Windows open as tabs:** a split is something you ask for, by picking the tab to put beside
  the current one.
- **Screens look after themselves:** plug in a monitor and it becomes the only screen, at its own
  zoom. Unplug it and the laptop panel comes back.
- **One tmux session per project:** `Ctrl+F` in the shell picks a folder and opens or returns to
  its session.
- **Two editors, familiar keys:** in Emacs, `C-c` stands in for Neovim's `Space` leader, so
  `C-c p f` finds a file as `<leader>pf` does.

## Packages

| Package | Configures | Linked to |
| :------ | :--------- | :-------- |
| `autorandr` | Runs `display-auto` when a monitor is plugged in | `~/.config/autorandr/` |
| `brave` | Launch flags for the Brave browser | `~/.config/brave-origin-flags.conf` |
| `dunst` | Notifications, with Discord's markdown rendered | `~/.config/dunst/` |
| `emacs` | Emacs, adapted from [rexim/dotfiles](https://github.com/rexim/dotfiles) | `~/.emacs.d/` |
| `fastfetch` | System info | `~/.config/fastfetch/` |
| `fontconfig` | Default fonts | `~/.config/fontconfig/` |
| `ghostty` | Ghostty, the terminal | `~/.config/ghostty/` |
| `git` | Name, email and aliases | `~/.gitconfig` |
| `i3` | i3, its status bar, pickers and input method settings | `~/.config/i3/`, `~/.config/i3status/`, `~/.config/fcitx5/`, `~/.xprofile` |
| `i3lock` | The lock screen | `~/bin/lock.sh` |
| `nvim` | Neovim | `~/.config/nvim/` |
| `scripts` | Small commands, listed below | `~/.local/bin/` |
| `tmux` | tmux | `~/.tmux.conf` |
| `zsh` | zsh with oh-my-zsh | `~/.zshrc` |

Two folders are not packages: zsh puts `bin/` on `PATH`, and `system/install.sh` copies the
touchpad, keyboard and power settings in `system/` to `/etc` and `/usr`.

## Keys

**Windows and apps**

| Keys | Action |
| :--- | :----- |
| `Super+H` / `J` / `K` / `L` | Focus left / down / up / right; with `Shift`, move the window |
| `Super+1` to `Super+0` | Go to a workspace; with `Shift`, send the window there |
| `Super+,` / `Super+.` | Go to the left / right screen; with `Shift`, move the workspace |
| `Super+Shift+\` / `Super+Shift+-` | Pick a tab to split with, side by side / stacked |
| `Super+Shift+Space` | Float the window, or put it back |
| `Super+M` | Fullscreen |
| `Super+Q` | Close the window |
| `Super+Enter` | New terminal |
| `Super+Space` | Launcher |
| `Super+Shift+A` / `Super+Shift+B` | Audio / Bluetooth picker |
| `Print` / `Super+Shift+S` | Copy the whole screen / a selected area |
| `Super+Print` | Copy a selected area and save it in `~/Pictures` |

**US keyboards**, by the key's printed label

| Key | Types |
| :-- | :---- |
| Caps Lock | Control |
| left Control | Caps Lock |
| `\` | Backspace |
| Backspace | `\` |

Two keyboards have their own rules. See the
[i3 guide](docs/i3-laptop.md#keyboard-layouts).

**tmux**, after the prefix `Ctrl+A`

| Keys | Action |
| :--- | :----- |
| `h` `j` `k` `l` | Go to the pane in that direction |
| `"` / `%` | Split stacked / side by side |
| `f` | Pick a project |
| `G` `C` `O` `D` `H` | Go to `~/Github`, `~/College`, `~/Codes`, `~/Downloads`, this repo |
| `g` | Scratch terminal |
| `e` / `t` | File manager / [hopes](https://github.com/AmaneKai/hopes), in a popup |
| `r` | Reload the config |

The editors have their own guides: [Emacs](docs/emacs.md) and [Neovim](docs/neovim.md).

## Commands

| Command | What it does |
| :------ | :----------- |
| `git purge <branch>` | Deletes a branch here and on the remote |
| `tmux-sessionizer` | The project picker behind `Ctrl+F` |
| `fconv <file> <format>` | Converts media and documents. See its [guide](docs/fconv.md) |
| `organize-downloads` | Sorts `~/Downloads` into folders by file type |
| `display-auto` | Picks the screen and zoom. Runs by itself when a monitor is plugged in |
| `ss-path` | Takes a screenshot of an area and copies the file's path |
| `discord-no-tray` | Makes closing the Discord window quit Discord |
| `rars` | Starts RARS without the GTK theme |

**`organize-downloads` starts by itself** with every new shell. Remove it from the end of
`zsh/.zshrc` if you do not want files moved for you.

## Quick Setup

**Arch or CachyOS**, from a TTY on a new machine:

```bash
sudo pacman -S --needed git
git clone -b linux https://github.com/AmaneKai/dotfiles.git ~/Dotfiles
~/Dotfiles/bootstrap.sh
```

Then log out and pick the i3 session. The script is safe to run again, and moves files that are in
the way to `*.pre-stow`. It does not restore SSH keys or logins.

**Fedora, Debian, Ubuntu or Mint:** install the tools with the [Fedora](docs/install-fedora.md) or
[Debian](docs/install-debian.md) guide, then:

```bash
git clone -b linux https://github.com/AmaneKai/dotfiles.git ~/Dotfiles
cd ~/Dotfiles
mkdir -p ~/.config ~/.local/bin ~/bin ~/.emacs.d
stow autorandr brave dunst emacs fastfetch fontconfig ghostty git i3 i3lock nvim scripts tmux zsh
./system/install.sh
```

Change `git/.gitconfig` first if you are not me. Stow stops if a real file is in the way: move
that file, then run it again.

| Task | Command |
| :--- | :------ |
| Preview the bootstrap | `./bootstrap.sh --dry-run` |
| Run only some steps | `./bootstrap.sh --only stow,i3` |
| Preview the links | `stow -n -v <package>` |
| Remove a package's links | `stow -D <package>` |
| Reload zsh | `exec zsh` |
| Reload tmux | `Ctrl+A` then `r` |
| Reload i3 | `Super+Shift+C` |

The bootstrap steps are `packages`, `aur`, `stow`, `installers`, `system` and `i3`.

## Limitations

- X11 only: the i3 session, the monitor switching and the touchpad settings do not work on Wayland.
- `bootstrap.sh` supports Arch and CachyOS only.
- Some settings are made for my two laptops, a Panasonic CF-SV7 and a Zephyrus G14.
- Some folders, such as `~/College`, are specific to me. They are listed in the
  [known issues](docs/known-issues.md).
- Git saves login tokens as plain text in `~/.git-credentials`. Remove `credential.helper` from
  `git/.gitconfig` if you do not want that.

## Documentation

| File | Content |
| :--- | :------ |
| [install-arch.md](docs/install-arch.md) | Arch and CachyOS, step by step |
| [install-fedora.md](docs/install-fedora.md) | Fedora, from nothing |
| [install-debian.md](docs/install-debian.md) | Debian, Ubuntu and Mint, from nothing |
| [i3-laptop.md](docs/i3-laptop.md) | The i3 session: keys, screens, keyboards, pickers |
| [hardware-cf-sv7.md](docs/hardware-cf-sv7.md) | CF-SV7 touchpad, function keys, Bluetooth, power |
| [packages.md](docs/packages.md) | Every tool, what uses it and its package name |
| [emacs.md](docs/emacs.md) | Emacs guide for beginners |
| [neovim.md](docs/neovim.md) | Neovim plugins, languages and keys |
| [fconv.md](docs/fconv.md) | Converting files with `fconv` |
| [troubleshooting.md](docs/troubleshooting.md) | Symptom, cause, fix |
| [known-issues.md](docs/known-issues.md) | Open problems and values to change |
