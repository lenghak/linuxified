# Extensions, packages, themes record

Ubuntu 26.04.1 LTS · GNOME Shell 50.1 · Wayland · recorded **2026-12-22**

## GNOME Shell extensions

| Extension | Version | State | Role in current setup |
|---|---|---|---|
| Blur my Shell (`blur-my-shell@aunetx`) | 80 | Active | Liquid Glass blur for panel, dock, overview, app folders, lockscreen, screenshot; `pipeline_default` for popups/menus. **Applications blur disabled** (`applications.blur=false`) — kept windows opaque after Chromium/Helium hover glitch at 150% fractional scaling. See `configs/blur_my_shell/dconf.txt` |
| Dash to Dock (`dash-to-dock@micxgx.gmail.com`) | 111 | Active | Bottom dock, icon size 36, fixed navy background `#14172e` @ 0.35, DOTS indicator, click cycles windows, `<Super>q` shortcut |
| Just Perfection (`just-perfection-desktop@just-perfection`) | 38 | Active | Panel size 42, padding 17, panel icon size 16, overview captions off, window menu on, animation 1 |
| Hide Top Bar (`hidetopbar@mathieu.bidon.ca`) | local build | Active | Intellihide + mouse-edge reveal, show in overview; active-window mode off |
| Simple Pleasures (`simplepleasures@somepaulo.github.io`) | 1.2.0 (6) | Active | Hide window titlebars `always`, panel title `never`, panel window buttons `always` (left, Yaru), appmenu hidden, no panel/screen corners, hot edge off |
| Media Controls (`mediacontrols@GitPowerInc.github.com`) | 2.4.10 (5) | Active | Now-playing controls in the panel center |
| Undecorate Window (`undecorate@sun.wxg@gmail.com`) | 15 | Active | Adds Undecorate/Decorate to the Alt+Space window menu (X11 motif hints) |
| User Themes (`user-theme@gnome-shell-extensions.gcampax.github.com`) | apt `gnome-shell-extension-user-theme` | Active | Loads `Orchis-Orange-Dark-Compact` shell theme |
| AppIndicator Support (`appindicatorsupport@rgcjonas.gmail.com`) | 66 | Active | Tray icons support |
| Rounded Window Corners Reborn (`rounded-window-corners@fxgn`) | 25 | Installed, **disabled** (in `disabled-extensions`) | Not used; no rounded-corner window effect |
| `GPaste@gnome-shell-extensions.gnome.org` | — | Removed from `enabled-extensions` 2026-12-23 | Was a stale entry leftover from earlier clipboard setup; extension/`gpaste-2` package not installed |
| Ubuntu system extensions (`ding`, `ubuntu-dock`, `ubuntu-appindicators`, `tiling-assistant`, `web-search-provider`, `snapd-*`) | system | Disabled list | Kept off in favour of the user extensions above |

## System packages added

| Package | Version | Purpose |
|---|---|---|
| `winc` | 0.3.1030 | Desktop code editor (config in `../shared/winc/config.json`) |
| `starship` | 1.22.1-9ubuntu1 | Prompt (config in `../shared/starship.toml`) |
| `ptyxis` | 50.1-1ubuntu2 | Terminal |
| `bash-completion` | 1:2.16.0-8build1 | Programs/completion for Bash |
| `gh` | — | GitHub CLI used for this repo |
| `ble.sh` | 0.4.0-nightly+1529427 | Installed locally (nightly tarball) to `~/.local/share/blesh/`, not an apt package |
| `rscode` | — | Installed and removed 2026-12-22; not part of current setup |
| `ruststudio` | — | Removed; package not installed, user files cleaned |

## Themes

| Component | Choice | Install |
|---|---|---|
| Shell/GTK theme | `Orchis-Orange-Dark-Compact` | `Orchis-theme` clone (ignored `tools/`): `./install.sh -t orange -c dark -s compact --round 6 --tweaks compact submenu dock` |
| Icon theme | `Colloid-Orange` (active) | Colloid: `./install.sh -t orange` |
| Extra icon themes installed | `Colloid-Orange-Dark`, `Colloid-Orange-Light`, `Tela-circle-orange*`, `Reversal`, `Reversal-dark`, `Espresso`, `Espresso-dark`, `LucideHybrid` (metadata in `icons/lucidehybrid/index.theme`, inherits Espresso → Colloid-Orange-Dark → hicolor) | Various user-local installs in `~/.local/share/icons` |
| Cursor | `Bibata-Modern-Ice`, size 24 | preinstalled in `/usr/share/icons` |
| UI font | `JetBrainsMono Nerd Font Medium 11` | user-local `~/.local/share/fonts` |
| Document font | `GoogleSansCode Nerd Font Medium 11` | user-local |
| Monospace font | `GoogleSansCode Nerd Font Semi-Bold 11` | user-local |
| Text scaling | 1.15 | `org.gnome.desktop.interface text-scaling-factor` |

## Other local configs

- GTK CSS user blocks (`USER hide-window-title` + Simple Pleasures window decorations) in `configs/gtk/3.0/gtk.css`, `configs/gtk/4.0/gtk.css`.
- Ptyxis palette `Sunset` + profile opacity 0.70 + font `GoogleSansCode Nerd Font 11` (`configs/ptyxis/dconf.txt`, `configs/ptyxis/Sunset.palette`).
- Shell: ble.sh, Starship, mise, bash-completion (see `../shared/README.md`).
- OpenCode frameless asar patch: `patch/linux_frame.py` + `README.md` (tested OpenCode 2.5.1).

## Reinstall notes

- EGO extensions: install from extensions.gnome.org / Extension Manager; Hide Top Bar and Simple Pleasures were installed user-locally from source zips.
- Restore local settings on this machine: `cd ubuntu/ansible && ansible-playbook --check --diff site.yml` (preview), then `ansible-playbook site.yml` (backs up overwritten files; loads `configs/blur_my_shell/dconf.txt` + `configs/ptyxis/dconf.txt`; see `ansible/README.md`).
- Historical setup steps: `apply/settings.sh` and `apply/history/v2.sh` … `apply/history/v21.sh` (mapping in `apply/README.md`; scripts are kept as history, not guaranteed idempotent).
