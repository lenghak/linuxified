#!/usr/bin/env bash
# V8 REVERT title-bar customization (code removed manually, not via extension toggles):
#  1. Simple Pleasures hide-window-titlebars=never (its disable() removes its own gtk.css block + restores X11 hints)
#  2. Manually strip HYPR-CHOOSER blocks from ~/.config/gtk-3.0/gtk.css and gtk-4.0/gtk.css
#  3. Delete gtk.css files if nothing else remains in them
set -u
mkdir -p /home/lenghak/Desktop/hyprland-chooser/backup
cp -f ~/.config/gtk-4.0/gtk.css /home/lenghak/Desktop/hyprland-chooser/backup/gtk-4.0.before-titlebar-revert.css 2>/dev/null || true
cp -f ~/.config/gtk-3.0/gtk.css /home/lenghak/Desktop/hyprland-chooser/backup/gtk-3.0.before-titlebar-revert.css 2>/dev/null || true
gsettings set org.gnome.shell.extensions.simple-pleasures hide-window-titlebars 'never'
sleep 1
python3 - <<'PY'
import re, pathlib
for ver in ["4.0", "3.0"]:
    p = pathlib.Path.home() / f".config/gtk-{ver}/gtk.css"
    if not p.exists():
        print(f"gtk-{ver}: no file"); continue
    css = p.read_text()
    css = re.sub(r"/\* HYPR-CHOOSER hide-all-headerbars BEGIN \*/.*?/\* HYPR-CHOOSER hide-all-headerbars END \*/\n?", "", css, flags=re.S)
    css = re.sub(r"/\* SIMPLE-PLEASURES window-decorations \*/.*?/\* END SIMPLE-PLEASURES window-decorations \*/\n?", "", css, flags=re.S)
    if css.strip():
        p.write_text(css.rstrip() + "\n"); print(f"gtk-{ver}: stripped, remaining {len(css)} chars")
    else:
        p.unlink(); print(f"gtk-{ver}: stripped and deleted (was only titlebar hacks)")
PY
echo "SP hide-window-titlebars: $(gsettings get org.gnome.shell.extensions.simple-pleasures hide-window-titlebars)"
echo "grep check (want no matches):"; grep -rn "HYPR-CHOOSER\|SIMPLE-PLEASURES\|headerbar" ~/.config/gtk-3.0/gtk.css ~/.config/gtk-4.0/gtk.css 2>/dev/null || echo "  clean - no files/matches"
ls -la ~/.config/gtk-3.0/gtk.css ~/.config/gtk-4.0/gtk.css 2>&1 | head -n 4
