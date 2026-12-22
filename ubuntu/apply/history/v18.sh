#!/usr/bin/env bash
# V18: hide title bars on ALL apps via Simple Pleasures native feature (no custom CSS).
#  hide-window-titlebars=always:
#   - GTK/CSD apps: headerbar TITLE + window controls hidden (CSS in gtk.css), toolbar kept (Save/search/menus work)
#   - SSD/X11 apps: _MOTIF_WM_HINTS via xprop -> mutter removes titlebar frame entirely (no gap)
#  Window buttons live in top panel: show-window-buttons=always (v17), yaru theme.
#  Electron apps (OpenCode/browser internal tabs) unaffected by GNOME - native app setting needed (vertical tabs).
set -u
S=org.gnome.shell.extensions.simple-pleasures
gsettings set $S hide-window-titlebars 'always'
gsettings set $S show-window-buttons 'always'
gsettings set $S show-window-title 'never'
sleep 2
echo "SP hide-titlebars: $(gsettings get $S hide-window-titlebars) | buttons: $(gsettings get $S show-window-buttons) | title-in-panel: $(gsettings get $S show-window-title)"
echo "--- gtk.css written by SP ---"
ls -la ~/.config/gtk-4.0/gtk.css ~/.config/gtk-3.0/gtk.css 2>&1 | head -n 3
grep -c "SIMPLE-PLEASURES" ~/.config/gtk-4.0/gtk.css ~/.config/gtk-3.0/gtk.css 2>/dev/null
grep -m2 "windowcontrols" ~/.config/gtk-4.0/gtk.css 2>/dev/null | head -n 2
echo "SP state: $(gnome-extensions show simplepleasures@somepaulo.github.io 2>/dev/null | grep -E 'Enabled|State' | tr '\n' ' ')"
