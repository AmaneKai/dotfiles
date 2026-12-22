# Known issues

Open problems in the configs. Checked 2026-12-22 on branch `linux`.

## Missing from the repo

| Item | Effect |
| --- | --- |
| synclient decimal options | MinSpeed, MaxSpeed, AccelFactor, CircScrollDelta are not set anywhere. Values unknown |
| fcitx variables for i3 | `GTK_IM_MODULE`, `QT_IM_MODULE`, `XMODIFIERS` are not set for the i3 session. See `docs/hardware-cf-sv7.md` |
| hopes | `prefix t` and `prefix T` open an empty popup until `hopes` is on PATH. Install with `go install github.com/AmaneKai/hopes@latest` |

## Hardcoded values

| File | Value |
| --- | --- |
| `scripts/.local/bin/display-auto` | Laptop panel `eDP-1`, laptop zoom 120 DPI, external monitor zoom 96 DPI |
| `i3/.config/i3/scripts/brightness.sh` | Backlight `intel_backlight` |
| `system/etc/X11/xorg.conf.d/80-keyboard-layouts.conf` | Built-in keyboard matched as `AT Translated Set 2 keyboard`; every other keyboard gets `us` |
| `system/etc/X11/xorg.conf.d/70-synaptics.conf` | Touchpad edges for the CF-SV7 circular pad |
| `bin/tmux-sessionizer` | Search paths `~/Github`, `~/Codes`, `~/College`, `~/Downloads`, `~/Pictures/*`, `~/LBYARCH` |
| `tmux/.tmux.conf` | Jump keys for `~/Github`, `~/College`, `~/Codes`, `~/Downloads`, `~/LBYARCH` |
| `tmux/.tmux.conf` | `hopes` resolved from PATH. A copy in `/usr/local/bin` shadows `$(go env GOPATH)/bin` |
| `nvim/.config/nvim/lua/plugins/ipynb-peek.lua` | Local dev path `~/Github/ipynb-peek.nvim` (used only when `use_local_dev = true`) |
| `nvim/.config/nvim/lua/callo/set.lua` | `shell = "/bin/bash"` |
| `git/.gitconfig` | Name and email |
| `git/.gitconfig` | `credential.helper = store` saves tokens in plain text in `~/.git-credentials` |

## Design tradeoffs kept

| Item | Reason |
| --- | --- |
| `nvim/.config/nvim/lua/callo/remap.lua` | `<leader>s` and `<leader>j` are prefixes of spell (`<leader>ss`) and iron.nvim (`<leader>j*`) keys, so they wait for `timeoutlen`. Kept to avoid changing muscle memory |
| zsh and fish duplicate aliases and env | Different languages; no shared file format |
| `fconv` and `git-purge` duplicate the `die`, `info`, `success` helpers | Scripts stay standalone and portable |
| `display-auto` falls back to the newest `/run/user/$UID/xauth_*` cookie | autorandr's hotplug hook copies the environment of any user process, which can be a tmux survivor of an earlier login holding a dead cookie |
