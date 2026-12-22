#!/usr/bin/env bash
# V13: dialogs back to original/stock. User: "make the dialog ... back to its original way"
#  - Theme: remove .modal-dialog translucent patch (V10 block keeps ONLY dash token lines)
#           -> Orchis stock opaque #2C2C2C dialog returns, uniform text background
#  - Blur-my-Shell popup: blur-dialogs=false, blur-behind-dialogs=false (already off, reaffirmed)
#           -> no BM blur actors on dialogs at all; menus keep pipeline_default frost
#  - Panel/dock Liquid Glass untouched. GTK apps untouched (headerbars restored in v8).
set -u
python3 - <<'PY'
import re, pathlib
p = pathlib.Path.home() / ".themes/Orchis-Orange-Dark-Compact/gnome-shell/gnome-shell.css"
css = p.read_text()
css = re.sub(r"\.modal-dialog \{ background-color: rgba\(16, 18, 36, 0\.55\)[^\n]*\n", "", css)
css = re.sub(r"\.message-dialog-content \.message-dialog-title \{ font-family: Ubuntu[^\n]*\n", "", css)
css = re.sub(r"\.message-dialog-content \.message-dialog-description \{ font-family: Ubuntu[^\n]*\n", "", css)
# drop the now-empty modal lines if present in other forms
css = re.sub(r"^.*\.modal-dialog \{ background-color: rgba\(16, 18, 36.*\n", "", css, flags=re.M)
p.write_text(css)
print("modal-dialog patch lines removed:", "rgba(16, 18, 36, 0.55)" not in p.read_text())
PY
P=org.gnome.shell.extensions.blur-my-shell.popup
gsettings set $P blur-dialogs false
gsettings set $P blur-behind-dialogs false
gsettings set $P pipeline 'pipeline_default'
echo "blur-dialogs: $(gsettings get $P blur-dialogs) (want false)"
echo "blur-behind-dialogs: $(gsettings get $P blur-behind-dialogs) (want false)"
echo "popup pipeline: $(gsettings get $P pipeline)"
echo "theme modal patch present: $(grep -c 'rgba(16, 18, 36, 0.55)' ~/.themes/Orchis-Orange-Dark-Compact/gnome-shell/gnome-shell.css || true) (want 0)"
echo "dash token kept: $(grep -c 'HYPR-V10 BEGIN' ~/.themes/Orchis-Orange-Dark-Compact/gnome-shell/gnome-shell.css)"
