#!/usr/bin/env bash
# V2 feedback round:
#  - remove Workspace Indicator from top bar
#  - 95% transparency on panel + dock (alpha 0.05)
#  - dock spacing clean token: 16px (1rem) inline padding + bottom offset, 8px block padding
#  - hide ALL GTK headerbars (strong CSS after Simple Pleasures block)
#  - clip OpenCode (Electron) titlebar via Rounded Window Corners per-app top padding 44px
set -u

echo "== 1. remove workspace-indicator (and stale Vitals entry) from enabled =="
gsettings set org.gnome.shell enabled-extensions \
  "['blur-my-shell@aunetx', 'just-perfection-desktop@just-perfection', 'dash-to-dock@micxgx.gmail.com', 'rounded-window-corners@fxgn', 'burn-my-windows@schneegans.github.com', 'compiz-windows-effect@hermes83.github.com', 'user-theme-x@tuberry.github.io', 'user-theme@gnome-shell-extensions.gcampax.github.com', 'hidetopbar@mathieu.bidon.ca', 'simplepleasures@somepaulo.github.io', 'Resource_Monitor@Ory0n', 'clipboard-indicator@tudmotu.com', 'mediacontrols@GitPowerInc.github.com']"
echo "enabled now: $(gsettings get org.gnome.shell enabled-extensions | grep -c workspace-indicator || true) workspace-indicator entries (want 0)"

echo "== 2. dock 95% transparent =="
gsettings set org.gnome.shell.extensions.dash-to-dock background-opacity 0.05
echo "dock background-opacity: $(gsettings get org.gnome.shell.extensions.dash-to-dock background-opacity)"

echo "== 3. shell theme patch: panel/dash alpha 0.05 + 16px dock token =="
python3 - <<'PY'
import re, pathlib
p = pathlib.Path.home() / ".themes/Orchis-Orange-Dark-Compact/gnome-shell/gnome-shell.css"
css = p.read_text()
css = re.sub(r"/\* HYPR-CHOOSER-V2 BEGIN \*/.*?/\* HYPR-CHOOSER-V2 END \*/\n?", "", css, flags=re.S)
block = """/* HYPR-CHOOSER-V2 BEGIN */
#panel { background-color: rgba(10, 12, 37, 0.05) !important; }
#panel .panel-corner { -panel-corner-background-color: rgba(10, 12, 37, 0.05) !important; }
#dash { padding-left: 0 !important; padding-right: 0 !important; margin-bottom: 16px !important; }
#dash .dash-background { background-color: rgba(10, 12, 37, 0.05) !important; border-radius: 12px !important; padding: 8px 16px !important; }
#dash .dash-item-container { margin: 0 4px !important; }
#dash .dash-item-container .show-apps { padding-bottom: 0 !important; }
/* HYPR-CHOOSER-V2 END */
"""
p.write_text(css.rstrip() + "\n" + block)
print("patched", p)
PY

echo "== 4. GTK: hide ALL headerbars (after Simple Pleasures block) =="
python3 - <<'PY'
import re, pathlib
for ver, sel in [
    ("4.0", "window:not(.dialog):not(.popup):not(.about):not(.messagedialog):not(.preferences) headerbar,\nwindow:not(.dialog):not(.popup):not(.about):not(.messagedialog):not(.preferences) .titlebar"),
    ("3.0", "window:not(.dialog):not(.popup):not(.about):not(.messagedialog):not(.preferences) headerbar:not(.selection-mode),\nwindow:not(.dialog):not(.popup):not(.about):not(.messagedialog):not(.preferences) .titlebar:not(.selection-mode)"),
]:
    d = pathlib.Path.home() / f".config/gtk-{ver}"
    d.mkdir(parents=True, exist_ok=True)
    p = d / "gtk.css"
    css = p.read_text() if p.exists() else ""
    css = re.sub(r"/\* HYPR-CHOOSER hide-all-headerbars BEGIN \*/.*?/\* HYPR-CHOOSER hide-all-headerbars END \*/\n?", "", css, flags=re.S)
    block = f"/* HYPR-CHOOSER hide-all-headerbars BEGIN */\n{sel} {{\n  margin-top: -200px; opacity: 0; min-height: 0px; padding-top: 0; padding-bottom: 0; border-width: 0;\n}}\n/* HYPR-CHOOSER hide-all-headerbars END */\n"
    p.write_text(css.rstrip() + "\n" + block)
    print("patched", p)
PY

echo "== 5. OpenCode (Electron): clip top 44px via Rounded Window Corners custom settings =="
gsettings set org.gnome.shell.extensions.rounded-window-corners-reborn custom-rounded-corner-settings \
  "{'ai.opencode.desktop': <{'padding': <{'left': <uint32 1>, 'right': <uint32 1>, 'top': <uint32 44>, 'bottom': <uint32 1>}>, 'keepRoundedCorners': <{'maximized': <true>, 'fullscreen': <true>}>, 'borderRadius': <uint32 6>, 'smoothing': <0>, 'borderColor': <[0.5, 0.5, 0.5, 1.0]>, 'enabled': <true>}>}" \
  && echo "custom set OK" || echo "custom set FAILED"
echo "readback: $(gsettings get org.gnome.shell.extensions.rounded-window-corners-reborn custom-rounded-corner-settings | head -c 400)"

echo "== DONE v2 =="
echo "NOTE: GTK apps must be RESTARTED to load new gtk.css. Shell theme patch needs logout/login."
