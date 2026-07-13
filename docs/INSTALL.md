# Installation

## Recommended first-time installer

1. Review the repository and monitor-specific configuration.
2. Run `./check-dependencies.sh`.
3. Install required missing dependencies with your distribution's package
   manager.
4. Run `./install.sh`.
5. Provide your own licensed wallpapers.
6. Add local commands to `~/.config/hypr/AutoStart.local.lua`.
7. Restart affected components or enter a fresh Hyprland session.

The installer never uses `sudo`, never installs packages, and preserves:

- `~/.config/hypr/AutoStart.local.lua`
- `~/.config/hypr/wallpaper/`
- `~/.config/gtk-3.0/bookmarks`
- `~/.config/gtk-4.0/gtk.css`
- `~/.config/gtk-4.0/gtk-dark.css`

Existing destination files are copied into dated backups under:

    ~/.local/state/kaikis-hyprland-dots/backups/

## Options

- `--check`: check dependencies without installing files
- `--yes`: skip the interactive installation confirmation
- `--no-notify`: disable desktop notifications
- `--help`: show usage

## Non-interactive behavior

Without an attached terminal, dependency details remain available through
standard output and error where captured. The installer also attempts a
summary notification through `notify-send`.

Installation without a terminal requires explicit `--yes`.

## Rollback

Run:

    ./rollback.sh

For reviewed non-interactive rollback:

    ./rollback.sh --yes

Rollback restores files found in the latest backup. It does not delete files
that were newly installed because no earlier version exists.
