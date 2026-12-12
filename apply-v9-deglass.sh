#!/usr/bin/env bash
# V9: remove glass look entirely (user request)
#  - Blur-my-Shell: blur OFF on panel/dash/overview/appfolder/lockscreen/popup/screenshot/applications, pipelines -> pipeline_default
#  - Orchis theme: strip HYPR-CHOOSER-V2 (95% transparent panel/dash) + V3 (translucent modal-dialog) blocks; add solid panel
#  - Dash-to-Dock: background-opacity back to 0.8 (solid navy dock, custom bg #14172e kept)
#  - Ptyxis: opacity back to 1.0 (solid terminal; Sunset palette + Starship kept - not glass)
set -u
for s in panel dash-to-dock overview appfolder lockscreen popup screenshot applications; do
  gsettings set org.gnome.shell.extensions.blur-my-shell.$s blur false || true
  gsettings set org.gnome.shell.extensions.blur-my-shell.$s pipeline 'pipeline_default' || true
done
gsettings set org.gnome.shell.extensions.dash-to-dock background-opacity 0.8
python3 - <<'PY'
import re, pathlib
p = pathlib.Path.home() / ".themes/Orchis-Orange-Dark-Compact/gnome-shell/gnome-shell.css"
css = p.read_text()
css = re.sub(r"/\* HYPR-CHOOSER-V2 BEGIN \*/.*?/\* HYPR-CHOOSER-V2 END \*/\n?", "", css, flags=re.S)
css = re.sub(r"/\* HYPR-CHOOSER-V3 BEGIN \*/.*?/\* HYPR-CHOOSER-V3 END \*/\n?", "", css, flags=re.S)
css = re.sub(r"/\* HYPR-SOLID BEGIN \*/.*?/\* HYPR-SOLID END \*/\n?", "", css, flags=re.S)
block = """/* HYPR-SOLID BEGIN */
#panel { background-color: #0E1020 !important; }
#panel .panel-corner { -panel-corner-background-color: #0E1020 !important; }
/* HYPR-SOLID END */
"""
p.write_text(css.rstrip() + "\n" + block)
print("theme patches stripped + solid panel added")
PY
dconf write /org/gnome/Ptyxis/Profile/b691e0f59e8ff3aec1a124a96b19f248/opacity "1.0"
echo "== VERIFY =="
for s in panel dash-to-dock overview popup applications; do echo "bm $s blur=$(gsettings get org.gnome.shell.extensions.blur-my-shell.$s blur) pipeline=$(gsettings get org.gnome.shell.extensions.blur-my-shell.$s pipeline)"; done
echo "dock opacity: $(gsettings get org.gnome.shell.extensions.dash-to-dock background-opacity)"
echo "ptyxis opacity: $(dconf read /org/gnome/Ptyxis/Profile/b691e0f59e8ff3aec1a124a96b19f248/opacity)"
echo "theme HYPR blocks left: $(grep -c 'HYPR-CHOOSER' ~/.themes/Orchis-Orange-Dark-Compact/gnome-shell/gnome-shell.css || true) (want 0); solid panel: $(grep -c 'HYPR-SOLID' ~/.themes/Orchis-Orange-Dark-Compact/gnome-shell/gnome-shell.css)"
