-- Copy to Local.lua (gitignored) and edit for this machine.
-- Strings are examples; keep the file valid Lua.
return {
    monitors = {
        { output = "MONITOR-1", mode = "preferred", position = "auto", scale = "1" },
    },
    workspaces = {
        { workspace = "1", monitor = "MONITOR-1", default = true, persistent = true },
        { workspace = "2", monitor = "MONITOR-1", persistent = true },
        { workspace = "3", monitor = "MONITOR-1", persistent = true },
        -- Optional media workspace affinity:
        -- { workspace = "special:discord", monitor = "MONITOR-2" },
        -- { workspace = "special:spotify", monitor = "MONITOR-2" },
    },
    environment = {
        -- NVIDIA only; leave absent for other GPUs.
        -- { "LIBVA_DRIVER_NAME", "nvidia" },
        -- { "GBM_BACKEND", "nvidia-drm" },
        -- { "__GLX_VENDOR_LIBRARY_NAME", "nvidia" },
    },
    commands = {
        terminal = "kitty",
        menu = "rofi -show drun",
        file_manager = "nautilus",
        browser = "librewolf",
    },
    -- Optional local launchers; these are absent from public defaults.
    optional_launchers = {
        -- { key = "SUPER + A", command = "ani-cli --rofi -c" },
        -- { key = "SUPER + X", command = "ani-cli --rofi" },
    },
    -- Set true to restore Discord/Spotify special-workspace rules and SUPER+D/S.
    enable_media_special_workspaces = false,
    startup_commands = {
        -- Optional local startup; fresh public defaults do not launch these apps.
        -- "pgrep -x discord >/dev/null || discord",
        -- "pgrep -x spotify >/dev/null || spotify-launcher",
    },
    -- The tracked KarasuNight pair is ready; opt in after setting real outputs.
    wallpaper_enabled = false,
    left_output = "MONITOR-1",
    right_output = "MONITOR-2",
}
