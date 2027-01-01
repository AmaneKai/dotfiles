# i3 laptop session

This guide covers the minimal i3 (X11) session on the Panasonic CF-SV7.
It explains what the session does, how to install it, and how each part works.

## What you get

| Feature | Behavior |
| --- | --- |
| Monitor hotplug | Any external monitor becomes the only screen. Unplug it and the laptop panel comes back. |
| Zoom | An external monitor uses 100% zoom (96 DPI). The laptop panel uses 125% (120 DPI). |
| Keyboard layouts | The built-in keyboard uses JIS 106. Every other keyboard uses US. |
| Touchpad | The round touchpad scrolls when you slide a finger around its edge. |
| Bluetooth picker | A dmenu list connects or disconnects paired devices. |
| Audio picker | A dmenu list sets the default output and the default microphone. |
| Media keys | Volume, mute, microphone mute and brightness keys work. |
| Screenshots | Three keys copy a screenshot to the clipboard. One key also saves it to a file. |

The session uses dmenu, i3bar and i3-nagbar. It adds two small services: dunst shows notifications, and gnome-keyring lets apps such as Discord stay logged in.

## Keys

`$mod` is the Super key.

| Key | Action |
| --- | --- |
| `$mod+Return` | Open ghostty. |
| `$mod+space` | Open the dmenu app launcher. |
| `$mod+Shift+b` | Open the Bluetooth picker. |
| `$mod+Shift+a` | Open the audio picker. |
| `Print` | Copy the whole screen to the clipboard. |
| `$mod+Shift+s` | Copy a selected area to the clipboard. |
| `$mod+Print` | Copy a selected area and save it in `~/Pictures`. |
| `$mod+comma` / `$mod+period` | Move focus to the left or right screen. |
| `$mod+Shift+comma` / `$mod+Shift+period` | Move the workspace to the left or right screen. |
| Volume keys | Change the volume of the default output in 5% steps, up to 100%. |
| Mute / mic mute keys | Mute the default output or the default microphone. |
| Brightness keys | Change the laptop panel brightness in 5% steps. |

The other keys are the i3 defaults with vim directions (`h j k l`).

### Windows in a workspace

Every new window becomes a tab, because the config sets `workspace_layout tabbed`.
To see two windows at once, press `$mod+Shift+\` or `$mod+Shift+-` to pick another tab on the workspace to split with (or pick `next window` to split the next app you open).

| Key | Action |
| --- | --- |
| `$mod+h` / `j` / `k` / `l` | Focus the window on the left, below, above or on the right. In a tab bar, left and right switch tabs. |
| `$mod+Shift+h` / `j` / `k` / `l` | Move the window in that direction. |
| `$mod+Shift+\` / `$mod+Shift+-` | Open the split picker to put another tab beside or below the focused one (or unsplit back to tabs). |
| `$mod+w` / `$mod+s` / `$mod+e` | Set the container to tabbed, to stacking, or toggle the split direction. |
| `$mod+a` | Focus the parent container, to move or change a whole group. |
| `$mod+m` | Toggle fullscreen. |
| `$mod+Shift+space` | Toggle floating. |
| `$mod+r` | Enter resize mode. |
| `$mod+q` | Close the window. |
| `$mod+1` to `$mod+0` | Go to workspace 1 to 10. Add `Shift` to send the focused window there. |

## Install on a fresh machine

You need Arch or CachyOS, a normal user with sudo, and this repo at `~/Dotfiles`.

1. Open a TTY. Do not start a desktop session yet.
2. Run the bootstrap script:

   ```bash
   ~/Dotfiles/bootstrap.sh
   ```

   To install only the i3 session, run `~/Dotfiles/bootstrap.sh --only stow,i3`.
3. Log in to the i3 session.

The `i3` step does these tasks:

1. Installs the packages in `I3_PKGS` and `i3lock-color`.
2. Stows the `i3`, `i3lock`, `autorandr`, `dunst` and `fontconfig` packages, and sets up Japanese input.
3. Runs `system/install.sh`. This script copies the touchpad and keyboard files to `/etc/X11/xorg.conf.d/`,
   and the `us_bkswap` layout to `/usr/share/X11/xkb/symbols/`.
4. Enables `autorandr.service`. This service runs the display rule when you plug in a monitor.

The `stow` step stows `scripts`, which holds `display-auto`.

Run these commands in the i3 session to check the install:

| Command | Expected |
| --- | --- |
| `readlink -f ~/.config/i3/config` | `/home/<you>/Dotfiles/i3/.config/i3/config` |
| `readlink -f ~/.local/bin/display-auto` | `/home/<you>/Dotfiles/scripts/.local/bin/display-auto` |
| `systemctl is-enabled autorandr.service` | `enabled` |
| `synclient -l \| grep CircularScrolling` | `CircularScrolling = 1` |
| `ls /etc/X11/xorg.conf.d/` | includes `70-synaptics.conf` and `80-keyboard-layouts.conf` |
| `display-auto && xrandr \| grep primary` | the external monitor if one is connected, else `eDP-1` |

For Fedora or the Debian family, follow the install guide for your distro.
The package names are in [packages.md](packages.md).

## How it works

### Monitor hotplug

`scripts/.local/bin/display-auto` applies one rule to every monitor.

- If an external monitor is connected, the script shows only that monitor. It uses the monitor's preferred mode and makes it primary.
- If no external monitor is connected, the script shows only the laptop panel.
- The script sets the zoom for the screen it shows: `EXTERNAL_DPI` (96) for an external monitor, `LAPTOP_DPI` (120) for the laptop panel.
- If the screens and the zoom already match the rule, the script does nothing. This prevents flicker.

The trigger works like this:

1. The kernel sends an event when you plug or unplug a monitor.
2. A udev rule from the autorandr package starts `autorandr.service`.
3. autorandr runs its `predetect` hook, `autorandr/.config/autorandr/predetect`.
4. The hook runs `display-auto` inside your X session.

i3 also runs `display-auto` at login. It is the first command that i3 starts.

Zoom is the `Xft.dpi` value in the X resource database.
When the value changes, `display-auto` restarts i3 in place so that the bar and the window titles use it. Your windows stay open.
While the screen is locked, `display-auto` leaves the zoom alone. The lock script applies it after you unlock.
A running program keeps its old zoom until you restart it. New programs use the new zoom.
To change a zoom level, edit `LAPTOP_DPI` or `EXTERNAL_DPI` at the top of the script.

autorandr copies its environment from one of your running processes.
That process can hold an old X cookie from an earlier login, for example a tmux server.
An X cookie is the file that gives a program access to the display.
When the copied cookie fails, `display-auto` tries the newest cookie in `/run/user/$UID/`.

### Keyboard layouts

`system/etc/X11/xorg.conf.d/80-keyboard-layouts.conf` gives each keyboard its own layout.

- This file gives every keyboard the US layout, with Backspace and `\|` swapped, unless a later file overrides it.
- `81-keyboard-jis.conf` matches the CF-SV7 built-in keyboard by name and gives it JIS 106.
- `82-keyboard-rk-h81.conf` gives the Royal Kludge H81 plain US. That keyboard stores its own key swaps, which work only in its Windows mode (Fn+A).

`system/install.sh` skips `81-keyboard-jis.conf` and `70-synaptics.conf` on the Zephyrus G14.

The first file also swaps Caps Lock and left Ctrl on every keyboard except the H81 (`ctrl:swapcaps`).

Later sections override earlier ones. X applies the layout when a keyboard connects.
You need to restart X once after you install the file. After that, you never restart for a new keyboard.

### Touchpad

`system/etc/X11/xorg.conf.d/70-synaptics.conf` loads the synaptics driver for the touchpad.
The libinput driver cannot do circular scrolling. The synaptics driver can.
The file sets the edge values for the round CF-SV7 touchpad.

### Power profile on the Zephyrus G14

`bootstrap.sh` sets the `performance` profile on the G14, on AC and on battery.
power-profiles-daemon remembers it across reboots.
To go back, run `powerprofilesctl set balanced`.

### No sleep on the Zephyrus G14

`system/install.sh` installs two files on the G14 only:

- `10-nosleep-g14.conf` stops the lid and the sleep key from suspending the laptop.
- `90-noblank-g14.conf` stops the screen from blanking.

Restart the computer after you install them. `systemctl suspend` still works.
With the lid closed, the laptop keeps running and heating up, so do not put it in a bag.

### Password prompts

Some programs, such as balenaEtcher, call `pkexec` to get root access.
`pkexec` needs an authentication agent to ask for your password.
The i3 config starts the KDE agent, because `dex` skips it outside KDE.

### Bluetooth picker

`i3/.config/i3/scripts/bt-dmenu.sh` lists the paired devices.
A filled dot (●) marks a connected device. An empty dot (○) marks a disconnected device.

- Select a disconnected device to connect it.
- Select a connected device to disconnect it.

After a connection, the script waits for an audio output from the device.
If an audio output appears, the script makes it the default output.
If the connection fails, i3-nagbar shows a warning.

The picker does not pair new devices. Pair a new device once with `bluetoothctl`.
See the Bluetooth section in [hardware-cf-sv7.md](hardware-cf-sv7.md).

### Audio picker

`i3/.config/i3/scripts/audio-dmenu.sh` lists every output (`out`) and every microphone (`in`).
A filled dot (●) marks the current default.
Select a line to make it the default. Sound that is playing moves to the new output.

Use the built-in microphone with AirPods.
The AirPods microphone switches the AirPods to a low-quality call mode.

### Split picker

`i3/.config/i3/scripts/split-dmenu.sh` (using `split-tree.py` to read the i3 container tree) lists every other tiled window on the current workspace.
Select a window to put it beside (`h`) or below (`v`) the focused window.
When the focused window is already in a split, `× unsplit` flattens the split back into tabs, and a filled dot (●) marks windows in the current split.
When no other tiled window is open, or when you pick `+ next window`, the script sets the split direction for the next window you open.

### Brightness

`i3/.config/i3/scripts/brightness.sh` changes the backlight through systemd-logind.
logind lets the logged-in user set the backlight without root, so the script needs no extra package.
The script never sets the backlight to zero.

### Shared script helpers

`i3/.config/i3/scripts/lib.sh` holds the helpers that the scripts share.

| Helper | Job |
| --- | --- |
| `fail` | Print an error and exit. |
| `require` | Stop the script if a needed command is missing. |
| `alert` | Show a warning in i3-nagbar. |
| `choose_index` | Show a dmenu list and return the number of the selected line. |
| `use_audio_device` | Set the default output or microphone and move the running streams to it. |

## Files

| File | Job |
| --- | --- |
| `i3/.config/i3/config` | i3 configuration. |
| `i3/.xprofile` | Input method variables and the Qt theme for the i3 session. |
| `i3/.config/i3/scripts/` | Pickers, brightness script and shared helpers. |
| `scripts/.local/bin/display-auto` | Display rule. |
| `autorandr/.config/autorandr/predetect` | Hotplug hook that runs `display-auto`. |
| `system/etc/X11/xorg.conf.d/70-synaptics.conf` | Touchpad driver and circular scrolling. |
| `system/etc/X11/xorg.conf.d/80-keyboard-layouts.conf` | Layout for each keyboard. |
| `system/etc/X11/xorg.conf.d/82-keyboard-rk-h81.conf` | Plain US for the Royal Kludge H81. |
| `system/usr/share/X11/xkb/symbols/us_bkswap` | US layout with Backspace and `\|` swapped. |
| `i3lock/bin/lock.sh` | Lock screen. xss-lock runs it before sleep. |

## Code standards

The scripts follow these rules:

- Each script is a set of small functions and a `main` function.
- Names explain the code. The scripts have no comments.
- Shared code lives in `lib.sh`. No helper is written twice.
- Blocks nest three levels deep at most.
- Each script runs with `set -euo pipefail`, checks its commands and checks its arguments.

## Problems

See the "Bar and desktop" section in [troubleshooting.md](troubleshooting.md).
