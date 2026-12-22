#!/usr/bin/env bash
# V21: Ubuntu should not render window titles anywhere, for all apps.
#  - Simple Pleasures: show-window-title=never (no title in top panel), buttons stay accessible
#  - Just Perfection: window-preview-caption=false (no title captions under overview thumbnails)
#  - GTK headerbar title labels: opacity 0 rule in gtk-3/4 css (re-append if SP rewrite dropped it)
set -u
S=org.gnome.shell.extensions.simple-pleasures
echo "before: SP title=$(gsettings get $S show-window-title) hide=$(gsettings get $S hide-window-titlebars) buttons=$(gsettings get $S show-window-buttons)"
gsettings set $S show-window-title 'never'
gsettings set $S show-window-buttons 'always'
gsettings set $S hide-window-titlebars 'always'
gsettings set org.gnome.shell.extensions.just-perfection window-preview-caption false
sleep 1
/usr/bin/python3 - <<'PY'
import pathlib
for ver, rules in [("4.0", "headerbar label.title, headerbar windowtitle { opacity: 0; }"),
                   ("3.0", "headerbar .title, .titlebar .title { opacity: 0; }")]:
    p = pathlib.Path.home() / f".config/gtk-{ver}/gtk.css"
    css = p.read_text() if p.exists() else ""
    if "USER hide-window-title BEGIN" not in css:
        css += f"/* USER hide-window-title BEGIN */\n{rules}\n/* USER hide-window-title END */\n"
        p.write_text(css); print(f"gtk-{ver}: title rule (re)appended")
    else:
        print(f"gtk-{ver}: title rule already present")
PY
echo "after: SP title=$(gsettings get $S show-window-title) hide=$(gsettings get $S hide-window-titlebars) buttons=$(gsettings get $S show-window-buttons)"
echo "JP overview captions: $(gsettings get org.gnome.shell.extensions.just-perfection window-preview-caption) (want false)"
echo "gtk4 title rule: $(grep -c 'USER hide-window-title' ~/.config/gtk-4.0/gtk.css) gtk3: $(grep -c 'USER hide-window-title' ~/.config/gtk-3.0/gtk.css)"
