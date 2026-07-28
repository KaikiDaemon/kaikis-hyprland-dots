# Dependencies

Package suggestions are split between `packages-official.txt`, `packages-aur.txt`, and `flatpaks.txt`. They are unversioned and Arch-oriented.

## Core and documented bindings

Hyprland with its Lua configuration API, Hyprpaper, Waybar, Mako, Rofi with rofi-calc, Kitty, GTK 3/4, PipeWire/WirePlumber, systemd user services, D-Bus, UWSM, Python, Lua, procps, grep, libnotify, playerctl, hyprshot, Nautilus, LibreWolf, and the configured fonts/icons/themes. Nautilus and LibreWolf back the portable file-manager and browser bindings. Hyprland 0.56.1 and Hyprpaper 0.8.4 were the source versions; recheck APIs after upgrades.

## Optional applications

ani-cli, Discord, Spotify Launcher, Proton VPN, Pavucontrol, and Blueman are optional launcher, rule, click-action, or local-startup targets. ani-cli bindings and Discord/Spotify special-workspace routing/startup are shown only as commented local examples in `hypr/Local.example.lua`; fresh public defaults do not launch or route them.

## Hardware-specific

NVIDIA packages and environment variables are examples only. Do not install or enable them on other GPUs. Output names, modes, positions, scale, and workspace affinity belong only in ignored `hypr/Local.lua`.

## Assets and services

The repository includes the generated KarasuNight dual-monitor pair and its ordered list. Additional wallpaper media is local and user-supplied. Wallpaper user units are static and should not be enabled; the session controller starts/stops the selected timer. Network, Bluetooth, VPN, and other system services are outside this repository and must be configured separately.
