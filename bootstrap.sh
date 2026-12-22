#!/usr/bin/env bash
# One-command recovery for a fresh Arch/CachyOS install: KDE Plasma (Wayland) and the i3 (X11)
# laptop session.
# Usage: ./bootstrap.sh [--dry-run] [--skip step[,step...]] [--only step[,step...]]
# Steps: packages aur stow installers system i3 kde
# Safe to re-run. Run as your normal user; sudo asks for your password itself.
set -euo pipefail

DOTFILES="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
readonly DOTFILES
readonly STEPS=(packages aur stow installers system i3 kde)
readonly STOW_PKGS=(brave emacs fish ghostty git nvim tmux fastfetch scripts zsh kde)
readonly WALLPAPER_NAME=anime_skull.png
readonly WALLPAPER_DIR="$HOME/Pictures/Wallpapers"
readonly SHARED_WALLPAPER_DIR="/usr/share/wallpapers/${WALLPAPER_NAME%.*}"
readonly FONT="Roboto Mono"
readonly FONT_SIZE=10
readonly SMALL_FONT_SIZE=9
readonly LOCALE=en_US.UTF-8
readonly JS_DEBUG_VERSION=v1.140.0
readonly NVIM_DATA="$HOME/.local/share/nvim"
readonly AUR_DIR="$HOME/aur"
readonly HOPES_DATA="$HOME/hopes-data"
readonly GREETER_IMAGE=(--group Greeter --group Wallpaper --group org.kde.image --group General)

readonly PACMAN_PKGS=(
  git stow base-devel curl tar unzip gzip
  zsh fish zoxide eza fzf yt-dlp gradle go bun deno jdk-openjdk nodejs npm rustup xdg-user-dirs
  tmux xclip wl-clipboard
  emacs neovim tree-sitter-cli ripgrep fd luarocks ruff prettier eslint_d ipython gdb delve
  ffmpeg bc fastfetch ghostty opencode
  ttf-jetbrains-mono-nerd ttf-roboto-mono adobe-source-han-sans-jp-fonts noto-fonts-cjk
  noto-fonts-emoji papirus-icon-theme
  fcitx5 fcitx5-mozc fcitx5-gtk fcitx5-qt fcitx5-configtool
  networkmanager bluez bluez-utils
)
readonly AUR_PKGS=(python-jupytext rose-pine-gtk-theme)
readonly I3_PKGS=(
  i3-wm i3status dmenu dex xss-lock network-manager-applet
  xorg-server xorg-xrdb xorg-xrandr xf86-input-synaptics autorandr
  maim xclip libnotify pipewire-pulse wireplumber
)
readonly I3_REPO_OR_AUR_PKGS=(i3lock-color)
readonly I3_STOW_PKGS=(i3 i3lock autorandr)

DRY=0
SKIP=","
ONLY=""

log()  { printf '\n\033[1;35m==> %s\033[0m\n' "$*"; }
note() { printf '    %s\n' "$*"; }
die()  { echo "$*" >&2; exit 1; }
usage_error() { echo "$*" >&2; exit 2; }
kw()   { run kwriteconfig6 "$@"; }

run() {
  if [[ "$DRY" == 1 ]]; then
    printf '    [dry-run] %s\n' "$*"
    return
  fi
  "$@"
}

# Like run, for commands that only make sense whole (pipes, subshells): a note when dry.
run_or_note() {
  local description=$1
  shift
  if [[ "$DRY" == 1 ]]; then
    note "[dry-run] $description"
    return
  fi
  "$@"
}

# Writes stdin to a user-owned file.
put() {
  if [[ "$DRY" == 1 ]]; then
    printf '    [dry-run] write %s\n' "$1"
    cat >/dev/null
    return
  fi
  mkdir -p "$(dirname "$1")"
  cat >"$1"
}

want() {
  [[ -z "$ONLY" || "$ONLY" == *",$1,"* ]] && [[ "$SKIP" != *",$1,"* ]]
}

has_session() {
  [[ "$DRY" == 0 && -n "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ]]
}

usage() {
  sed -n '2,6p' "$0"
}

parse_args() {
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --dry-run) DRY=1; shift; continue ;;
      -h | --help) usage; exit 0 ;;
      --skip | --only) [[ $# -ge 2 && -n "$2" ]] || usage_error "$1 needs a list of steps" ;;
      *) usage_error "unknown option: $1" ;;
    esac
    if [[ "$1" == --skip ]]; then SKIP="$SKIP$2,"; else ONLY=",$2,"; fi
    shift 2
  done
}

check_distro() {
  # shellcheck source=/dev/null
  . /etc/os-release
  case " $ID ${ID_LIKE:-} " in
    *" arch "* | *" cachyos "*) ;;
    *) die "This script supports Arch/CachyOS only (found: $ID).
Follow docs/install-fedora.md or docs/install-debian.md instead." ;;
  esac
  [[ "$(id -u)" -ne 0 ]] || die "Run as your normal user, not root."
}

# --- packages ---

step_packages() {
  log "Installing packages"
  run sudo pacman -Syu --needed --noconfirm "${PACMAN_PKGS[@]}"
}

install_from_aur() {
  local package=$1
  if pacman -Q "$package" >/dev/null 2>&1; then
    note "$package already installed"
    return
  fi
  run mkdir -p "$AUR_DIR"
  [[ -d "$AUR_DIR/$package" ]] \
    || run git clone -q "https://aur.archlinux.org/$package.git" "$AUR_DIR/$package"
  run_or_note "makepkg -si in $AUR_DIR/$package" \
    bash -c 'cd "$1" && makepkg -si --noconfirm --needed' _ "$AUR_DIR/$package"
}

install_from_repo_or_aur() {
  local package=$1
  if pacman -Si "$package" >/dev/null 2>&1; then
    run sudo pacman -S --needed --noconfirm "$package"
    return
  fi
  install_from_aur "$package"
}

step_aur() {
  log "Building AUR packages"
  local package
  for package in "${AUR_PKGS[@]}"; do install_from_aur "$package"; done
}

# --- stow ---

# True when the path already resolves into this repo, as a stowed link does.
is_ours() {
  [[ "$(readlink -f "$1")" == "$DOTFILES"/* ]]
}

# Moves real files that would block stow aside as *.pre-stow.
backup_conflicts() {
  local package file target
  for package in "$@"; do
    while IFS= read -r -d '' file; do
      target="$HOME/${file#"$DOTFILES/$package/"}"
      [[ "${target##*/}" != jdtls ]] || continue
      [[ -e "$target" || -L "$target" ]] || continue
      is_ours "$target" && continue
      note "backing up $target -> $target.pre-stow"
      run mv "$target" "$target.pre-stow"
    done < <(find "$DOTFILES/$package" \( -type f -o -type l \) -print0)
  done
}

stow_packages() {
  run mkdir -p "$HOME/.config" "$HOME/.local/bin" "$HOME/bin" "$HOME/.emacs.d"
  backup_conflicts "$@"
  # jdtls in the repo is an absolute symlink, which stow refuses.
  run stow -d "$DOTFILES" -t "$HOME" --ignore='jdtls' --restow "$@"
}

step_stow() {
  log "Stowing dotfiles"
  stow_packages "${STOW_PKGS[@]}"
}

# --- i3 ---

step_i3() {
  log "i3 session (X11): packages, configs, touchpad, keyboard layouts, monitor hotplug"
  run sudo pacman -S --needed --noconfirm "${I3_PKGS[@]}"
  local package
  for package in "${I3_REPO_OR_AUR_PKGS[@]}"; do install_from_repo_or_aur "$package"; done
  stow_packages "${I3_STOW_PKGS[@]}"
  run "$DOTFILES/system/install.sh"
  run sudo systemctl enable autorandr.service
}

# --- installers ---

install_oh_my_zsh() {
  if [[ -d "$HOME/.oh-my-zsh" ]]; then
    note "oh-my-zsh already installed"
    return
  fi
  local url=https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh
  run_or_note "install oh-my-zsh" bash -c \
    'RUNZSH=no CHSH=no sh -c "$(curl -fsSL "$1")" "" --unattended --keep-zshrc' _ "$url"
}

install_toolchains() {
  run rustup default stable
  run mkdir -p "$HOME/.npm-global" "$NVIM_DATA" "$HOME/.local/bin"
  run npm config set prefix "$HOME/.npm-global"
}

# Downloads a .tar.gz and unpacks it into a folder.
fetch_tarball() {
  local url=$1 destination=$2
  curl -fsSL "$url" | tar -xz -C "$destination"
}

install_debuggers() {
  if [[ ! -d "$NVIM_DATA/debugpy" ]]; then
    run python3 -m venv "$NVIM_DATA/debugpy"
    run "$NVIM_DATA/debugpy/bin/pip" install -q debugpy
  fi

  local js_debug=https://github.com/microsoft/vscode-js-debug/releases/download
  local netcoredbg=https://github.com/Samsung/netcoredbg/releases/latest/download
  [[ -d "$NVIM_DATA/js-debug" ]] || run_or_note "js-debug" fetch_tarball \
    "$js_debug/$JS_DEBUG_VERSION/js-debug-dap-$JS_DEBUG_VERSION.tar.gz" "$NVIM_DATA"

  [[ -x "$HOME/.local/share/netcoredbg/netcoredbg" ]] && return
  run_or_note "netcoredbg" fetch_tarball \
    "$netcoredbg/netcoredbg-linux-amd64.tar.gz" "$HOME/.local/share"
  run ln -sf "$HOME/.local/share/netcoredbg/netcoredbg" "$HOME/.local/bin/netcoredbg"
}

# hopes task data is a private repo, so it needs `gh auth login` first.
install_hopes() {
  run go install github.com/AmaneKai/hopes@latest

  if [[ ! -d "$HOPES_DATA" ]]; then
    if command -v gh >/dev/null && gh auth status >/dev/null 2>&1; then
      run gh repo clone AmaneKai/hopes-data "$HOPES_DATA"
    else
      note "gh not logged in; later run:"
      note "  gh auth login && gh repo clone AmaneKai/hopes-data $HOPES_DATA"
    fi
  fi

  [[ -e "$HOME/.config/hopes/config.toml" ]] && return
  put "$HOME/.config/hopes/config.toml" <<EOT
[sync]
enabled = true
debounce_seconds = 5
data_dir = "$HOPES_DATA"
remote = "origin"
branch = "main"
pull_on_startup = true
EOT
}

step_installers() {
  log "Installers"
  install_oh_my_zsh
  install_toolchains
  install_debuggers
  install_hopes
}

# --- system ---

# Off: removes latency spikes on idle connections, for a little battery.
disable_wifi_powersave() {
  local conf=/etc/NetworkManager/conf.d/wifi-powersave.conf
  if [[ "$DRY" == 1 ]]; then
    note "[dry-run] write $conf"
    return
  fi
  printf '[connection]\nwifi.powersave = 2\n' | sudo tee "$conf" >/dev/null
  sudo systemctl reload NetworkManager || true
}

set_locale() {
  run sudo sed -i 's/^#\(en_US.UTF-8 UTF-8\)/\1/; s/^#\(ja_JP.UTF-8 UTF-8\)/\1/' /etc/locale.gen
  run sudo locale-gen

  local settings=(LANG="$LOCALE") category
  for category in ADDRESS IDENTIFICATION MEASUREMENT MONETARY NAME NUMERIC PAPER TELEPHONE TIME; do
    settings+=("LC_$category=$LOCALE")
  done
  run sudo localectl set-locale "${settings[@]}"
}

step_system() {
  log "System settings (shell, services, locale, keymap)"
  run sudo chsh -s /usr/bin/zsh "$USER"
  run sudo systemctl enable --now NetworkManager bluetooth
  disable_wifi_powersave
  set_locale
  run sudo localectl set-keymap jp106
  run sudo localectl set-x11-keymap jp jp106 "" terminate:ctrl_alt_bksp
}

# --- kde ---

kde_keyboard() {
  local key value
  while read -r key value; do
    kw --file kxkbrc --group Layout --key "$key" "$value"
  done <<'EOT'
Use true
LayoutList jp
VariantList
Model jp106
ResetOldOptions true
Options terminate:ctrl_alt_bksp
EOT
}

# Qt's font string: family, size, then Qt's default weight and style fields.
qt_font() {
  echo "$FONT,$1,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
}

kde_fonts() {
  local font small key
  font=$(qt_font "$FONT_SIZE")
  small=$(qt_font "$SMALL_FONT_SIZE")
  for key in font fixed menuFont toolBarFont activeFont; do
    kw --file kdeglobals --group General --key "$key" "$font"
  done
  kw --file kdeglobals --group General --key smallestReadableFont "$small"
  kw --file kdeglobals --group WM --key activeFont "$font"
  for key in gtk-3.0 gtk-4.0; do
    kw --file "$HOME/.config/$key/settings.ini" --group Settings \
      --key gtk-font-name "$FONT, $FONT_SIZE"
  done
}

kde_colors() {
  if has_session && command -v plasma-apply-colorscheme >/dev/null; then
    plasma-apply-colorscheme RosePine || true
    return
  fi
  kw --file kdeglobals --group General --key ColorScheme RosePine
}

write_fcitx_profile() {
  if grep -qs '^Name=mozc' "$HOME/.config/fcitx5/profile"; then
    note "fcitx5 profile already has mozc; leaving it"
    return
  fi
  put "$HOME/.config/fcitx5/profile" <<'EOT'
[Groups/0]
Name=Default
Default Layout=jp
DefaultIM=mozc

[Groups/0/Items/0]
Name=keyboard-jp
Layout=

[Groups/0/Items/1]
Name=mozc
Layout=

[GroupOrder]
0=Default
EOT
}

write_fcitx_config() {
  grep -qs ShareInputState "$HOME/.config/fcitx5/config" && return
  put "$HOME/.config/fcitx5/config" <<'EOT'
[Hotkey/TriggerKeys]
0=Zenkaku_Hankaku
1=Control+space

[Behavior]
# Share input state across all windows and programs
ShareInputState=All
EOT
}

# KWin must launch fcitx5: never start it by hand or from autostart.
kde_japanese_input() {
  write_fcitx_profile
  write_fcitx_config
  kw --file kwinrc --group Wayland --key InputMethod \
    /usr/share/applications/org.fcitx.Fcitx5.desktop
  put "$HOME/.config/autostart/org.fcitx.Fcitx5.desktop" <<'EOT'
[Desktop Entry]
Type=Application
Name=Fcitx 5
Hidden=true
EOT
}

# Runs the given kwriteconfig6 command on the greeter's image setting in a file.
set_greeter_image() {
  local file=$1 key=$2 image=$3
  shift 3
  "$@" --file "$file" "${GREETER_IMAGE[@]}" --key "$key" "$image"
}

installed() {
  pacman -Q "$1" >/dev/null 2>&1
}

# Plasma Login Manager cannot read $HOME, so it gets a shared copy.
login_wallpaper() {
  local source=$1
  if ! installed plasma-login-manager; then
    installed sddm \
      && note "SDDM detected: set the login wallpaper in System Settings > Login Screen"
    return 0
  fi

  local shared="$SHARED_WALLPAPER_DIR/$WALLPAPER_NAME"
  run sudo mkdir -p "$SHARED_WALLPAPER_DIR"
  run sudo install -m644 "$source" "$shared"
  run sudo kwriteconfig6 --file /etc/plasmalogin.conf --group Greeter \
    --key WallpaperPluginId org.kde.image
  set_greeter_image /etc/plasmalogin.conf Image "file://$shared" run sudo kwriteconfig6
}

kde_wallpaper() {
  local source="$DOTFILES/assets/wallpapers/$WALLPAPER_NAME"
  local copy="$WALLPAPER_DIR/$WALLPAPER_NAME"
  if [[ ! -f "$source" ]]; then
    note "$source missing; skipping wallpaper"
    return
  fi
  run mkdir -p "$WALLPAPER_DIR"
  run cp -n "$source" "$copy"

  if has_session && command -v plasma-apply-wallpaperimage >/dev/null; then
    plasma-apply-wallpaperimage "$copy" || true
  else
    note "no Plasma session; set the desktop wallpaper after first login"
  fi

  local key
  for key in Image PreviewImage; do
    set_greeter_image kscreenlockerrc "$key" "file://$copy" kw
  done
  login_wallpaper "$source"
}

step_kde() {
  log "KDE Plasma (Wayland): layout, fonts, theme, Japanese input, wallpaper"
  if ! command -v kwriteconfig6 >/dev/null; then
    note "kwriteconfig6 not found (Plasma not installed?); skipping"
    return
  fi
  kde_keyboard
  kde_fonts
  kde_colors
  kde_japanese_input
  kde_wallpaper
}

print_leftovers() {
  cat <<'EOT'

==> Done. Remaining by hand:
  - Log out and back in (zsh login shell, keyboard layout, fcitx5 via KWin, fonts, locale).
    A live Plasma session rewrites kxkbrc and the fcitx5 profile on logout, so run this
    script from a TTY or before your first Plasma login on a fresh install.
  - SSH keys, git credentials, browser and app logins are NOT restored.
  - jdtls (Java LSP) is not installed; the repo's scripts/jdtls link was ignored.
EOT
}

main() {
  parse_args "$@"
  check_distro
  local step
  for step in "${STEPS[@]}"; do
    if want "$step"; then "step_$step"; else note "skipping $step"; fi
  done
  print_leftovers
}

main "$@"
