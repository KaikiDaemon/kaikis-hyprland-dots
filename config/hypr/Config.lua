-- Kaiki's Hyprland Lua config.
-- File: Config.lua
-- Purpose: Defines Kaiki's general Hyprland behavior, appearance, input, and window rules.
-- Organized into labeled sections with short comments for readability.

-- # GENERAL SETTINGS #
-- Configure base Hyprland behavior, appearance, animation toggle, and input.
hl.config({
    general = {
        gaps_in  = 2,
        gaps_out = 4,
        border_size = 1,
        col = {
            active_border   = { colors = {"rgba(180,197,255,.4)", "rgba(27,45,96,.4)"}, angle = 90 },
            inactive_border = "rgba(0,0,0,1)",
        },
        resize_on_border = false,
        allow_tearing = false,
        layout = "dwindle",
    },
    decoration = {
        rounding       = 6,
        rounding_power = 4,
        active_opacity   = 1.0,
        inactive_opacity = 0.8,
        shadow = {
            enabled      = false
        },
        blur = {
            enabled   = false
        },
    },
    animations = {
        enabled = true,
    },
})

hl.config({
    misc = {
        force_default_wallpaper = 1,
        disable_hyprland_logo   = true,
    },
})

hl.config({
    input = {
        kb_layout  = "us",
        numlock_by_default = true,
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = {
            natural_scroll = false,
        },
    },
})

-- # WINDOW RULES #
-- Prevent maximize-event spam from matched windows.
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})

-- Avoid focusing empty XWayland drag helper windows.
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

-- Float and position the Hyprland run dialog.
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})
