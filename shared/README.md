# shared / cross-distro configs

These files are not tied to a specific distro. Copy them to the matching locations in `$HOME`.

| File in repo | Destination | Notes |
|---|---|---|
| `starship.toml` | `~/.config/starship.toml` | Starship 1.22.1. Needs a Nerd Font for the icons (see below) |
| `shell/bashrc` | `~/.bashrc` | Sources `ble.sh`, `mise`, Starship, `bash-completion` |
| `shell/blerc` | `~/.blerc` | ble.sh settings: inline autosuggest, completion menu |
| `shell/inputrc` | `~/.inputrc` | Case-insensitive completion |
| `winc/config.json` | `~/.config/winc/config.json` | Winc 0.3.1030; fonts must be installed (see below) |

## Shell stack (current, 2026-12-22)

- **Bash 5.3.9** with `bash-completion` 2.16.0
- **ble.sh 0.4.0-nightly+1529427** installed at `~/.local/share/blesh/`
  (install: download `ble-nightly.tar.xz` from `akinomyoga/ble.sh` releases → `bash ble.sh --install ~/.local/share`)
- **Starship 1.22.1** prompt
- **mise** activation (`~/.local/bin/mise activate bash`)

`.bashrc` loads ble.sh with the recommended two-step setup:

```bash
# near the top, after the interactive guard:
[[ $- == *i* ]] && source -- ~/.local/share/blesh/ble.sh --attach=none
# at the end, after Starship/mise:
[[ ! ${BLE_VERSION-} ]] || ble-attach
```

## Starship icon set (current)

- Palette: `gruvbox_dark`, orange powerline (` …  … `), full path (`truncation_length = 0`)
- OS: original OS glyphs (`Ubuntu = ""` fa-ubuntu, etc.)
- Directory substitutions: `Downloads = " "` (oct-download), `Music = "󰝚 "` (md-music), `Pictures = " "` (oct-image), `Developer = " "` (oct-code); **`Documents` has no icon**
- Languages: original pictograms (Node ``, C ``, Rust ``, Go ``, PHP ``, Java ``, Kotlin ``, Haskell ``, Python ``), Git ``, Docker ``
- Time: rounded hourglass `` (oct-hourglass)
- Prompt: `` (fa-usd), Vim `` (oct-arrow_left); Conda uses Starship's default `🅒`

## Fonts required by the configs (not committed — 660 MB locally)

Installed under `~/.local/share/fonts/` on the Ubuntu machine:

- **GoogleSansCode Nerd Font** (+ Mono / Propo variants) — Starship/Ptyxis/Winc editor
- **JetBrainsMono Nerd Font** (+ Mono / Propo variants) — Winc UI & terminal
- Others installed locally: UbuntuNerdFont, UbuntuSansNerdFont, UbuntuSansMonoNerdFont, RecMono* Nerd Fonts, Inter, IBM Plex Sans, Google Sans, Host Grotesk

Winc font settings:

- editor: `GoogleSansCode Nerd Font Mono`, 14, weight 600
- UI: `JetBrainsMono Nerd Font`, 14, zoom 125, weight 600
- terminal: `JetBrainsMono Nerd Font`, 13, weight 800
