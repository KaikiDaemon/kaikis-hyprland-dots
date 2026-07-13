# Dependencies

The executable checks in `install.sh` are authoritative.

## Required commands

- `hyprctl` — Hyprland
- `hyprpaper` — wallpaper daemon
- `waybar` — status bar
- `rofi` — launcher and power menu
- `mako` — notification daemon
- `kitty` — terminal
- `jq` — JSON processing
- `wpctl` — WirePlumber audio control
- `pactl` — PulseAudio-compatible audio control
- `playerctl` — media control
- `brightnessctl` — brightness keybindings
- `pgrep` — duplicate-process checks
- `systemctl` — power actions
- `dbus-update-activation-environment` — session integration
- `xdg-settings` — default browser integration

## Optional commands

- `hyprshot`
- `nautilus`
- `librewolf`
- `spotify-launcher`
- `discord`
- `ani-cli`
- `pavucontrol`
- `protonvpn-app`
- `notify-send`

Run:

    ./check-dependencies.sh

Package names vary by Linux distribution. The project does not perform
privileged package installation.
