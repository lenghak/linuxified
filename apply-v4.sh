#!/usr/bin/env bash
# V4 correction: enable-active-window MUST be true.
# With it false, intellihide overlap test (rect.y < panelBottom) never triggers for
# maximized windows sitting below the panel -> panel stays visible as a 95%-transparent
# strip forever (user screenshot). Active-window mode is the designed maximized path:
# focused maximized window -> panel slides away, strut removed, window fills top edge.
gsettings set org.gnome.shell.extensions.hidetopbar enable-active-window true
gsettings set org.gnome.shell.extensions.hidetopbar enable-intellihide true
gsettings set org.gnome.shell.extensions.hidetopbar mouse-sensitive true
echo "active-window: $(gsettings get org.gnome.shell.extensions.hidetopbar enable-active-window)"
echo "intellihide:   $(gsettings get org.gnome.shell.extensions.hidetopbar enable-intellihide)"
echo "mouse-edge:    $(gsettings get org.gnome.shell.extensions.hidetopbar mouse-sensitive)"
