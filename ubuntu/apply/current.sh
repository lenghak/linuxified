#!/usr/bin/env bash
# Apply the recorded Ubuntu 26.04 setup (snapshot 2026-12-22) to the current user.
# See ../STATE.md for prerequisites (theme, icons, fonts, extensions, packages, ble.sh).
# Overwrites existing config files after making .bak-<timestamp> backups.
set -euo pipefail

HERE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
UBUNTU=$(cd -- "$HERE/.." && pwd)
SHARED=$(cd -- "$UBUNTU/../shared" && pwd)
CONFIGS="$UBUNTU/configs"
STAMP=$(date +%Y%m%d-%H%M%S)

backup_cp() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname -- "$dst")"
  if [ -e "$dst" ]; then
    cp -a -- "$dst" "$dst.bak-$STAMP"
    echo "backup: $dst -> $dst.bak-$STAMP"
  fi
  cp -- "$src" "$dst"
  echo "wrote:  $dst"
}

echo "== configs (backed up) =="
backup_cp "$SHARED/starship.toml"       "$HOME/.config/starship.toml"
backup_cp "$SHARED/shell/bashrc"        "$HOME/.bashrc"
backup_cp "$SHARED/shell/blerc"         "$HOME/.blerc"
backup_cp "$SHARED/shell/inputrc"       "$HOME/.inputrc"
backup_cp "$SHARED/winc/config.json"    "$HOME/.config/winc/config.json"
backup_cp "$CONFIGS/gtk/3.0/gtk.css" "$HOME/.config/gtk-3.0/gtk.css"
backup_cp "$CONFIGS/gtk/4.0/gtk.css" "$HOME/.config/gtk-4.0/gtk.css"
backup_cp "$CONFIGS/mimeapps.list" "$HOME/.config/mimeapps.list"
backup_cp "$CONFIGS/ptyxis/Sunset.palette" "$HOME/.local/share/ptyxis/palettes/Sunset.palette"

echo "== dconf: Blur my Shell + Ptyxis =="
dconf load /org/gnome/shell/extensions/blur-my-shell/ < "$CONFIGS/blur_my_shell/dconf.txt"
dconf load /org/gnome/Ptyxis/ < "$CONFIGS/ptyxis/dconf.txt"

echo "== gsettings: interface =="
I=org.gnome.desktop.interface
gsettings set $I gtk-theme 'Orchis-Orange-Dark-Compact'
gsettings set $I icon-theme 'Colloid-Orange'
gsettings set $I cursor-theme 'Bibata-Modern-Ice'
gsettings set $I cursor-size 24
gsettings set $I accent-color 'orange'
gsettings set $I color-scheme 'default'
gsettings set $I font-name 'JetBrainsMono Nerd Font Medium 11'
gsettings set $I document-font-name 'GoogleSansCode Nerd Font Medium 11'
gsettings set $I monospace-font-name 'GoogleSansCode Nerd Font Semi-Bold 11'
gsettings set $I text-scaling-factor 1.15

echo "== gsettings: shell theme + extensions =="
gnome-extensions enable user-theme@gnome-shell-extensions.gcampax.github.com 2>/dev/null || true
gsettings set org.gnome.shell.extensions.user-theme name 'Orchis-Orange-Dark-Compact' 2>/dev/null || true
gsettings set org.gnome.shell enabled-extensions "['blur-my-shell@aunetx', 'just-perfection-desktop@just-perfection', 'dash-to-dock@micxgx.gmail.com', 'hidetopbar@mathieu.bidon.ca', 'simplepleasures@somepaulo.github.io', 'mediacontrols@GitPowerInc.github.com', 'undecorate@sun.wxg@gmail.com', 'user-theme@gnome-shell-extensions.gcampax.github.com', 'appindicatorsupport@rgcjonas.gmail.com']"

echo "== gsettings: dash-to-dock =="
D=org.gnome.shell.extensions.dash-to-dock
gsettings set $D dock-position 'BOTTOM'
gsettings set $D extend-height false
gsettings set $D dash-max-icon-size 36
gsettings set $D transparency-mode 'FIXED'
gsettings set $D custom-background-color true
gsettings set $D background-color '#14172e'
gsettings set $D background-opacity 0.35
gsettings set $D running-indicator-style 'DOTS'
gsettings set $D autohide false
gsettings set $D intellihide false
gsettings set $D apply-custom-theme false
gsettings set $D show-show-apps-button true
gsettings set $D click-action 'cycle-windows'
gsettings set $D shortcut "['<Super>q']"

echo "== gsettings: just-perfection / simple-pleasures / hidetopbar =="
J=org.gnome.shell.extensions.just-perfection
gsettings set $J panel-size 42
gsettings set $J panel-button-padding-size 17
gsettings set $J panel-indicator-padding-size 17
gsettings set $J panel-icon-size 16
gsettings set $J window-preview-caption false
gsettings set $J window-menu true
gsettings set $J animation 1
gsettings set $J startup-status 1

S=org.gnome.shell.extensions.simple-pleasures
gsettings set $S hide-window-titlebars 'always'
gsettings set $S show-window-title 'never'
gsettings set $S show-window-buttons 'always'
gsettings set $S window-buttons-placement 'left'
gsettings set $S window-buttons-theme 'yaru'
gsettings set $S hide-app-menu-icon true
gsettings set $S enable-titlebar-actions false
gsettings set $S panel-corners false
gsettings set $S screen-corners false
gsettings set $S show-appmenu-button false
gsettings set $S hot-edge false

H=org.gnome.shell.extensions.hidetopbar
gsettings set $H enable-intellihide true
gsettings set $H enable-active-window false
gsettings set $H mouse-sensitive true
gsettings set $H show-in-overview true

echo "== misc =="
gsettings set org.gnome.desktop.wm.keybindings activate-window-menu "['<Alt>space']"
gsettings set org.gnome.mutter experimental-features "['scale-monitor-framebuffer', 'xwayland-native-scaling']"

echo "Done. Log out/in (Wayland) if extensions/themes don't refresh; open a new terminal for ble.sh."
