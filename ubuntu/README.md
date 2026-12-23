# Ubuntu 26.04 — GNOME setup + OpenCode frameless patch

Current machine state snapshot (2026-12-22): **[`STATE.md`](STATE.md)** · Extensions/packages: **[`EXTENSIONS.md`](EXTENSIONS.md)**

## OpenCode Desktop on Linux — frameless patch

### The problem

On Linux, OpenCode Desktop (Electron) creates its window with the default
native frame (`frame: true`) because the window factory only branches for
macOS (`titleBarStyle: "hidden"`) and Windows (`frame: false` +
`titleBarOverlay`). Result on GNOME/Wayland: a **native GTK titlebar stacked
on top of the app's own custom top bar** — two headers, with the session
title rendered by the native frame. Upstream tracks this as
[anomalyco/opencode#65342](https://github.com/anomalyco/opencode/issues/65342)
(PR #52338 implements the source-level fix).

### The patch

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
sudo /usr/bin/python3 patch/linux_frame.py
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

## Current desktop setup (Ubuntu 26.04.1 · GNOME 50.1 · Wayland)

Full details and every snapshot file are in [`STATE.md`](STATE.md). Current highlights:

- **Top panel:** 42px, Blur my Shell Liquid Glass; Hide Top Bar intellihide + mouse-edge reveal; Simple Pleasures panel buttons (Yaru, left, always) and no title text; Just Perfection overrides. No window titlebars anywhere (`hide-window-titlebars=always`) + GTK CSS title hide rules.
- **Dock:** Dash to Dock bottom, icon size 36, fixed navy `#14172e` @ 0.35, DOTS, `click-action=cycle-windows`; Blur my Shell Liquid Glass.
- **Theme:** Orchis Orange Dark Compact (shell + GTK), `Colloid-Orange` icons (extra `LucideHybrid`/`Espresso`/`Tela-circle-orange` installed locally), cursor `Bibata-Modern-Ice` 24, orange accent, `color-scheme=default`, text scaling 1.15. UI font `JetBrainsMono Nerd Font Medium 11`, document `GoogleSansCode Nerd Font Medium 11`, monospace `GoogleSansCode Nerd Font Semi-Bold 11`.
- **Extensions:** Blur my Shell 80, Dash to Dock 111, Just Perfection 38, Hide Top Bar, Simple Pleasures 1.2.0, Media Controls 2.4.10, Undecorate 15, User Themes, AppIndicator Support 66. Rounded Window Corners Reborn is installed but disabled. **Applications blur is OFF** — all app windows opaque (fixes Chromium/Helium hover transparency glitch at 150% scaling).
- **Terminal:** Ptyxis 50.1, font `GoogleSansCode Nerd Font 11`, custom `Sunset` palette (navy `#0A0C25`, orange cursor `#FC8654`), profile opacity 0.70. No Blur my Shell app blur on it (native translucency only).
- **Shell prompt:** Starship 1.22.1 gruvbox_dark orange powerline, full path, rounded Octicon variants for Downloads/Pictures/Developer/hourglass, original OS/language pictograms, no icon for `Documents`, `` prompt, `` vim; ble.sh nightly with fish-like inline autosuggest + completion menu; case-insensitive completion. Configs in [`../shared/`](../shared/).
- **Editor:** Winc 0.3.1030 with Nerd Font fonts, vscode keymap, plugins/LSP, oxfmt TOML formatter. Config in [`../shared/winc/config.json`](../shared/winc/config.json).
- **Removed:** Ruststudio (user files + MIME entries; package not installed), Resource Monitor, Clipboard Indicator; stale `GPaste@gnome-shell-extensions.gnome.org` entry was cleaned out of `enabled-extensions` on 2026-12-23 (extension/package were not installed).

## Reproduce on a fresh Ubuntu machine

Prerequisites (install manually first):

1. Install **Orchis-Orange-Dark-Compact** theme (from `Orchis-theme`: `./install.sh -t orange -c dark -s compact --round 6 --tweaks compact submenu dock`) and **Colloid-Orange** icons.
2. Install GNOME extensions: `blur-my-shell@aunetx`, `dash-to-dock@micxgx.gmail.com`, `just-perfection-desktop@just-perfection`, `hidetopbar@mathieu.bidon.ca`, `simplepleasures@somepaulo.github.io`, `mediacontrols@GitPowerInc.github.com`, `undecorate@sun.wxg@gmail.com`, `gnome-shell-extension-user-theme`, `appindicatorsupport@rgcjonas.gmail.com`.
3. Install fonts: **GoogleSansCode Nerd Font** (Mono/Propo/regular) and **JetBrainsMono Nerd Font** into `~/.local/share/fonts/`, then `fc-cache -f`.
4. Install packages: `sudo apt install starship bash-completion winc ptyxis gnome-shell-extension-user-theme`.
5. Install Ansible: `pipx install ansible-core` then `ansible-galaxy collection install -r ubuntu/ansible/requirements.yml` (or `sudo apt install ansible`).
6. Install ble.sh nightly into `~/.local/share/blesh/` (see `../shared/README.md`).

Then apply the recorded state with Ansible:

```bash
cd ubuntu/ansible
ansible-playbook --check --diff site.yml   # preview
ansible-playbook site.yml                  # apply
```

The role copies the shared configs, GTK CSS, Ptyxis palette and MIME defaults (Ansible keeps timestamped backups), refreshes extension schema copies and compiles them, loads `configs/blur_my_shell/dconf.txt` + `configs/ptyxis/dconf.txt` only when they differ, and applies the recorded GSettings values from `ansible/roles/ubuntu_desktop/vars/main.yml`. Details and the Ansible concepts map: [`ansible/README.md`](ansible/README.md). The Ptyxis profile UUID in `configs/ptyxis/dconf.txt` is machine-local (`b691e0f59e8ff3aec1a124a96b19f248`); if your fresh profile has a different UUID, copy the keys to yours.

## Historical apply scripts

`apply/settings.sh` and `apply/history/v2.sh` … `v21.sh` are kept as a log of how the desktop was tuned (blur restore, dialog fixes, titlebar hiding); see `apply/README.md` for the per-version map. They are superseded by the snapshot in `STATE.md` / `configs/` and the Ansible role in `ansible/`; read them for context, don't expect every script to be idempotent on a fresh machine. The old Bash `apply/current.sh` was removed when Ansible replaced it (still in git history). `chooser/index.html` is the original visual chooser; `icons/lucidehybrid/` is the LucideHybrid icon theme metadata.

## Notes

- The asar patch is machine-local: it modifies the installed app binary. Updates overwrite it; the backup it makes sits next to `app.asar`.
- Tested on Ubuntu 26.04.1 LTS, GNOME Shell 50.1, OpenCode Desktop 2.5.1.
