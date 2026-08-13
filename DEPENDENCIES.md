# Dependencies

This configuration targets Arch Linux and assumes a current Hyprland release
with the Lua configuration API used by the files in `config/hypr/`.

## Desktop core

- Hyprland
- Waybar, Mako, Rofi with rofi-calc (`calc` in `config/rofi/config.rasi`),
  Kitty, and Fastfetch
- GTK 3/4 and nwg-look
- PipeWire/WirePlumber (`wpctl`)
- UWSM (`config/rofi/scripts/power.sh`), systemd user services, and D-Bus
- Python 3, Lua, procps, grep, and libnotify

## Bound applications and utilities

The current bindings or startup policy reference Nautilus, LibreWolf,
Discord, Spotify Launcher, Proton VPN, ani-cli, playerctl, hyprshot,
brightnessctl, pavucontrol, blueman-manager, and standard screenshot/media
keys. Missing optional programs do not all fail gracefully; review
`config/hypr/Controls.lua`, `config/hypr/Session.lua`, and
`config/waybar/config.jsonc` before deployment.

## Hardware-specific components

`config/hypr/Session.lua` contains NVIDIA environment values. The systemd
directory also contains workstation hardware services: `liquidctl` is required
by `config/systemd/user/h100i-lights-off.service`, while
`config/systemd/user/nvidia-fe-led-off.service` uses the optional external
`%h/.local/bin/nvidia-fe-led` helper, which is not supplied by this repository.
Before enabling the service, ensure that helper exists and is executable. If
you do not have it, leave `nvidia-fe-led-off.service` disabled. Do not install
or enable hardware support merely because its configuration is tracked here.

## Local-only wallpaper policy

Wallpaper images, the wallpaper catalog, Hyprpaper configuration, switcher
automation, and related timer units are deliberately not published. Configure
and maintain those components locally if desired.
