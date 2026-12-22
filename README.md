# Dotfiles

Configs for an i3 (X11) laptop session and KDE Plasma (Wayland), plus shell and editor setup, for Arch, Fedora, and the Debian family (Debian, Ubuntu, Mint), managed with GNU stow.

| Branch | Holds |
| --- | --- |
| `linux` | this setup |
| `master` | the macOS setup |
| `g14-i3` | desktops removed from `linux`: Hyprland and its Quickshell rice, Sway, the G14 power tool |

## Stow packages

| Package | Configures | Target |
| --- | --- | --- |
| autorandr | runs `display-auto` on monitor hotplug | `~/.config/autorandr/predetect` |
| brave | Brave launch flags | `~/.config/brave-origin-flags.conf` |
| emacs | Emacs, adapted from [rexim/dotfiles](https://github.com/rexim/dotfiles) | `~/.emacs.d/` |
| fastfetch | system info | `~/.config/fastfetch/` |
| fish | fish shell | `~/.config/fish/config.fish` |
| ghostty | ghostty terminal | `~/.config/ghostty/config` |
| git | git user and aliases | `~/.gitconfig` |
| i3 | window manager, dmenu bluetooth and audio pickers, brightness keys | `~/.config/i3/` |
| i3lock | lock screen script | `~/bin/lock.sh` |
| kde | Plasma Rose Pine colours, panel theme, KWin effects, wallpapers | `~/.local/share/` |
| nvim | Neovim | `~/.config/nvim/` |
| scripts | display-auto, fconv, git-purge, organize-downloads, rars, ss-path. The `jdtls` link is skipped by stow | `~/.local/bin/` |
| tmux | tmux | `~/.tmux.conf` |
| zsh | zsh with oh-my-zsh (login shell) | `~/.zshrc` |

Not stowed: `bin/` (tmux-sessionizer, added to PATH by zsh and fish), `system/` (copied to `/etc` by `system/install.sh`), `assets/` (wallpaper for the `kde` bootstrap step).

## Quick start

Arch or CachyOS: clone the repo, check out `linux`, and run `./bootstrap.sh` from a TTY. Then log out and back in.

- `--dry-run` shows the commands without running them.
- `--skip <step>` and `--only <step>` select steps. The steps are `packages aur stow installers system i3 kde`.
- The `i3` step installs the i3 laptop session. See [docs/i3-laptop.md](docs/i3-laptop.md).
- The `kde` step sets up KDE Plasma (Wayland): Japanese layout and input, Roboto Mono and the wallpaper.
- The script does not restore SSH keys or logins.

The manual steps for other distros follow.

1. Install packages for your distro: [Arch](docs/install-arch.md), [Fedora](docs/install-fedora.md), [Debian family](docs/install-debian.md).
2. Clone and check out `linux`. `~/Dotfiles` is the default location; zsh, fish and tmux resolve the real path from the symlinks.
3. Run `mkdir -p ~/.config ~/.local/bin ~/bin ~/.emacs.d`.
4. From `~/Dotfiles`, run `stow --ignore=jdtls autorandr brave emacs fastfetch fish ghostty git i3 i3lock kde nvim scripts tmux zsh`, leaving out any package you do not use.
5. Run `~/Dotfiles/system/install.sh`.
6. Reboot and pick the i3 or Plasma session on the login screen.
7. Run the verify table at the end of the install guide.

## Docs

| File | Content |
| --- | --- |
| [docs/packages.md](docs/packages.md) | tool to package matrix, single source of truth |
| [docs/install-arch.md](docs/install-arch.md) | fresh install on Arch, CachyOS |
| [docs/install-fedora.md](docs/install-fedora.md) | fresh install on Fedora |
| [docs/install-debian.md](docs/install-debian.md) | fresh install on Debian, Ubuntu, Mint |
| [docs/i3-laptop.md](docs/i3-laptop.md) | i3 laptop session: keys, monitor hotplug, keyboard layouts, pickers |
| [docs/hardware-cf-sv7.md](docs/hardware-cf-sv7.md) | CF-SV7 touchpad, F-keys, Bluetooth, power |
| [docs/emacs.md](docs/emacs.md) | Emacs beginner guide and keys |
| [docs/neovim.md](docs/neovim.md) | Neovim plugins, languages, keymaps |
| [docs/fconv.md](docs/fconv.md) | fconv converter usage |
| [docs/troubleshooting.md](docs/troubleshooting.md) | symptom, cause, fix |
| [docs/known-issues.md](docs/known-issues.md) | bugs and hardcoded values in configs |
