# linuxified

Linux customization notes, configs and scripts, organized by distro.

Current machine snapshot: **2026-12-22** (see [`ubuntu/STATE.md`](ubuntu/STATE.md)).

## Folders

| Folder | What's inside |
|---|---|
| [`ubuntu/`](ubuntu/) | Ubuntu 26.04.1 LTS · GNOME Shell 50.1 setup: current state snapshot, extensions inventory, declarative Ansible apply, OpenCode frameless patch, config snapshots |
| [`shared/`](shared/) | Distro-agnostic user configs: Starship prompt, Bash + ble.sh, Winc editor settings |
| [`other/`](other/) | Setups for other distributions: `arch/`, `fedora/`, `debian/` (placeholders for now) |

## Quick links

- **Ubuntu current state:** [`ubuntu/STATE.md`](ubuntu/STATE.md)
- **Ubuntu extensions & packages:** [`ubuntu/EXTENSIONS.md`](ubuntu/EXTENSIONS.md)
- **Ubuntu apply (Ansible):** [`ubuntu/ansible/`](ubuntu/ansible/) (`site.yml`; `--check --diff` previews, run from `ubuntu/ansible/`) · historical scripts: [`ubuntu/apply/`](ubuntu/apply/)
- **OpenCode Linux frameless patch:** [`ubuntu/README.md`](ubuntu/README.md) · [`ubuntu/patch/linux_frame.py`](ubuntu/patch/linux_frame.py)
- **Starship prompt:** [`shared/starship.toml`](shared/starship.toml)
- **Shell config (Bash + ble.sh):** [`shared/shell/`](shared/shell/)
- **Winc config:** [`shared/winc/config.json`](shared/winc/config.json)
