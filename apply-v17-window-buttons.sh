#!/usr/bin/env bash
# V17: make SP window buttons actually accessible.
# Found: HideTopBar intellihide=false + active-window=false (panel always visible, inconsistent
# with "topbar disappears when app in use"). Restore v4-verified combo: panel hides for
# maximized/focused apps, reveals on top-edge hover where SP buttons live.
# SP buttons theme default->yaru (Ubuntu-matching, clearly visible icons).
set -u
H=org.gnome.shell.extensions.hidetopbar
gsettings set $H enable-intellihide true
gsettings set $H enable-active-window true
gsettings set $H mouse-sensitive true
S=org.gnome.shell.extensions.simple-pleasures
gsettings set $S show-window-buttons 'always'
gsettings set $S window-buttons-theme 'yaru'
gsettings set $S window-buttons-placement 'auto'
echo "hidetopbar: intellihide=$(gsettings get $H enable-intellihide) active=$(gsettings get $H enable-active-window) mouse=$(gsettings get $H mouse-sensitive)"
echo "SP buttons: mode=$(gsettings get $S show-window-buttons) theme=$(gsettings get $S window-buttons-theme) placement=$(gsettings get $S window-buttons-placement)"
echo "SP state: $(gnome-extensions show simplepleasures@somepaulo.github.io 2>/dev/null | grep -E 'Enabled|State' | tr '\n' ' ')"
sleep 2
echo "recent SP errors (last 2 min): $(journalctl --user --since '2 minutes ago' --no-pager 2>/dev/null | grep -c 'windowButtons' || true)"
