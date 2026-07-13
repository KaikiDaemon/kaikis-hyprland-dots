-- Kaiki's Hyprland Lua config.
-- File: Layouts.lua
-- Purpose: Defines Kaiki's layout-specific Hyprland settings.
-- Organized into labeled sections with short comments for readability.

-- # DWINDLE LAYOUT #
-- Configure split behavior for the dwindle layout.
hl.config({
    dwindle = {
        smart_split = false,
        preserve_split = true,
    },
})

-- # SCROLLING LAYOUT #
-- Configure column width, focus behavior, and scrolling layout direction.
hl.config({
    scrolling = {
        column_width = .80,
        follow_focus = true,
        direction = "left",
        fullscreen_on_one_column = false,
        wrap_focus = true,
    },
})

-- # MASTER LAYOUT #
-- Configure master layout fallback and slave window behavior.
hl.config({
    master = {
        slave_count_for_center_master = 5,
        center_master_fallback = "right",
    },
})
