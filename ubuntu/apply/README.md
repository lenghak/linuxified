# Ubuntu apply scripts (historical)

**The current apply path is the Ansible role in [`../ansible/`](../ansible/).** The scripts here are kept as a log of how the desktop evolved; no dashed filenames, history versions live under `history/`.

| Script | Role |
|---|---|
| `settings.sh` | Original first-pass apply script (theme, dock, Blur my Shell, titlebars, Hide Top Bar) — kept as history |
| `history/v2.sh` | Remove Workspace Indicator; 95% transparency; dock spacing tokens; hide GTK headerbars; OpenCode clip |
| `history/v3.sh` | Collapse GTK headerbar allocation; revert OpenCode clip; Hide Top Bar active-window off |
| `history/v4.sh` | Correction: Hide Top Bar `enable-active-window=true` |
| `history/v5.sh` | Remove clipboard indicator + panel window/menu buttons; GPaste in app grid |
| `history/v6.sh` | Remove panel window title text; keep window menu on Alt+Space / panel right-click |
| `history/v7.sh` | Fix modal dialogs (UI font, translucent dialog); Ptyxis Sunset palette + opacity; Starship guard |
| `history/v8.sh` | Revert titlebar customization / strip GTK CSS blocks |
| `history/v9.sh` | Remove glass look: all Blur my Shell off, solid panel, dock opacity 0.8, Ptyxis opacity 1.0 |
| `history/v10.sh` | Restore Blur my Shell without 95% panel/dock transparency; Ptyxis opacity 0.86 |
| `history/v11.sh` | Popup/dialog blur pipeline → `pipeline_default` (even dual-kawase) |
| `history/v12.sh` | Dialog text-background patch: `blur-dialogs=false`, keep `blur-behind-dialogs` |
| `history/v13.sh` | Dialogs back to stock; popup blur layers off; modal CSS patch removed |
| `history/v14.sh` | Dialogs/GTK windows stock: Simple Pleasures titlebars off; Blur my Shell applications off |
| `history/v15.sh` | "No custom things": Blur my Shell disabled, Orchis CSS patches stripped, Ptyxis stock |
| `history/v16.sh` | Fix dialog text-background via Blur my Shell popup options (no custom CSS) |
| `history/v17.sh` | Restore Hide Top Bar intellihide + active-window combo for panel window buttons |
| `history/v18.sh` | Hide title bars on all apps via Simple Pleasures `hide-window-titlebars=always` |
| `history/v19.sh` | Match reference look: thin panel, Ptyxis opacity 0.78, Conky clock widget |
| `history/v21.sh` | No window titles anywhere: Simple Pleasures `show-window-title=never`, Just Perfection captions off, GTK title CSS |

Notes:

- `settings.sh` and `history/v*.sh` are a historical log of how the desktop evolved; they are **not** guaranteed idempotent. Current state lives in `../STATE.md` and `../configs/`; apply it with `cd ubuntu/ansible && ansible-playbook site.yml`.
- The old Bash `current.sh` was removed when the declarative Ansible role replaced it; it remains in git history.
- For the OpenCode frameless patch see `../patch/linux_frame.py` and `../README.md`.
