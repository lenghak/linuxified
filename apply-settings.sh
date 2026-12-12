#!/usr/bin/env bash
# A4 B1 C1 D2 E1 + F(always-hide app titlebars) + G(hide topbar when app in use)
# Backup before: backup/dconf-before-apply.txt  (restore: dconf load / < backup/...)
set -u

echo "== make extension schemas visible to gsettings =="
mkdir -p ~/.local/share/glib-2.0/schemas
cp ~/.local/share/gnome-shell/extensions/hidetopbar@mathieu.bidon.ca/schemas/*.xml ~/.local/share/glib-2.0/schemas/ 2>/dev/null || true
cp ~/.local/share/gnome-shell/extensions/simplepleasures@somepaulo.github.io/schemas/*.xml ~/.local/share/glib-2.0/schemas/ 2>/dev/null || true
cp ~/.local/share/gnome-shell/extensions/rounded-window-corners@fxgn/schemas/*.xml ~/.local/share/glib-2.0/schemas/ 2>/dev/null || true
cp ~/.local/share/gnome-shell/extensions/blur-my-shell@aunetx/schemas/*.xml ~/.local/share/glib-2.0/schemas/ 2>/dev/null || true
glib-compile-schemas ~/.local/share/glib-2.0/schemas/ || true

echo "== E1: Orchis Orange Dark shell + gtk theme, orange accent, amber cursor =="
gsettings set org.gnome.shell.extensions.user-theme name 'Orchis-Orange-Dark-Compact'
gsettings set org.gnome.desktop.interface gtk-theme 'Orchis-Orange-Dark-Compact'
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
gsettings set org.gnome.desktop.interface accent-color 'orange'
gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Modern-Amber'

echo "== B1: Dash-to-Dock bottom, small floating glass pill =="
D=org.gnome.shell.extensions.dash-to-dock
gsettings set $D dock-position 'BOTTOM'
gsettings set $D extend-height false
gsettings set $D dash-max-icon-size 32
gsettings set $D transparency-mode 'FIXED'
gsettings set $D custom-background-color true
gsettings set $D background-color '#14172e'
gsettings set $D background-opacity 0.30
gsettings set $D running-indicator-style 'DOTS'
gsettings set $D autohide false
gsettings set $D intellihide false
gsettings set $D apply-custom-theme false
gsettings set $D show-show-apps-button true

echo "== C1: Blur-my-Shell Liquid Glass pipelines =="
for s in panel dash-to-dock overview appfolder lockscreen popup screenshot; do
  gsettings set org.gnome.shell.extensions.blur-my-shell.$s pipeline 'pipeline_liquid_glass' || echo "  fail $s"
done
P=org.gnome.shell.extensions.blur-my-shell.popup
gsettings set $P corner-radius 12
gsettings set $P menu-corner-radius 12
gsettings set $P quick-settings-corner-radius 16
gsettings set $P calendar-corner-radius 14
gsettings set $P notification-corner-radius 12
gsettings set $P osd-corner-radius 14
gsettings set $P dialog-corner-radius 12
gsettings set $P submenu-corner-radius 12
gsettings set $P screenshot-corner-radius 16

echo "== D2: Rounded Window Corners radius 6 =="
gsettings set org.gnome.shell.extensions.rounded-window-corners-reborn global-rounded-corner-settings \
  "{'padding': <{'left': <uint32 1>, 'right': <uint32 1>, 'top': <uint32 1>, 'bottom': <uint32 1>}>, 'keepRoundedCorners': <{'maximized': <false>, 'fullscreen': <false>}>, 'borderRadius': <uint32 6>, 'smoothing': <0>, 'borderColor': <[0.5, 0.5, 0.5, 1.0]>, 'enabled': <true>}" \
  || echo "  rounded-corners set FAILED"

echo "== F: Simple Pleasures - hide app titlebars ALWAYS, buttons+title in top bar =="
S=org.gnome.shell.extensions.simple-pleasures
gsettings set $S hide-window-titlebars 'always'
gsettings set $S show-window-title 'always'
gsettings set $S show-window-buttons 'always'
gsettings set $S panel-corners false
gsettings set $S screen-corners false
gsettings set $S show-appmenu-button false

echo "== G: Hide Top Bar - intellihide when app uses space, reveal at top edge =="
H=org.gnome.shell.extensions.hidetopbar
gsettings set $H enable-intellihide true
gsettings set $H enable-active-window true
gsettings set $H mouse-sensitive true
gsettings set $H show-in-overview true

echo "== enable extensions (new ones activate after logout/login on Wayland) =="
gsettings set org.gnome.shell enabled-extensions \
  "['blur-my-shell@aunetx', 'just-perfection-desktop@just-perfection', 'dash-to-dock@micxgx.gmail.com', 'rounded-window-corners@fxgn', 'burn-my-windows@schneegans.github.com', 'compiz-windows-effect@hermes83.github.com', 'Vitals@CoreCoding.com', 'user-theme-x@tuberry.github.io', 'user-theme@gnome-shell-extensions.gcampax.github.com', 'hidetopbar@mathieu.bidon.ca', 'simplepleasures@somepaulo.github.io']"

echo "== READBACK =="
echo "gtk-theme: $(gsettings get org.gnome.desktop.interface gtk-theme)"
echo "shell-theme: $(gsettings get org.gnome.shell.extensions.user-theme name)"
echo "accent: $(gsettings get org.gnome.desktop.interface accent-color)"
echo "cursor: $(gsettings get org.gnome.desktop.interface cursor-theme)"
echo "dock: pos=$(gsettings get $D dock-position) extend=$(gsettings get $D extend-height) icon=$(gsettings get $D dash-max-icon-size) opacity=$(gsettings get $D background-opacity) bg=$(gsettings get $D background-color) transp=$(gsettings get $D transparency-mode)"
echo "blur panel pipeline: $(gsettings get org.gnome.shell.extensions.blur-my-shell.panel pipeline)"
echo "blur dock pipeline: $(gsettings get org.gnome.shell.extensions.blur-my-shell.dash-to-dock pipeline)"
echo "blur popup pipeline: $(gsettings get org.gnome.shell.extensions.blur-my-shell.popup pipeline)"
echo "rounded: $(gsettings get org.gnome.shell.extensions.rounded-window-corners-reborn global-rounded-corner-settings | grep -o 'borderRadius[^,]*')"
echo "titlebars: hide=$(gsettings get $S hide-window-titlebars) title=$(gsettings get $S show-window-title) buttons=$(gsettings get $S show-window-buttons)"
echo "hidetopbar: intellihide=$(gsettings get $H enable-intellihide) mouse=$(gsettings get $H mouse-sensitive)"
