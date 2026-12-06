# Known issues

Open problems in the configs. Checked 2026-09-28 on branch `linux`; line numbers refer to that state. Items fixed in the same audit are not listed.

## Missing from the repo

| Item | Effect |
| --- | --- |
| hopes | `prefix t` and `prefix T` open an empty popup until `hopes` is on PATH. Install with `go install github.com/AmaneKai/hopes@latest` |

## Hardcoded values

| File | Line | Value |
| --- | --- | --- |
| `scripts/.local/bin/display-auto` | 5-7 | Laptop panel matched by name (`eDP`, `LVDS`, `DSI`), laptop zoom 120 DPI, external monitor zoom 96 DPI |
| `system/etc/X11/xorg.conf.d/70-touchpad.conf` | all | libinput touchpad: tap, natural scrolling |
| `bin/tmux-sessionizer` | 3-12 | Search paths `~/Github`, `~/Codes`, `~/College`, `~/Downloads`, `~/Pictures/*`, `~/LBYARCH` |
| `tmux/.tmux.conf` | 79-82, 84 | Jump keys for `~/Github`, `~/College`, `~/Codes`, `~/Downloads`, `~/LBYARCH` |
| `tmux/.tmux.conf` | 90 | `hopes` resolved from PATH. A copy in `/usr/local/bin` shadows `$(go env GOPATH)/bin` |
| `dunst/.config/dunst/dunstrc` | 21 | `/usr/share/icons/Papirus-Dark/32x32/` |
| `nvim/.config/nvim/lua/plugins/liveserver.lua` | 6, 8 | Port 6767, browser `brave browser` |
| `nvim/.config/nvim/lua/plugins/markdown.lua` | 14 | Port 8081 |
| `nvim/.config/nvim/lua/plugins/ipynb-peek.lua`, `md-peek.lua` | 4 | Local dev path `~/Github/...` (used only when `use_local_dev = true`) |
| `nvim/.config/nvim/lua/callo/set.lua` | 37 | `shell = "/bin/bash"` |
| `git/.gitconfig` | 3 | Email `carlosranara0@gmail.com` |
| `git/.gitconfig` | 6 | `credential.helper = store` saves tokens in plain text in `~/.git-credentials` |
| `rofi/.config/rofi/themes/*.rasi` | font line | `Cartograph CF 12`, not installed. These themes are unused |

## Design tradeoffs kept

| Item | Reason |
| --- | --- |
| `nvim/.config/nvim/lua/callo/remap.lua:23,32` | `<leader>s` and `<leader>j` are prefixes of spell (`<leader>ss`) and iron.nvim (`<leader>j*`) keys, so they wait for `timeoutlen`. Kept to avoid changing muscle memory |
| zsh and fish duplicate aliases and env | Different languages; no shared file format |
| `fconv` and `git-purge` duplicate the `die`, `info`, `success` helpers | Scripts stay standalone and portable |
| `discord/nocturnal-mod-old.theme.css` | Imports remote CSS from `xcruxiex.github.io` and `discordstyles.github.io`. Needed by the theme |
| `picom/.config/picom/picom.conf` | Not started by i3. Suspected cause of extreme Brave lag on the CF-SV7 (`backend = "glx"`, `vsync = true`, Intel UHD 620); not confirmed, the lag also went away after a restart. Kept as an opt-in config |
| `display-auto` falls back to the newest `/run/user/$UID/xauth_*` cookie | autorandr's hotplug hook copies the environment of any user process, which can be a tmux survivor of an earlier login holding a dead cookie |
