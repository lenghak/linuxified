#!/usr/bin/env bash
# V3: "titlebar disappeared" = NO GAP (layout space must collapse to zero, not just fade out)
#  - GTK headerbars: collapse allocation (min-height 0 + negative margin on headerbar AND windowhandle)
#  - OpenCode/Electron clip REVERTED (44px -> 1px): clipping leaves a transparent gap strip inside the window
#  - HideTopBar: enable-active-window=false (was causing active window flush vs inactive window gap band)
set -u

python3 - <<'PY'
import re, pathlib
for ver in ["4.0", "3.0"]:
    p = pathlib.Path.home() / f".config/gtk-{ver}/gtk.css"
    css = p.read_text() if p.exists() else ""
    css = re.sub(r"/\* HYPR-CHOOSER hide-all-headerbars BEGIN \*/.*?/\* HYPR-CHOOSER hide-all-headerbars END \*/\n?", "", css, flags=re.S)
    sel = ("window:not(.dialog):not(.popup):not(.about):not(.messagedialog):not(.preferences) headerbar,\n"
           "window:not(.dialog):not(.popup):not(.about):not(.messagedialog):not(.preferences) .titlebar,\n"
           "window:not(.dialog):not(.popup):not(.about):not(.messagedialog):not(.preferences) windowhandle")
    block = f"/* HYPR-CHOOSER hide-all-headerbars BEGIN */\n{sel} {{\n  margin-top: -200px; opacity: 0; min-height: 0px; padding-top: 0; padding-bottom: 0; border-width: 0; }}\n{sel} > * {{\n  min-height: 0px; padding-top: 0; padding-bottom: 0; }}\n/* HYPR-CHOOSER hide-all-headerbars END */\n"
    p.write_text(css.rstrip() + "\n" + block)
    print("v3 patched", p)
PY

gsettings set org.gnome.shell.extensions.rounded-window-corners-reborn custom-rounded-corner-settings \
  "{'ai.opencode.desktop': <{'padding': <{'left': <uint32 1>, 'right': <uint32 1>, 'top': <uint32 1>, 'bottom': <uint32 1>}>, 'keepRoundedCorners': <{'maximized': <true>, 'fullscreen': <true>}>, 'borderRadius': <uint32 6>, 'smoothing': <0>, 'borderColor': <[0.5, 0.5, 0.5, 1.0]>, 'enabled': <true>}>}"

gsettings set org.gnome.shell.extensions.hidetopbar enable-active-window false
gsettings set org.gnome.shell.extensions.hidetopbar enable-intellihide true
gsettings set org.gnome.shell.extensions.hidetopbar mouse-sensitive true

echo "hidetopbar: intellihide=$(gsettings get org.gnome.shell.extensions.hidetopbar enable-intellihide) active-window=$(gsettings get org.gnome.shell.extensions.hidetopbar enable-active-window) mouse=$(gsettings get org.gnome.shell.extensions.hidetopbar mouse-sensitive)"
echo "opencode clip top: $(gsettings get org.gnome.shell.extensions.rounded-window-corners-reborn custom-rounded-corner-settings | grep -o "'top': <uint32 [0-9]*>")"
