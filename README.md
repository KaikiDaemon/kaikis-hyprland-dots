# Hyprland desktop dotfiles

A curated, shareable desktop configuration for Hyprland's Lua configuration API, Hyprpaper, Waybar, Mako, Rofi, Kitty, GTK 3/4, and the included wallpaper controller. Runtime behavior is preserved where portable; hardware and personal application startup remain local.

## Important limits

- Copy `hypr/Local.example.lua` to the ignored `hypr/Local.lua` and edit it for your outputs, GPU variables, and optional behavior.
- A generated dual-monitor wallpaper pair is included and ordered by the tracked `hypr/wallpaper/wallpapers.txt`. See `hypr/wallpaper/README.md` for provenance and local additions.
- Wallpaper switching stays opt-in until `wallpaper_enabled = true` is set in `hypr/Local.lua`; output names default to `MONITOR-1` and `MONITOR-2` and can be overridden by the optional environment file.
- GTK bookmarks are not included because they contain personal paths.
- The GTK4 Dracula links intentionally point to `/usr/share/themes/Dracula/gtk-4.0`.
- This repository is distributed under the MIT license in [LICENSE](LICENSE). Generated wallpaper rights are described conservatively in the wallpaper README.

Start with [INSTALL.md](INSTALL.md), then review [DEPENDENCIES.md](DEPENDENCIES.md) and [MACHINE.example.md](MACHINE.example.md). Package manifests are recommendations, not an installer.
