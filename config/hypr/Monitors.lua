-- Kaiki's Hyprland Lua config.
-- File: Monitors.lua
-- Purpose: Defines Kaiki's monitor layout and workspace placement rules.
-- Organized into labeled sections with short comments for readability.

-- # LEFT MONITOR #
-- Configure display output DP-2.
hl.monitor({
    output   = "DP-2",
    mode     = "1920x1080@144",
    position = "0x0",
    scale    = "1",
})

-- # RIGHT MONITOR #
-- Configure display output DP-1.
hl.monitor({
    output   = "DP-1",
    mode     = "1920x1080@144",
    position = "1920x0",
    scale    = "1",
})

-- # WALL MOUNTED TV #
-- Configure display output HDMI-A-1.
hl.monitor({
    output   = "HDMI-A-1",
    mode     = "1360x768@60",
    position = "1240x-768",
    scale    = "1",
})

-- # WORKSPACE ASSIGNMENTS #
-- Pin workspaces to their preferred monitors.
hl.workspace_rule({ workspace = "1", monitor = "DP-2", default = true, persistent = true})
hl.workspace_rule({ workspace = "2", monitor = "DP-2", persistent = true})
hl.workspace_rule({ workspace = "3", monitor = "DP-2", persistent = true})
hl.workspace_rule({ workspace = "4", monitor = "DP-1", persistent = true})
hl.workspace_rule({ workspace = "5", monitor = "DP-1", persistent = true})
hl.workspace_rule({ workspace = "6", monitor = "DP-1", persistent = true})
hl.workspace_rule({ workspace = "7", monitor = "HDMI-A-1", persistent = true})
hl.workspace_rule({ workspace = "8", monitor = "HDMI-A-1", persistent = true})
hl.workspace_rule({ workspace = "9", monitor = "HDMI-A-1", persistent = true})

-- # SCRATCHPAD WORKSPACE #
-- Keep the scratchpad workspace persistent.
hl.workspace_rule({ workspace = "special:scratchpad", persistent = true})
