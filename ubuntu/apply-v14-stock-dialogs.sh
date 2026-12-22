#!/usr/bin/env bash
# V14: dialogs/GTK windows back to stock (user: "gtk dialog... corrupted with background blur")
#  Found live in this session: gtk.css recreated at login by Simple Pleasures (mode was back on),
#  BM applications blur = enable-all + blur-menus (someone toggled prefs). Fixes:
#  - SP hide-window-titlebars=never (disable() removes its gtk.css block + restores X11 hints)
#  - BM applications blur=false, enable-all=false, blur-menus=false (no app-window blur at all)
#  - manually strip any leftover SP/BM blocks from gtk css; delete files if empty
#  Panel/dock/popup blur untouched. Theme modal patch already removed in v13 (needs login to reload).
set -u
echo "before: SP hide=$(gsettings get org.gnome.shell.extensions.simple-pleasures hide-window-titlebars) | BM apps blur=$(gsettings get org.gnome.shell.extensions.blur-my-shell.applications blur) enable-all=$(gsettings get org.gnome.shell.extensions.blur-my-shell.applications enable-all) blur-menus=$(gsettings get org.gnome.shell.extensions.blur-my-shell.applications blur-menus)"
gsettings set org.gnome.shell.extensions.simple-pleasures hide-window-titlebars 'never'
gsettings set org.gnome.shell.extensions.simple-pleasures show-window-title 'never'
gsettings set org.gnome.shell.extensions.simple-pleasures show-window-buttons 'never'
A=org.gnome.shell.extensions.blur-my-shell.applications
gsettings set $A blur false
gsettings set $A enable-all false
gsettings set $A blur-menus false
sleep 1
python3 - <<'PY'
import re, pathlib
for ver in ["4.0", "3.0"]:
    p = pathlib.Path.home() / f".config/gtk-{ver}/gtk.css"
    if not p.exists():
        print(f"gtk-{ver}: already gone"); continue
    css = p.read_text()
    css = re.sub(r"/\* SIMPLE-PLEASURES window-decorations \*/.*?/\* END SIMPLE-PLEASURES window-decorations \*/\n?", "", css, flags=re.S)
    css = re.sub(r"/\* HYPR-CHOOSER hide-all-headerbars BEGIN \*/.*?/\* HYPR-CHOOSER hide-all-headerbars END \*/\n?", "", css, flags=re.S)
    css = re.sub(r"/\* BLUR-MY-SHELL.*?\*/.*?/\* END BLUR-MY-SHELL.*?\*/\n?", "", css, flags=re.S)
    if css.strip():
        p.write_text(css.rstrip() + "\n"); print(f"gtk-{ver}: stripped, {len(css)} chars remain")
    else:
        p.unlink(); print(f"gtk-{ver}: stripped and deleted")
PY
echo "after: SP hide=$(gsettings get org.gnome.shell.extensions.simple-pleasures hide-window-titlebars) | BM apps blur=$(gsettings get $A blur) enable-all=$(gsettings get $A enable-all) blur-menus=$(gsettings get $A blur-menus)"
echo "gtk css files: $(ls ~/.config/gtk-3.0/gtk.css ~/.config/gtk-4.0/gtk.css 2>&1 | tr '\n' ' ')"
echo "grep headerbar in gtk css: $(grep -l headerbar ~/.config/gtk-3.0/gtk.css ~/.config/gtk-4.0/gtk.css 2>/dev/null || echo none)"
