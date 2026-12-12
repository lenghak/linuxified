#!/usr/bin/env bash
# V6: remove window TITLE text from top panel too, but keep the window MENU
# presented near the title-bar position (on demand, no reserved space):
#  - Alt+Space  -> mutter window menu at top-left of focused window (near titlebar spot)
#  - right-click empty panel space -> window menu (Simple Pleasures titlebar actions)
#  - double-click empty panel space -> maximize toggle (same SP feature)
set -u
cp ~/.local/share/gnome-shell/extensions/just-perfection-desktop@just-perfection/schemas/*.xml ~/.local/share/glib-2.0/schemas/ 2>/dev/null || true
glib-compile-schemas ~/.local/share/glib-2.0/schemas/ 2>/dev/null || true
gsettings set org.gnome.shell.extensions.simple-pleasures show-window-title 'never'
gsettings set org.gnome.shell.extensions.simple-pleasures show-window-buttons 'never'
gsettings set org.gnome.shell.extensions.simple-pleasures show-appmenu-button false
gsettings set org.gnome.shell.extensions.simple-pleasures enable-titlebar-actions true
gsettings set org.gnome.desktop.wm.keybindings activate-window-menu "['<Alt>space']"
gsettings set org.gnome.shell.extensions.just-perfection window-menu true 2>/dev/null || true
echo "SP title-in-panel: $(gsettings get org.gnome.shell.extensions.simple-pleasures show-window-title) (want never)"
echo "SP buttons-in-panel: $(gsettings get org.gnome.shell.extensions.simple-pleasures show-window-buttons) (want never)"
echo "SP appmenu-button: $(gsettings get org.gnome.shell.extensions.simple-pleasures show-appmenu-button) (want false)"
echo "SP titlebar-actions: $(gsettings get org.gnome.shell.extensions.simple-pleasures enable-titlebar-actions) (want true)"
echo "Alt+Space window menu: $(gsettings get org.gnome.desktop.wm.keybindings activate-window-menu)"
echo "JP window-menu: $(gsettings get org.gnome.shell.extensions.just-perfection window-menu 2>/dev/null)"
