# Ubuntu 26.04 — current state snapshot

Recorded **2026-12-22** on `lenghak`'s desktop. This is the source of truth for the current machine state; `ansible/` is the declarative apply path (verified idempotent 2026-12-23, which also refreshed the blur-my-shell schema copy and removed the stale GPaste UUID from `enabled-extensions`), and the scripts under `apply/` (`apply/settings.sh`, `apply/history/v*.sh`) are historical logs of how the setup evolved.

## System

| Item | Value |
|---|---|
| OS | Ubuntu 26.04.1 LTS (Resolute Raccoon) |
| Kernel | `7.0.0-48-generic` |
| Session | Wayland (GNOME), single monitor HDMI-1 `AOC Q27G3G8R3` 3840×2160 @ 150% scale |
| GNOME Shell | 50.1 |
| Text scaling factor | 1.15 |
| Shell | Bash 5.3.9 |
| Terminal | Ptyxis 50.1 (package `ptyxis 50.1-1ubuntu2`) |
| Editor | Winc `0.3.1030` (package `winc`) |
| Starship | `1.22.1` (package `starship 1.22.1-9ubuntu1`) |

## Look & feel

| Setting | Value |
|---|---|
| GTK / Shell theme | `Orchis-Orange-Dark-Compact` (user-theme extension) |
| Icon theme | `Colloid-Orange` (installed also: `Colloid-Orange-Dark/Light`, `LucideHybrid` with `index.theme` in repo, `Espresso`, `Espresso-dark`, `Tela-circle-orange*`, `Reversal*`) |
| Cursor | `Bibata-Modern-Ice`, size 24 |
| Accent color | `orange` |
| Color scheme | `default` (GTK theme is dark) |
| UI font | `JetBrainsMono Nerd Font Medium 11` |
| Document font | `GoogleSansCode Nerd Font Medium 11` |
| Monospace font | `GoogleSansCode Nerd Font Semi-Bold 11` |
| Window button layout | `appmenu:close` (Simple Pleasures puts buttons in the panel: Yaru theme, left placement, always visible) |
| Alt+Space | `activate-window-menu` (window menu) |
| Mutter experimental | `scale-monitor-framebuffer`, `xwayland-native-scaling`; dynamic workspaces on, edge tiling on |

### GTK CSS

`~/.config/gtk-3.0/gtk.css` and `gtk-4.0/gtk.css` contain the Simple Pleasures `window-decorations` block (hides headerbar window buttons) plus our `USER hide-window-title` rules (transparent headerbar titles). Exact copies in `configs/gtk/3.0/gtk.css` and `configs/gtk/4.0/gtk.css`.

## Extensions (current)

Enabled list (`org.gnome.shell enabled-extensions`):

```text
blur-my-shell@aunetx
just-perfection-desktop@just-perfection
dash-to-dock@micxgx.gmail.com
hidetopbar@mathieu.bidon.ca
simplepleasures@somepaulo.github.io
mediacontrols@GitPowerInc.github.com
undecorate@sun.wxg@gmail.com
user-theme@gnome-shell-extensions.gcampax.github.com
appindicatorsupport@rgcjonas.gmail.com
```

(`GPaste@gnome-shell-extensions.gnome.org` was a stale entry recorded in the 2026-12-22 snapshot; the 2026-12-23 Ansible apply removed it.)

Disabled list: `snapd-prompting@canonical.com`, `snapd-search-provider@canonical.com`, `ubuntu-dock@ubuntu.com`, `tiling-assistant@ubuntu.com`, `web-search-provider@ubuntu.com`, `ubuntu-appindicators@ubuntu.com`, `ding@rastersoft.com`, `rounded-window-corners@fxgn`.

Key component settings:

- **Blur my Shell 80** — `panel`, `dash-to-dock`, `overview`, `popup`, `appfolder`, `lockscreen`, `screenshot` blur ON. **Applications blur OFF** (`applications.blur=false`) — disabled after Helium/Chromium Wayland 150% scaling showed the blurred wallpaper through the window on link hover; all app windows stay opaque now. Panel/dock/appfolder/screenshot use `pipeline_liquid_glass`; popup uses `pipeline_default` (dialogs blur on, menus on). Full dump: `configs/blur_my_shell/dconf.txt`.
- **Dash to Dock 111** — bottom, non-extended, icon size 36, fixed transparency, custom background `#14172e` @ 0.35, running indicator `DOTS`, no autohide/intellihide, click action `cycle-windows`, `<Super>q` shortcut.
- **Just Perfection 38** — panel size 42, button/indicator padding 17, panel icon size 16, `window-preview-caption=false`, `window-menu=true`, animation 1, startup-status 1.
- **Hide Top Bar** (local build) — intellihide on, `enable-active-window=false`, mouse-sensitive edge reveal on, show in overview.
- **Simple Pleasures 1.2.0 (6)** — `hide-window-titlebars=always`, `show-window-title=never`, `show-window-buttons=always`, buttons placement `left`, theme `yaru`, `hide-app-menu-icon=true`, `enable-titlebar-actions=false`, panel/screen corners off, hot edge off.
- **Media Controls** — `mediacontrols@GitPowerInc.github.com` 2.4.10 (5), active.
- **Undecorate** — 15, active (Undecorate/Decorate in Alt+Space menu; X11 motif hints).
- **AppIndicator Support** — 66, active.
- **User Themes** — apt package `gnome-shell-extension-user-theme`, active.
- **Rounded Window Corners Reborn** — 25, installed but disabled.
- Resource Monitor / Clipboard Indicator — no longer installed/present.

See [`EXTENSIONS.md`](EXTENSIONS.md) for the extended table and package list.

## Shell / prompt

- **ble.sh** `0.4.0-nightly+1529427` installed at `~/.local/share/blesh/`; loaded from `~/.bashrc` with `--attach=none` near top and `ble-attach` at the end (works with Starship + mise; verified in plain bash and Winc's `winc.bash` rcfile).
- `~/.blerc`: inline autosuggest on (`complete_auto_complete=1`, delay 80 ms), auto completion menu after 350 ms, Tab menu complete + filter on, menu style `align-nowrap`.
- `~/.inputrc`: `set completion-ignore-case on`.
- **Starship** config at `~/.config/starship.toml` (copy in `../shared/starship.toml`): gruvbox_dark palette, orange powerline, full path (`truncation_length=0`), `Documents` has no icon, Downloads `` (oct-download), Music `󰝚` (md-music), Pictures `` (oct-image), Developer `` (oct-code), original OS/language pictograms, time hourglass `` (oct-hourglass), prompt `` (fa-usd), Vim `` (oct-arrow_left), Conda default `🅒`.
- Copy of current `~/.bashrc` in `../shared/shell/bashrc` (includes `mise activate bash`, `bash-completion`, Starship, ble.sh).

## Terminal (Ptyxis)

- Global font: `GoogleSansCode Nerd Font 11` (`use-system-font=false`).
- Profile UUID `b691e0f59e8ff3aec1a124a96b19f248`: `opacity=0.70`, `palette='sunset'`, `bold-is-bright=true`, `bold-is-just-bright=true`; profile override entry `[Profiles/...] palette='Vs Code'` remains in dconf.
- Custom palette file `~/.local/share/ptyxis/palettes/Sunset.palette` (Tokyo-night-ish navy background `#0A0C25`, orange cursor `#FC8654`); copy in `configs/ptyxis/Sunset.palette`.
- Full dump: `configs/ptyxis/dconf.txt`.

## Winc editor

Config snapshot: `../shared/winc/config.json`.

- Editor font `GoogleSansCode Nerd Font Mono` 14, weight 600; `outlinePosition=sidebar`; `extensionLanguages.lock=json`
- UI font `JetBrainsMono Nerd Font` 14, zoom 125, weight 600
- Terminal enabled: `JetBrainsMono Nerd Font` 13, weight 800
- Theme `auto`, `lightTheme=paper`, `darkTheme=veil-umber`, `appIcon=white-orange`
- Format on save + fix on save; TOML formatter `bunx oxfmt --stdin-filepath {file}`; LSP enabled + autoStart
- Plugins active: 40 language/tool plugins (bazel, bun, c-cpp, cmake, dart, deno, docker, dotnet, elixir, erlang, fortran, github, gitlab, go, gradle, haskell, java, javascript, julia, kotlin, kubernetes, latex, lua, make, markdown-export, maven, meson, mpi, nim, ocaml, perl, php, python, r, ruby, rust, scala, shell, swift, terraform, zig)
- Keyboard: vscode keymap, quit `ctrl+shift+q`
- Winc's Bash integration files live in `~/.config/winc/shell/` (generated by Winc; `winc.bash` sources `~/.bashrc`).

## Files, MIME, removed apps

- Default browser/web handler: Helium (`helium.desktop`); `x-scheme-handler/opencode` → `ai.opencode.desktop.desktop`. Snapshot: `configs/mimeapps.list`.
- Ruststudio removed: user files deleted (`~/.config/Ruststudio`, `~/.cache/ruststudio`, `~/.local/bin/ruststudio-x11`, user desktop file, MIME entries); package not installed (`dpkg -l ruststudio` empty).
- `rscode` was installed then removed on 2026-12-22; not part of the current setup.
- OpenCode frameless patch: see `README.md` and `patch/linux_frame.py`.

## Fonts (installed locally, not in git)

`~/.local/share/fonts/` is ~660 MB: GoogleSansCode Nerd Font (Mono/Propo, all weights), GoogleSans, JetBrainsMono Nerd Font (96 files incl. NL/Propo), UbuntuNerdFont, UbuntuSansNerdFont, UbuntuSansMonoNerdFont, RecMono* Nerd Fonts (Casual/Duotone/Linear/SmCasual), Inter, IBM Plex Sans, Host Grotesk.

## Snapshots in `configs/`

| File | Source |
|---|---|
| `blur_my_shell/dconf.txt` | `dconf dump /org/gnome/shell/extensions/blur-my-shell/` |
| `ptyxis/dconf.txt` | `dconf dump /org/gnome/Ptyxis/` |
| `gsettings.txt` | `gsettings list-recursively` for interface, wm, mutter, shell, and extension schemas |
| `gtk/3.0/gtk.css`, `gtk/4.0/gtk.css` | `~/.config/gtk-{3,4}.0/gtk.css` |
| `ptyxis/Sunset.palette` | `~/.local/share/ptyxis/palettes/Sunset.palette` |
| `mimeapps.list` | `~/.config/mimeapps.list` |
