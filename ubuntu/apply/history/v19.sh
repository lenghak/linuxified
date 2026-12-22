#!/usr/bin/env bash
# V19: match user reference screenshot (minimal thin topbar, deep glass terminals, center clock widget)
#  - Just Perfection panel-size 26px + tighter padding/icons (extension option, no custom CSS)
#  - Ptyxis opacity 0.86 -> 0.78 (deeper transparent glass like reference editor/terminal windows)
#  - Conky centered clock/weather widget (config + autostart)
set -u
J=org.gnome.shell.extensions.just-perfection
gsettings set $J panel-size 26 || true
gsettings set $J panel-button-padding-size 6 || true
gsettings set $J panel-indicator-padding-size 6 || true
gsettings set $J panel-icon-size 16 || true
echo "JP panel: size=$(gsettings get $J panel-size) btnpad=$(gsettings get $J panel-button-padding-size) indpad=$(gsettings get $J panel-indicator-padding-size) iconsize=$(gsettings get $J panel-icon-size 2>/dev/null)"
dconf write /org/gnome/Ptyxis/Profile/b691e0f59e8ff3aec1a124a96b19f248/opacity "0.78"
echo "ptyxis opacity: $(dconf read /org/gnome/Ptyxis/Profile/b691e0f59e8ff3aec1a124a96b19f248/opacity)"

mkdir -p ~/.config/conky
cat > ~/.config/conky/conky.conf <<'CONF'
conky.config = {
    alignment = 'top_middle',
    gap_x = 0,
    gap_y = 130,
    minimum_width = 460,
    maximum_width = 460,
    own_window = true,
    own_window_type = 'desktop',
    own_window_transparent = true,
    own_window_hints = 'undecorated,below,sticky,skip_taskbar,skip_pager',
    double_buffer = true,
    update_interval = 1.0,
    cpu_avg_samples = 2,
    net_avg_samples = 2,
    override_utf8_locale = true,
    use_xft = true,
    font = 'Ubuntu Light:size=64',
    default_color = '#F5F0E8',
    color0 = '#F5F0E8',
};
conky.text = [[
${alignc}${color0}${time %H}${voffset 6}${font Ubuntu Light:size=56}${time %M}${font}
${voffset 4}${alignc}${font Ubuntu:size=11}${color0}${execi 3600 date +"%d  %b-%a" | tr 'a-z' 'A-Z'}
${voffset 2}${alignc}${font Ubuntu:size=11}${execi 3600 curl -sf 'wttr.in?format=%C+%t' | tr 'a-z' 'A-Z'}
]];
CONF
mkdir -p ~/.config/autostart
cat > ~/.config/autostart/conky.desktop <<'DESK'
[Desktop Entry]
Type=Application
Name=Conky Clock Widget
Exec=conky -c /home/lenghak/.config/conky/conky.conf -d
X-GNOME-Autostart-enabled=true
DESK
echo "conky config + autostart written"
