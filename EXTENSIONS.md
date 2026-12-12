# Extensions & packages record

Ubuntu 26.04 · GNOME Shell 50.1 · recorded 2026-12-12

## GNOME Shell extensions (user-local installs)

| Extension | Version | Status | Role in this setup |
|---|---|---|---|
| Blur-my-Shell (`blur-my-shell@aunetx`) | v78 | Active | Liquid Glass on panel/dock/overview (see `apply-v16-*.sh` for the dialog fix: popup `override-background=false`, `pipeline_default` for popups incl. dialogs; app blur whitelist = Ptyxis only) |
| Dash-to-Dock (`dash-to-dock@micxgx.gmail.com`) | v111 | Active | Bottom floating dock, 32px icons, translucent navy (`background-opacity 0.35`) |
| Just Perfection (`just-perfection-desktop@just-perfection`) | v38 | Active | Panel 26px tight padding, window-maximized-on-create, overview window captions off |
| Rounded Window Corners Reborn (`rounded-window-corners@fxgn`) | v25 | **Disabled/removed from enabled list** (2026-12-12, user request: no more rounded corners) | Files remain on disk but inactive; windows use theme-native corners. Re-enable: `gnome-extensions enable rounded-window-corners@fxgn` |
| Hide Top Bar (`hidetopbar@mathieu.bidon.ca`) | local build | Active | Panel autohide: intellihide + active-window + mouse-edge reveal. Source: gitlab.com/tuxor1337/hidetopbar (no EGO package needed — built zipped manually, see apply history) |
| Simple Pleasures (`simplepleasures@somepaulo.github.io`) | v1.2.0 | Active | `hide-window-titlebars=always`, window buttons in panel (`yaru` theme, always), panel title `never`, app-menu button off |
| Revived Media Controls (`mediacontrols@GitPowerInc.github.com`) | v5 | Active | Now-playing controls in panel center (only while playing) |
| User Themes (`user-theme@gnome-shell-extensions.gcampax.github.com`) | 50.0-1 (apt) | Active | Loads Orchis shell theme. Installed user-locally from the `.deb` during an apt lock; on a fresh machine just `sudo apt install gnome-shell-extension-user-theme` |
| Undecorate Window (`undecorate@sun.wxg@gmail.com`) | v15 | Installed, in enabled list — activates at next login | Adds Undecorate/Decorate to Alt+Space window menu (X11 `_MOTIF_WM_HINTS` mechanism) |
| Resource Monitor (`Resource_Monitor@Ory0n`) | v28 | **Removed from disk** (deleted via Extension Manager during setup) | Was CPU/RAM/net in panel. Reinstall: Extension Manager search "Resource Monitor", or EGO zip pattern in `apply-v10` history |
| Clipboard Indicator (`clipboard-indicator@tudmotu.com`) | v74 | Installed but **disabled** | Replaced by GPaste app (grid, no panel icon) |

## System packages added

| Package | Purpose |
|---|---|
| `gpaste-2` | Clipboard manager app in grid (systemd user service, no panel icon) |
| `starship` | Prompt — config in this repo as `starship.toml` (preset: `tokyo-night`) |
| `gh` | GitHub CLI (this repo) |
| `python3-plyvel` | LevelDB reading (diagnostics) |
| `xvfb xdotool imagemagick wtype ydotool` | UI testing / automation diagnostics |

## Themes

| Component | Choice | Install |
|---|---|---|
| Shell/GTK theme | Orchis-Orange-Dark-Compact | `Orchis-theme` clone in `tools/` (gitignored): `./install.sh -t orange -c dark -s compact --round 6 --tweaks compact submenu dock` |
| Icons | **LucideHybrid** (active): Espresso Lucide symbolic icons layered over Colloid-Orange-Dark (`Inherits=Espresso,Colloid-Orange-Dark,hicolor`, see `icons-lucidehybrid/index.theme`). Shell/panel symbolic icons (volume, battery, network, actions) render in Lucide stroke style from Espresso; app icons + orange folders fall through to Colloid. Espresso's blue generic `folder.svg` was moved aside (`folder.svg.espresso-bak`) so folders stay orange. Pure Colloid-Orange-Dark remains installed as fallback. | Espresso: github.com/primalkz/espresso (`./install.sh`, user-local) · Colloid: `./install.sh -t orange` |
| Cursor | Bibata-Modern-Amber (`/usr/share/icons`, preinstalled) | `gsettings set org.gnome.desktop.interface cursor-theme Bibata-Modern-Amber` |
| UI font | Ubuntu 11 (mono: GoogleSansCode Nerd Font Semi-Bold 11) | preinstalled fonts |
| Terminal | Ptyxis, custom "Sunset" palette (see `apply-v7.sh`), opacity 0.78 | `~/.local/share/ptyxis/palettes/Sunset.palette` |

## Reinstall notes

- EGO extensions: install from https://extensions.gnome.org (search by name) or Extension Manager app.
- Hide Top Bar / Simple Pleasures were installed user-locally (source zip / GitLab clone) — see `apply-settings.sh` era notes in git history (`git log`).
- Full machine state before customisation: `backup/dconf-before-apply.txt` (gitignored, local only).
