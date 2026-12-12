#!/usr/bin/env bash
# V10: restore Blur-my-Shell (undo v9 deglass) - WITHOUT the extreme 95% transparency:
#  - blur=true + pipeline_liquid_glass on panel/dash/overview/appfolder/lockscreen/popup/screenshot
#  - applications blur=true, whitelist Ptyxis only (as v7)
#  - theme: remove HYPR-SOLID panel; restore dash 16px token + radius12 (no alpha patch);
#           restore translucent modal-dialog (V3) so dialog blur actually shows
#  - dock background-opacity 0.35 (blur visible, dock still readable; was 0.05 extreme / 0.8 solid)
#  - Ptyxis opacity 0.86 (so app blur shows through terminal)
set -u
for s in panel dash-to-dock overview appfolder lockscreen popup screenshot applications; do
  gsettings set org.gnome.shell.extensions.blur-my-shell.$s blur true || true
  gsettings set org.gnome.shell.extensions.blur-my-shell.$s pipeline 'pipeline_liquid_glass' || true
done
gsettings set org.gnome.shell.extensions.blur-my-shell.applications enable-all false
gsettings set org.gnome.shell.extensions.blur-my-shell.applications whitelist "['org.gnome.Ptyxis', 'ptyxis', 'dev.ptyxis.Ptyxis']"
gsettings set org.gnome.shell.extensions.dash-to-dock background-opacity 0.35
dconf write /org/gnome/Ptyxis/Profile/b691e0f59e8ff3aec1a124a96b19f248/opacity "0.86"
python3 - <<'PY'
import re, pathlib
p = pathlib.Path.home() / ".themes/Orchis-Orange-Dark-Compact/gnome-shell/gnome-shell.css"
css = p.read_text()
css = re.sub(r"/\* HYPR-SOLID BEGIN \*/.*?/\* HYPR-SOLID END \*/\n?", "", css, flags=re.S)
css = re.sub(r"/\* HYPR-V10 BEGIN \*/.*?/\* HYPR-V10 END \*/\n?", "", css, flags=re.S)
block = """/* HYPR-V10 BEGIN */
#dash { padding-left: 0 !important; padding-right: 0 !important; margin-bottom: 16px !important; }
#dash .dash-background { border-radius: 12px !important; padding: 8px 16px !important; }
#dash .dash-item-container { margin: 0 4px !important; }
#dash .dash-item-container .show-apps { padding-bottom: 0 !important; }
.modal-dialog { background-color: rgba(16, 18, 36, 0.55) !important; border: 1px solid rgba(252, 134, 84, 0.35) !important; border-radius: 12px !important; font-family: Ubuntu, Cantarell, sans-serif !important; }
.message-dialog-content .message-dialog-title { font-family: Ubuntu, Cantarell, sans-serif !important; }
.message-dialog-content .message-dialog-description { font-family: Ubuntu, Cantarell, sans-serif !important; }
/* HYPR-V10 END */
"""
p.write_text(css.rstrip() + "\n" + block)
print("theme: HYPR-SOLID removed, V10 (dash token + translucent dialog) added")
PY
echo "== VERIFY =="
for s in panel dash-to-dock overview popup applications; do echo "bm $s blur=$(gsettings get org.gnome.shell.extensions.blur-my-shell.$s blur) pipeline=$(gsettings get org.gnome.shell.extensions.blur-my-shell.$s pipeline)"; done
echo "dock opacity: $(gsettings get org.gnome.shell.extensions.dash-to-dock background-opacity)"
echo "ptyxis opacity: $(dconf read /org/gnome/Ptyxis/Profile/b691e0f59e8ff3aec1a124a96b19f248/opacity)"
echo "theme blocks: HYPR-SOLID=$(grep -c 'HYPR-SOLID' ~/.themes/Orchis-Orange-Dark-Compact/gnome-shell/gnome-shell.css || true) HYPR-V10=$(grep -c 'HYPR-V10 BEGIN' ~/.themes/Orchis-Orange-Dark-Compact/gnome-shell/gnome-shell.css)"
