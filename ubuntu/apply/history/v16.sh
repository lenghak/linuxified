#!/usr/bin/env bash
# V16: fix dialog text-background patch using BLUR-MY-SHELL OPTIONS (no custom CSS).
# Root cause chain: BM popup background style (override-background ON) adds
# bms-popup-background-* class -> .modal-dialog made translucent (rgba .5/transparent)
# while Orchis .modal-dialog-content-box keeps opaque #2C2C2C -> visible rectangle behind text.
# BM-native fix: popup override-background=false -> no background class -> theme opaque dialog
# applies uniformly (content-box same color) -> patch impossible. Dialog blur layers back ON
# (blur-dialogs + blur-behind-dialogs defaults) - hidden behind opaque dialog, backdrop frosts around it.
# Also restores v10/v11 state BM-on: liquid pipelines panel/dash/overview, popup even default,
# applications Ptyxis-only whitelist, dock opacity 0.35, Ptyxis Sunset palette (recreated).
set -u
P=org.gnome.shell.extensions.blur-my-shell.popup
gsettings set $P override-background false
gsettings set $P blur-dialogs true
gsettings set $P blur-behind-dialogs true
gsettings set $P pipeline 'pipeline_default'
gsettings set $P pipeline-auto-mode false
for s in panel dash-to-dock overview appfolder lockscreen screenshot; do
  gsettings set org.gnome.shell.extensions.blur-my-shell.$s blur true || true
  gsettings set org.gnome.shell.extensions.blur-my-shell.$s pipeline 'pipeline_liquid_glass' || true
done
A=org.gnome.shell.extensions.blur-my-shell.applications
gsettings set $A blur true
gsettings set $A enable-all false
gsettings set $A blur-menus false
gsettings set $A whitelist "['org.gnome.Ptyxis', 'ptyxis', 'dev.ptyxis.Ptyxis']"
gsettings set $A pipeline 'pipeline_liquid_glass'
gsettings set org.gnome.shell.extensions.dash-to-dock background-opacity 0.35
mkdir -p ~/.local/share/ptyxis/palettes
cat > ~/.local/share/ptyxis/palettes/Sunset.palette <<'PAL'
[Palette]
Name=Sunset
Background=#0A0C25
Foreground=#F2E8E0
Cursor=#FC8654
Color0=#23264A
Color1=#F0764A
Color2=#9ECE6A
Color3=#FCC149
Color4=#7AA2F7
Color5=#C06C8E
Color6=#7DCFFF
Color7=#C9CFE8
Color8=#3A3E66
Color9=#FF8A5C
Color10=#B5E48C
Color11=#FFD97A
Color12=#9DB9FF
Color13=#E08AB0
Color14=#A5E3FF
Color15=#FFFFFF
PAL
U=b691e0f59e8ff3aec1a124a96b19f248
dconf write /org/gnome/Ptyxis/Profile/$U/palette "'sunset'"
dconf write /org/gnome/Ptyxis/Profile/$U/opacity "0.86"
dconf write /org/gnome/Ptyxis/Profile/$U/bold-is-just-bright "true" 2>/dev/null || dconf write /org/gnome/Ptyxis/Profile/$U/bold-is-bright "true"
gsettings set org.gnome.Ptyxis use-system-font false
gsettings set org.gnome.Ptyxis font-name 'GoogleSansCode Nerd Font Mono 11'
echo "== VERIFY =="
echo "BM popup: override-bg=$(gsettings get $P override-background) blur-dialogs=$(gsettings get $P blur-dialogs) behind=$(gsettings get $P blur-behind-dialogs) pipeline=$(gsettings get $P pipeline)"
echo "BM panel: blur=$(gsettings get org.gnome.shell.extensions.blur-my-shell.panel blur) pipeline=$(gsettings get org.gnome.shell.extensions.blur-my-shell.panel pipeline)"
echo "BM apps: blur=$(gsettings get $A blur) enable-all=$(gsettings get $A enable-all) blur-menus=$(gsettings get $A blur-menus) whitelist=$(gsettings get $A whitelist)"
echo "dock opacity: $(gsettings get org.gnome.shell.extensions.dash-to-dock background-opacity)"
echo "ptyxis: palette=$(dconf read /org/gnome/Ptyxis/Profile/$U/palette) opacity=$(dconf read /org/gnome/Ptyxis/Profile/$U/opacity)"
echo "BM ext: $(gnome-extensions show blur-my-shell@aunetx 2>/dev/null | grep -E 'Enabled|State' | tr '\n' ' ')"
