# Kaiki's Hyprland desktop dotfiles

This repository mirrors Kaiki's current Arch Linux desktop configuration. It
uses Hyprland's Lua configuration API and includes the surrounding Waybar,
Mako, Rofi, Kitty, Fastfetch, GTK, MIME, and systemd user
configuration needed by the desktop.

## Layout

Every installable configuration file lives below [`config/`](config/). The
contents of that directory map directly to `~/.config`:

```text
config/
├── fastfetch/
├── gtk-3.0/
├── gtk-4.0/
├── hypr/
├── kitty/
├── mako/
├── nwg-look/
├── rofi/
├── systemd/user/
├── waybar/
└── mimeapps.list
```

Repository documentation, the license, and the checksum manifest remain at
the repository root because they are not runtime configuration.

## Workstation-specific configuration

This is a faithful workstation configuration, not a hardware-neutral starter
template. Review these files before using it elsewhere:

- `config/hypr/Workspaces.lua` contains physical output names, modes,
  positions, and workspace assignments.
- `config/hypr/Session.lua` contains NVIDIA environment values and selected
  startup applications.
- `config/hypr/Controls.lua` contains Kaiki's application commands and paths.
- `config/systemd/user/` includes workstation-specific services.

## Publication boundaries

GitHub authentication state, `gh/hosts.yml`, runtime lock files, caches, and
systemd enablement symlinks are intentionally not published. Service unit
files may be tracked, but enabling them is always a separate local action.
Wallpaper images, the wallpaper catalog, Hyprpaper configuration, switcher
automation, and related timer units are also intentionally excluded and remain
local-only.

Read [INSTALL.md](INSTALL.md) before copying anything and
[DEPENDENCIES.md](DEPENDENCIES.md) before attempting to run the desktop. File
integrity is recorded in `MANIFEST.sha256`, which intentionally excludes its
own hash. Configuration and original scripts are distributed under the
[MIT license](LICENSE).
