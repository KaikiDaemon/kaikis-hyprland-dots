# Install and restore

Nothing in this repository installs packages, overwrites local files, or
enables services automatically. Back up `~/.config` first.

## 1. Review the machine-specific policy

Before copying files, inspect:

- `config/hypr/Workspaces.lua` for monitor names, modes, positions, and
  workspace placement;
- `config/hypr/Session.lua` for NVIDIA values and startup applications;
- `config/hypr/Controls.lua` for launchers, paths, and key bindings;
- `config/fastfetch/config.jsonc` for workstation-specific `/home/kaiki/Games`,
  `/home/kaiki/Videos`, and `/home/kaiki/VM` disk entries;
- `config/systemd/user/` for hardware-specific services.

Use `hyprctl monitors` from a working Hyprland session to discover the target
machine's actual output names. Remove NVIDIA values on non-NVIDIA systems.

## 2. Review dependencies

Read [DEPENDENCIES.md](DEPENDENCIES.md). Install only the applications and
hardware support appropriate to the target machine.

## 3. Copy configuration

After reviewing and editing a local working copy, merge the contents of
`config/` into `~/.config/` with explicit modes. This avoids inheriting
misleading permission bits when the authoritative clone is on CIFS/SMB.

```sh
rsync -rltpn --itemize-changes --chmod=D755,F644,Fugo+X config/ "$HOME/.config/"
rsync -rltp --chmod=D755,F644,Fugo+X config/ "$HOME/.config/"
```

`Fugo+X` restores execute bits only for source files that already have an
execute bit; ordinary configuration files remain mode `0644`.

Always inspect the dry run. Neither command deletes unrelated local files.

Run `systemctl --user daemon-reload` after copying user units. Enable only the
units deliberately selected for that machine.

## 4. Static verification

From the repository root:

```sh
sha256sum -c MANIFEST.sha256
PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s tests -v
luac -p config/hypr/*.lua tests/test_session.lua
lua tests/test_session.lua "$PWD"
bash -n config/rofi/scripts/*.sh
systemd-analyze --user verify config/systemd/user/*.service config/systemd/user/*.timer
git diff --check
```

Some systemd verification may report unavailable host executables when run on
a different machine. Treat those as compatibility findings, not permission to
enable the affected service.

After installation, verify output topology, application startup, workspace
routing, Waybar, Mako, Rofi, and media and screenshot bindings from a
disposable session before relying on it.
