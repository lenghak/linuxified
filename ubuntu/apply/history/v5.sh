#!/usr/bin/env bash
# V5: remove clipboard icon + menu/window buttons from top bar.
# Clipboard replacement lives in the app grid instead: GPaste (gpaste-2 package,
# systemd user service org.gnome.GPaste.service, GUI apps org.gnome.GPaste.Ui/.Preferences).
#   install: sudo apt install -y gpaste-2   (NOT gnome-shell-extension-gpaste = topbar icon again)
set -u
gsettings set org.gnome.shell enabled-extensions \
  "['blur-my-shell@aunetx', 'just-perfection-desktop@just-perfection', 'dash-to-dock@micxgx.gmail.com', 'rounded-window-corners@fxgn', 'burn-my-windows@schneegans.github.com', 'compiz-windows-effect@hermes83.github.com', 'user-theme-x@tuberry.github.io', 'user-theme@gnome-shell-extensions.gcampax.github.com', 'hidetopbar@mathieu.bidon.ca', 'simplepleasures@somepaulo.github.io', 'Resource_Monitor@Ory0n', 'mediacontrols@GitPowerInc.github.com']"
gsettings set org.gnome.shell.extensions.simple-pleasures show-window-buttons 'never'
gsettings set org.gnome.shell.extensions.simple-pleasures show-appmenu-button false
systemctl --user start org.gnome.GPaste.service 2>/dev/null || true
echo "clipboard-indicator enabled entries: $(gsettings get org.gnome.shell enabled-extensions | grep -c clipboard-indicator || true) (want 0)"
echo "SP window-buttons: $(gsettings get org.gnome.shell.extensions.simple-pleasures show-window-buttons) (want never)"
echo "SP appmenu-button: $(gsettings get org.gnome.shell.extensions.simple-pleasures show-appmenu-button) (want false)"
echo "SP window-title (kept): $(gsettings get org.gnome.shell.extensions.simple-pleasures show-window-title)"
echo "GPaste daemon: $(systemctl --user is-active org.gnome.GPaste.service 2>/dev/null)"
