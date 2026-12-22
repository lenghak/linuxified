#!/usr/bin/env bash
# V15: user: "do not use custom things at all! off the blur my shell"
#  - Blur-my-Shell extension DISABLED entirely (live unload + removed from enabled-extensions)
#  - ALL our theme CSS patches stripped from Orchis gnome-shell.css (HYPR-V10/SOLID/V2/V3) -> pure stock Orchis
#  - Ptyxis back to stock: palette 'gnome', opacity 1.0, system font, Sunset.palette deleted, label reset
#  - Dock opacity back to 0.8 solid (no blur behind it anymore)
#  Kept (explicit user choices, not custom code): Orchis theme, Colloid icons, bottom 32px dock,
#  widgets, Starship prompt, Ubuntu UI font, SP titlebar=never.
set -u
echo "== 1. Blur-my-Shell OFF entirely =="
gnome-extensions disable blur-my-shell@aunetx 2>/dev/null || true
python3 - <<'PY'
import subprocess, ast
out = subprocess.check_output(["gsettings","get","org.gnome.shell","enabled-extensions"], text=True)
lst = [x for x in ast.literal_eval(out) if x != "blur-my-shell@aunetx"]
subprocess.run(["gsettings","set","org.gnome.shell","enabled-extensions", str(lst).replace('"',"'")], check=False)
print("enabled-extensions now contains blur-my-shell:", any("blur-my-shell" in x for x in lst))
PY
sleep 1
echo "BM enabled state: $(gnome-extensions show blur-my-shell@aunetx 2>/dev/null | grep -E 'Enabled|State' | tr '\n' ' ')"

echo "== 2. strip ALL HYPR patches from Orchis theme (pure stock) =="
python3 - <<'PY'
import re, pathlib
p = pathlib.Path.home() / ".themes/Orchis-Orange-Dark-Compact/gnome-shell/gnome-shell.css"
css = p.read_text()
for tag in ["HYPR-CHOOSER-V2","HYPR-CHOOSER-V3","HYPR-SOLID","HYPR-V10"]:
    css = re.sub(rf"/\* {tag} BEGIN \*/.*?/\* {tag} END \*/\n?", "", css, flags=re.S)
css = re.sub(r"^.*HYPR-CHOOSER.*\n", "", css, flags=re.M)
p.write_text(css)
print("HYPR markers left:", p.read_text().count("HYPR-"))
PY

echo "== 3. Ptyxis stock =="
U=b691e0f59e8ff3aec1a124a96b19f248
dconf write /org/gnome/Ptyxis/Profile/$U/palette "'gnome'"
dconf write /org/gnome/Ptyxis/Profile/$U/opacity "1.0"
dconf reset /org/gnome/Ptyxis/Profile/$U/label 2>/dev/null || true
gsettings set org.gnome.Ptyxis use-system-font true
rm -f ~/.local/share/ptyxis/palettes/Sunset.palette
echo "palette: $(dconf read /org/gnome/Ptyxis/Profile/$U/palette) opacity: $(dconf read /org/gnome/Ptyxis/Profile/$U/opacity) system-font: $(gsettings get org.gnome.Ptyxis use-system-font) Sunset.palette exists: $(test -f ~/.local/share/ptyxis/palettes/Sunset.palette && echo yes || echo no)"

echo "== 4. dock solid again =="
gsettings set org.gnome.shell.extensions.dash-to-dock background-opacity 0.8
echo "dock opacity: $(gsettings get org.gnome.shell.extensions.dash-to-dock background-opacity)"

echo "== 5. gtk css absent (recheck) =="
ls ~/.config/gtk-3.0/gtk.css ~/.config/gtk-4.0/gtk.css 2>&1 | head -n 2
echo "SP hide: $(gsettings get org.gnome.shell.extensions.simple-pleasures hide-window-titlebars) (want never - writes no CSS)"
