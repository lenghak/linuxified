#!/usr/bin/env bash
# V7: fix logout/modal dialog (monospace font + opaque bg hiding blur) + terminal styling
#  Dialog root causes: interface font was GoogleSansCode (monospace) -> shell dialogs inherited it;
#  Orchis .modal-dialog background #2C2C2C opaque -> Blur-my-Shell blur actor behind it invisible.
#  Terminal: Ptyxis custom Sunset palette + opacity 0.86 + Blur-my-Shell app blur (liquid glass),
#  GoogleSansCode Nerd Mono font, Starship orange prompt (bashrc guarded append, backup made).
set -u
UUID=b691e0f59e8ff3aec1a124a96b19f248

echo "== 1. UI font: Ubuntu sans (monospace/coding font unchanged) =="
gsettings set org.gnome.desktop.interface font-name 'Ubuntu 11'
gsettings set org.gnome.desktop.interface document-font-name 'Ubuntu 11'
echo "font: $(gsettings get org.gnome.desktop.interface font-name) | mono: $(gsettings get org.gnome.desktop.interface monospace-font-name)"

echo "== 2. modal-dialog: translucent navy so BM shell blur shows + sans font + orange edge =="
python3 - <<'PY'
import re, pathlib
p = pathlib.Path.home() / ".themes/Orchis-Orange-Dark-Compact/gnome-shell/gnome-shell.css"
css = p.read_text()
css = re.sub(r"/\* HYPR-CHOOSER-V3 BEGIN \*/.*?/\* HYPR-CHOOSER-V3 END \*/\n?", "", css, flags=re.S)
block = """/* HYPR-CHOOSER-V3 BEGIN */
.modal-dialog { background-color: rgba(16, 18, 36, 0.55) !important; border: 1px solid rgba(252, 134, 84, 0.35) !important; border-radius: 12px !important; font-family: Ubuntu, Cantarell, sans-serif !important; }
.message-dialog-content .message-dialog-title { font-family: Ubuntu, Cantarell, sans-serif !important; }
.message-dialog-content .message-dialog-description { font-family: Ubuntu, Cantareld, sans-serif !important; }
/* HYPR-CHOOSER-V3 END */
""".replace("Cantareld", "Cantarell")
p.write_text(css.rstrip() + "\n" + block)
print("patched modal-dialog in", p)
PY

echo "== 3. Ptyxis Sunset palette file =="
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
echo "wrote Sunset.palette"

echo "== 4. Ptyxis profile: sunset palette, opacity 0.86, coding font =="
dconf write /org/gnome/Ptyxis/Profile/$UUID/palette "'sunset'"
dconf write /org/gnome/Ptyxis/Profile/$UUID/opacity "0.86"
dconf write /org/gnome/Ptyxis/Profile/$UUID/bold-is-bright "true"
dconf write /org/gnome/Ptyxis/Profile/$UUID/label "'Sunset'"
gsettings set org.gnome.Ptyxis use-system-font false
gsettings set org.gnome.Ptyxis font-name 'GoogleSansCode Nerd Font Mono 11'
echo "palette: $(dconf read /org/gnome/Ptyxis/Profile/$UUID/palette) opacity: $(dconf read /org/gnome/Ptyxis/Profile/$UUID/opacity) font: $(gsettings get org.gnome.Ptyxis font-name)"

echo "== 5. Blur-my-Shell: glass-ify Ptyxis windows (whitelist only) =="
A=org.gnome.shell.extensions.blur-my-shell.applications
gsettings set $A blur true
gsettings set $A enable-all false
gsettings set $A whitelist "['org.gnome.Ptyxis', 'ptyxis', 'dev.ptyxis.Ptyxis']"
gsettings set $A pipeline 'pipeline_liquid_glass'
gsettings set $A corner-radius 6
echo "apps blur: $(gsettings get $A blur) whitelist: $(gsettings get $A whitelist) pipeline: $(gsettings get $A pipeline)"

echo "== 6. Starship prompt (sunset orange), bashrc guarded append =="
mkdir -p ~/.config
cat > ~/.config/starship.toml <<'TOML'
add_newline = false
format = "$directory$git_branch $character"

[directory]
style = "bold #FC8654"
truncation_length = 3
truncate_to_repo = false

[git_branch]
style = "bold #FCC149"
prefix = " ("
suffix = ")"

[character]
success_symbol = "[❯](bold #FC8654)"
error_symbol = "[❯](bold #F7768E)"
TOML
cp -n ~/.bashrc /home/lenghak/Desktop/hyprland-chooser/backup/bashrc.before-starship 2>/dev/null || true
if ! grep -q "hypr-chooser starship" ~/.bashrc; then
  cat >> ~/.bashrc <<'RC'

# >>> hypr-chooser starship >>>
if command -v starship >/dev/null 2>&1; then eval "$(starship init bash)"; fi
# <<< hypr-chooser starship <<<
RC
  echo "starship init appended to ~/.bashrc"
else
  echo "starship init already in ~/.bashrc"
fi
echo "starship: $(starship --version | head -n1)"
echo "== DONE v7 =="
