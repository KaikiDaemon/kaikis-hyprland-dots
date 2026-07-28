# Wallpaper assets and ordered pairs

This directory includes one default dual-monitor pair:

- `KarasuNight1.png` — left output, 1672×941, SHA-256 `f2d70066c1d7f157cb94ce43df22a353b260c494d7e5d32e9601a319f7bd441b`
- `KarasuNight2.png` — right output, 1672×941, SHA-256 `91747869d24861c16644fd8fac13e3e7642d80751153206d6e95f31a44354e5b`

These images were generated specifically for this repository using OpenAI image generation on 2026-07-27. They are redistributed under the repository MIT license to the extent rights exist; copyright status and protectability may differ by jurisdiction. No warranty is provided.

The tracked `wallpapers.txt` is the controller's ordered source of pair base names. Each name `Example` requires readable regular files `Example1.png` and `Example2.png`. Blank lines and comments are allowed. The first listed pair is applied on controller startup.

To enable the included pair:

1. Copy `../Local.example.lua` to the ignored `../Local.lua`.
2. Set real `left_output` and `right_output` names and `wallpaper_enabled = true`.
3. If the names differ from `MONITOR-1` and `MONITOR-2`, copy `../wallpaper-switcher.env.example` to the ignored `../wallpaper-switcher.env` and set matching values.
4. Run `../wallpaper-switcher.py discover` before enabling cycling.

To add local pairs, place the two PNGs here and add the base name to `wallpapers.txt` in the desired order. Local PNG additions remain ignored unless explicitly forced into version control. Do not add media without redistribution rights.
