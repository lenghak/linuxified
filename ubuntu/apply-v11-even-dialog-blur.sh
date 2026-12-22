#!/usr/bin/env bash
# V11: uneven blur on legacy modal dialogs (logout etc).
# Cause: DialogBackdrops uses the POPUP pipeline for its backdrop actor; pipeline_liquid_glass
# effects (refraction/luminosity/noise) render patchy on a full-dialog backdrop.
# Fix: popup component (menus + dialogs) -> pipeline_default (even Dual-Kawase frost),
#      pipeline-auto-mode off. Panel/dock/overview keep pipeline_liquid_glass.
set -u
P=org.gnome.shell.extensions.blur-my-shell.popup
gsettings set $P pipeline 'pipeline_default'
gsettings set $P pipeline-auto-mode false
echo "popup pipeline: $(gsettings get $P pipeline) auto=$(gsettings get $P pipeline-auto-mode)"
echo "panel pipeline (kept): $(gsettings get org.gnome.shell.extensions.blur-my-shell.panel pipeline)"
echo "dock pipeline (kept): $(gsettings get org.gnome.shell.extensions.blur-my-shell.dash-to-dock pipeline)"
echo "overview pipeline (kept): $(gsettings get org.gnome.shell.extensions.blur-my-shell.overview pipeline)"
