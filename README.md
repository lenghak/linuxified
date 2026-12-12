# OpenCode Desktop on Linux — frameless patch + GNOME Hyprland-style setup

## The problem

On Linux, OpenCode Desktop (Electron) creates its window with the default
native frame (`frame: true`) because the window factory only branches for
macOS (`titleBarStyle: "hidden"`) and Windows (`frame: false` +
`titleBarOverlay`). Result on GNOME/Wayland: a **native GTK titlebar stacked
on top of the app's own custom top bar** — two headers, with the session
title rendered by the native frame. Upstream tracks this as
[anomalyco/opencode#65342](https://github.com/anomalyco/opencode/issues/65342)
(PR #52338 implements the source-level fix).

## The patch

Two same-length byte patches in the main-process bundle inside
`/opt/OpenCode/resources/app.asar` (`win32` → `linux`, 5 chars):

1. Window factory: enable the frameless + `titleBarOverlay` branch on Linux
   (Chromium draws real min/max/close via Window Controls Overlay).
2. Overlay updater guard: same swap, so overlay symbol colors follow the theme.

Verified on OpenCode **2.5.1** / Ubuntu 26.04 / GNOME 50.1: the native frame
is gone, a single custom top bar remains with native window buttons at the
top-right. Combined with the app's vertical-tabs layout
(`appearance.tabLayout = vertical`), there is no title strip at all.

### Apply

```bash
# 1. Quit OpenCode Desktop completely
# 2. Back up (the script also backs up automatically) and patch:
sudo /usr/bin/python3 patch-linux-frame.py
# 3. Relaunch OpenCode
```

The script asserts each needle occurs **exactly once** and aborts otherwise
(update changed the bundle → don't patch blindly), writes the two patches in
place (`r+b`, same length, fsync), then verifies old bytes are gone.

### Rollback

```bash
# app closed:
sudo cp /opt/OpenCode/resources/app.asar.bak-<timestamp> /opt/OpenCode/resources/app.asar
```

### After app updates

Updates ship a fresh `app.asar` and overwrite this patch. Re-run the script
(same command) after updating. If it aborts on needle count, the bundle
changed shape — check upstream #52338 / re-derive the two spots:
`process.platform === "win32"` guarding `frame: false … titleBarOverlay:`
and the `setTitleBarOverlay` updater guard.

## Full desktop setup (this machine)

Hyprland-look GNOME customisation applied via the `apply-v*.sh` scripts in
this repo, in order. Highlights of the final state:

- **Top panel:** Blur-my-Shell Liquid Glass, hides when a maximized app is
  focused (Hide Top Bar, intellihide + active-window, mouse-edge reveal)
- **Dock:** Dash-to-Dock bottom, floating, 32px icons, translucent navy + blur
- **Title bars:** Simple Pleasures hides them everywhere (`always`), window
  buttons relocated to the top panel (Yaru theme); GTK header-bar title
  labels transparent via user CSS blocks in `gtk-3.0`/`gtk-4.0` css
- **Corners:** Rounded Window Corners Reborn, 6px radius
- **Theme:** Orchis Orange Dark Compact (GNOME 50 patched upstream, needs
  `--tweaks submenu dock`), Colloid-Orange-Dark icons, Bibata-Modern-Amber
  cursor, Ubuntu UI font, orange accent — palette sampled from the wallpaper
  (`#FC8654` sunset orange, `#FCC149` gold, `#0A0C25` navy)
- **Widgets in panel:** Resource Monitor (CPU/RAM/net), Media Controls,
  Clipboard via GPaste app in the grid (no panel icon)
- **Terminal:** Ptyxis with custom "Sunset" palette (Tokyo-Night-based,
  orange cursor), 0.78 opacity + app-blur whitelist, GoogleSansCode Nerd
  Font Mono, Starship prompt (orange `❯`)

See `index.html` for the visual chooser used to pick these options, and
`backup/` (gitignored) for pre-change dconf dumps.

## Notes

- The asar patch is machine-local: it modifies the installed app binary.
  Updates overwrite it; the backup it makes sits next to `app.asar`.
- Tested on Ubuntu 26.04.1 LTS, GNOME Shell 50.1, OpenCode Desktop 2.5.1.
