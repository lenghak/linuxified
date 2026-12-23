# ubuntu/ansible — declarative apply for the recorded Ubuntu setup

This role replaces the old `apply/current.sh`. It applies the state recorded in
[`../STATE.md`](../STATE.md) / [`../configs/`](../configs/) using Ansible, with
settings kept in YAML instead of shell code.

## Setup (one-time)

```bash
pipx install ansible-core
ansible-galaxy collection install -r requirements.yml
# alternative: sudo apt install ansible (bundles collections)
```

`community.general.dconf` runs under `/usr/bin/python3` (pinned in
`inventory.yml`) because it needs `gi.repository` and `psutil`; the default
Ubuntu `python3-gi` / `python3-psutil` packages provide both. `dconf` and a
running D-Bus session are already present on a GNOME desktop.

## Run

```bash
cd ubuntu/ansible
ansible-playbook --check --diff site.yml   # preview; no changes made
ansible-playbook site.yml                  # apply; backs up changed files
```

Run from `ubuntu/ansible/` so `ansible.cfg` (inventory + role path) is picked up.
After the first apply, re-running `--check` should report `changed=0`.

## File layout

```text
ansible.cfg                       # inventory.yml + roles/
inventory.yml                     # localhost, local connection, /usr/bin/python3
requirements.yml                  # community.general collection
site.yml                          # one play: hosts localhost, role ubuntu_desktop
roles/ubuntu_desktop/
  vars/main.yml                   # declarative paths, file mappings, dconf/GNOME settings
  tasks/main.yml                  # imports schemas -> configs -> dconf -> settings
  tasks/schemas.yml               # copy extension *.gschema.xml + compile handler
  tasks/configs.yml               # create dirs + copy config files with backups
  tasks/dconf.yml                 # load blur-my-shell / Ptyxis dumps only when they differ
  tasks/settings.yml              # community.general.dconf loop over dconf_settings
  handlers/main.yml               # glib-compile-schemas, triggered by schema copy
```

## What it applies

1. **Extension schemas:** finds `*.gschema.xml` under
   `~/.local/share/gnome-shell/extensions/`, copies missing/changed ones to
   `~/.local/share/glib-2.0/schemas/`, and notifies the handler to run
   `glib-compile-schemas` once.
2. **Config files:** copies the 9 recorded files from `shared/` and
   `ubuntu/configs/` to `$HOME` (Ansible keeps timestamped backups when content
   changes).
3. **dconf snapshots:** compares `dconf dump` with
   `configs/blur_my_shell/dconf.txt` and `configs/ptyxis/dconf.txt`; loads only
   the ones that differ.
4. **GNOME settings:** sets the interface/theme/fonts, enabled-extensions,
   Dash-to-Dock, Just Perfection, Simple Pleasures, Hide Top Bar, Alt+Space
   keybinding, and Mutter experimental features from `vars/main.yml`.

Applying on 2026-12-23 also refreshed the stale blur-my-shell schema copy
(extension is v80) and removed the leftover
`GPaste@gnome-shell-extensions.gnome.org` UUID from `enabled-extensions` — both
were drift from the recorded state.

## Ansible in the five concepts used here

| Concept | Where | Why it matters |
|---|---|---|
| Inventory | `inventory.yml` | Lists hosts; here only `localhost` with `ansible_connection: local` |
| Playbook | `site.yml` | Maps hosts to roles: "apply `ubuntu_desktop` on localhost" |
| Role tasks + modules | `tasks/*.yml` | `ansible.builtin.copy`, `file`, `find`, `command`; `community.general.dconf` |
| Variables + loops | `vars/main.yml`, `loop:` | Settings are data; loops apply one task to many keys/files |
| Idempotence + check mode | `when:`, `check_mode`, `--check --diff` | A second run should say `changed=0`; `--check` previews without writing |

Handlers (`notify:` + `handlers/main.yml`) are the other core pattern: the
schema compile runs only when a copied schema changes.

## Notes / gotchas

- `dconf_settings` values use **GVariant text** syntax, the same quoting as
  `dconf write` / `gsettings set`: strings need single quotes inside the YAML
  string (`"'orange'"`), lists/arrays use `"[...]"`, booleans and integers can
  be native YAML.
- `--check` for the `dconf load` task reports skipped when a command module runs
  in check mode (Ansible's `command` module has only partial check support); the
  read-only `dconf dump` task runs with `check_mode: false`.
- On a first run, keys that currently rely on schema defaults (e.g.
  `cursor-size`, `click-action`, `shortcut`, `animation`, `startup-status`,
  `experimental-features`) show as `changed` once because `dconf read` returns
  empty; they are then stored explicitly and later runs are idempotent.
- The Ptyxis profile UUID in `configs/ptyxis/dconf.txt` is machine-local
  (`b691e0f59e8ff3aec1a124a96b19f248`); on a fresh profile copy the keys to your
  UUID.
- To add a setting, append to `dconf_settings` in `vars/main.yml` and re-run.
  To re-snapshot GUI changes for blur-my-shell/Ptyxis:
  `dconf dump /org/gnome/shell/extensions/blur-my-shell/ > ../configs/blur_my_shell/dconf.txt`.
- History scripts under `../apply/` remain as a log of how the desktop evolved;
  they are not part of the Ansible apply path.
