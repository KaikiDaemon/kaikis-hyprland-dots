# Kaiki's Hyprland Dots

Personal Hyprland desktop configuration for Arch Linux.

## Included

- Hyprland and Hyprpaper
- Waybar
- Rofi
- Mako
- Kitty
- nwg-look
- Selected GTK 3 and GTK 4 settings
- Dependency checker
- Non-destructive first-run installer
- Backup rollback utility

Only an explicit file allowlist is tracked.

## First-time installation

Clone the repository and enter it:

    git clone https://github.com/KaikiDaemon/kaikis-hyprland-dots.git
    cd kaikis-hyprland-dots

Check dependencies:

    ./check-dependencies.sh

Install after reviewing the repository:

    ./install.sh

The installer:

- never uses `sudo` or installs packages;
- prints missing required and optional dependencies;
- attempts a desktop notification when no terminal is attached;
- requires confirmation unless `--yes` is supplied;
- backs up existing destination files before replacing them;
- preserves machine-local startup commands, wallpapers, GTK bookmarks, and
  local GTK theme links;
- records its latest backup for `rollback.sh`.

For reviewed, non-interactive installation:

    ./install.sh --yes

Restore files saved by the latest installation:

    ./rollback.sh

## Review before installation

This setup is personal and monitor-specific. Review at least:

- `config/hypr/Monitors.lua`
- `config/hypr/Keybinds.lua`
- `config/hypr/AutoStart.lua`
- `config/hypr/hyprpaper.conf`

## Wallpapers

The original images are excluded because their source and redistribution
licenses could not be verified. Supply your own images at:

- `~/.config/hypr/wallpaper/BlueOutline.png`
- `~/.config/hypr/wallpaper/RedCyber.png`
- `~/.config/hypr/wallpaper/WallMonitorLarge.png`

Hyprpaper v0.8.4 did not expand tilde paths. `AutoStart.lua` repairs
conventional `/home/<user>/.config/hypr/wallpaper/` paths to match the
account owning the active configuration.

## Local startup commands

Put machine-only commands in:

    ~/.config/hypr/AutoStart.local.lua

That file is ignored. The tracked startup configuration loads it only when
present.

Example:

    hl.exec_cmd("/path/to/a/local/application")

## Dracula GTK theme

The local GTK 4 CSS links target:

    /usr/share/themes/Dracula/gtk-4.0/

Those absolute links are excluded. Install Dracula separately and recreate
the links locally if desired.

## Dependencies

Run `./check-dependencies.sh` for authoritative command-level results.
See `docs/DEPENDENCIES.md` for required and optional components.

Package names vary by distribution. The installer reports missing software
but intentionally does not install system packages.

## Backup and rollback

Backups are stored under:

    ~/.local/state/kaikis-hyprland-dots/backups/

The latest backup path is recorded for `rollback.sh`. Rollback restores files
that existed before installation; it does not remove newly installed files
that had no previous version.

## License

Original configuration, scripts, and documentation are licensed under MIT.
Excluded third-party assets are not covered.
