#!/usr/bin/env bash
# V12: target the logout-dialog TEXT BACKGROUND patch specifically.
# Two blur layers hit modal dialogs:
#  1. popup SURFACE on the .modal-dialog actor (gated by blur-dialogs) -> the darker
#     rectangular patch behind the title/description text (double layer over backdrop)
#  2. DialogBackdrops backdrop behind the whole dialog (gated by blur-behind-dialogs) -> even frost
# Fix: blur-dialogs=false (kill layer 1 only), blur-behind-dialogs=true (keep layer 2).
# Menus/quick-settings keep popup blur (pipeline_default from v11).
set -u
P=org.gnome.shell.extensions.blur-my-shell.popup
gsettings set $P blur-dialogs false
gsettings set $P blur-behind-dialogs true
echo "blur-dialogs (surface on dialog = text patch): $(gsettings get $P blur-dialogs) (want false)"
echo "blur-behind-dialogs (even backdrop):           $(gsettings get $P blur-behind-dialogs) (want true)"
echo "popup pipeline: $(gsettings get $P pipeline) | popup blur: $(gsettings get $P blur)"
