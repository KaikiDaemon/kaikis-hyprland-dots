# Kaiki's Hyprland Dots

Personal Hyprland desktop configuration for Arch Linux.

## Included

Hyprland, Hyprpaper, Waybar, Rofi, Mako, Kitty, nwg-look, and selected GTK
settings. Only an explicit allowlist is tracked.

## Review before installation

The monitor layout, keybindings, startup applications, and wallpaper paths are
personal. Back up existing configuration and review every file before copying.

## Wallpapers

The original images are excluded because their sources and redistribution
licenses could not be verified. Supply your own images at:

- ~/.config/hypr/wallpaper/BlueOutline.png
- ~/.config/hypr/wallpaper/RedCyber.png
- ~/.config/hypr/wallpaper/WallMonitorLarge.png

Hyprpaper v0.8.4 did not expand tilde paths. AutoStart.lua repairs conventional
/home/user wallpaper paths to match the account owning the active config.

## Local startup commands

Put machine-only commands in ~/.config/hypr/AutoStart.local.lua. That file is
ignored. The tracked startup configuration loads it only when it exists.

Example: hl.exec_cmd("/path/to/a/local/application")

## Dracula GTK theme

The local GTK 4 CSS links point into /usr/share/themes/Dracula/gtk-4.0/.
Those absolute links are excluded. Install Dracula separately and recreate
the links locally if desired.

## Dependencies

Observed components include Hyprland, Hyprpaper, Waybar, Rofi, Mako, Kitty,
Nautilus, LibreWolf, Spotify Launcher, Discord, ani-cli, Hyprshot, WirePlumber,
libpulse, Playerctl, Pavucontrol, brightnessctl, jq, nwg-look, GTK 3, GTK 4,
and the Dracula GTK theme.

brightnessctl was previously detected as missing despite being referenced by
brightness keybindings.

## Installation and rollback

Back up matching directories under ~/.config. Copy the reviewed contents of
config into ~/.config, provide wallpapers, add local startup commands, and
adjust monitor names. To roll back, restore the backup and restart affected
desktop components or enter a fresh Hyprland session.

## License

Original configuration and documentation are MIT licensed. Excluded
third-party assets are not covered.
