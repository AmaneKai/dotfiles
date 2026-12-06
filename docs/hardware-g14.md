# ASUS ROG Zephyrus G14 (GA401QC) hardware

Setup specific to this laptop. Run after the install guide.

## Hardware

| Part | Value | Source |
| --- | --- | --- |
| CPU | AMD Ryzen 7 5800HS | `lscpu` |
| GPU | Radeon Vega (Cezanne) plus NVIDIA RTX 3050 Mobile (GA107M) | `lspci` |
| Wi-Fi | MediaTek MT7921 (`mt7921e`) | `lspci` |
| Touchpad | ELAN1201 (`04F3:3098`) | `/proc/bus/input/devices` |
| Keyboard | US, ASUS N-KEY device | `/proc/bus/input/devices` |
| Screen | `eDP`, up to 2560x1440, backlight `amdgpu_bl2` | `/sys/class/drm`, `/sys/class/backlight` |
| Battery, AC | `BAT0`, `AC0` | `/sys/class/power_supply` |
| Session | X11 through ly and i3 | this machine |

## Display

`display-auto` finds the panel by name (`eDP` here). At 120 DPI (125%) the 2560x1440 panel is readable. Raise `LAPTOP_DPI` in the script if you want larger text.

## Backlight

`brightness.sh` uses the first device in `/sys/class/backlight`, which is `amdgpu_bl2` here. Keep the amdgpu backlight: do not add `acpi_backlight=` boot options.

## GPU

The system loads `nouveau` for the RTX 3050 and `amdgpu` for the Radeon. The i3 session runs on the Radeon. For the NVIDIA proprietary driver or GPU switching, use `supergfxctl` from the AUR.

## Power and battery

- Charge limit: `echo 80 | sudo tee /sys/class/power_supply/BAT0/charge_control_end_threshold`. The value resets at reboot unless you add a udev rule or systemd unit.
- Platform profiles and fan curves: `power-profiles-daemon` and `asusctl`.

## Keyboard

The system keymap is US. `bootstrap.sh` sets it with `localectl`.

## Touchpad

libinput handles the ELAN pad. Options live in `system/etc/X11/xorg.conf.d/70-touchpad.conf`.
