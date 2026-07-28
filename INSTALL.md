# Install and restore

This repository does not install packages, enable services, or overwrite files automatically. Back up existing configuration first.

## 1. Review dependencies

Review `packages-official.txt`, `packages-aur.txt`, and `flatpaks.txt`. Remove optional applications and ignore the NVIDIA examples when they do not apply. Inspect AUR PKGBUILDs; never run an AUR helper with `sudo`.

## 2. Create the local machine file

Copy `hypr/Local.example.lua` to `hypr/Local.lua`. The destination is gitignored. Set output names/modes/layout, workspace placement, optional GPU environment values, launcher overrides, and startup commands. Keep valid Lua syntax. Use `hyprctl monitors` to obtain output names.

The included wallpaper pair is ready in `hypr/wallpaper/`. To use it, set `wallpaper_enabled = true` and set `left_output`/`right_output` in `hypr/Local.lua`. If those output names differ from the controller defaults (`MONITOR-1`/`MONITOR-2`), also copy `hypr/wallpaper-switcher.env.example` to the ignored `hypr/wallpaper-switcher.env` and set the same names. No environment file is needed when the defaults match.

## 3. Review wallpapers

The tracked `hypr/wallpaper/wallpapers.txt` supplies the ordered default pair. Follow `hypr/wallpaper/README.md` to add local pairs or change ordering. Hyprpaper can run without configured media while switching is disabled.

## 4. Copy configuration

Preserve modes and symlinks while copying these directories to `~/.config`: `gtk-3.0`, `gtk-4.0`, `hypr`, `kitty`, `mako`, `nwg-look`, `rofi`, `systemd/user`, and `waybar`. Root documentation, manifests, `NODES.tsv`, and `MANIFEST.sha256` are not runtime files.

The executable files are `hypr/wallpaper-switcher.py`, `rofi/scripts/power.sh`, and `rofi/scripts/powermenu.sh`. The GTK4 symlinks intentionally target the installed Dracula theme under `/usr/share/themes/Dracula/gtk-4.0`.

Run `systemctl --user daemon-reload` after copying user units. Do not enable the wallpaper timers; the controller starts and stops one timer for the active session. Log out and back in after reviewing the Hyprland configuration.

## 5. Static verification

From the repository root:

```sh
sha256sum -c MANIFEST.sha256
python3 -c 'import ast,pathlib; ast.parse(pathlib.Path("hypr/wallpaper-switcher.py").read_text())'
luac -p hypr/*.lua
bash -n rofi/scripts/*.sh
systemd-analyze --user verify systemd/user/wallpaper-switcher.service systemd/user/wallpaper-switcher-*.timer
git diff --check
```

After installation, verify Hyprland/Hyprpaper version compatibility, output mapping, Waybar/Mako/Rofi, media and screenshot bindings, power confirmations, and (if enabled) wallpaper discovery and cycling.
