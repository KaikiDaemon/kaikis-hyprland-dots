-- Hyprland Lua config.
-- File: hyprland.lua ~/.config/hypr/hyprland.lua
-- Purpose: Loads the environment and composes Hyprland modules.

-- Load order:
-- Environment applies session variables as a deliberate load-time effect.
-- Stable settings precede machine layout; callbacks precede bindings that call Runtime.
-- The repeated Runtime lookup resolves to Lua's cached module table.

require("Environment")
require("Configuration").apply(hl)
require("MonitorWorkspaces").apply(hl)
require("Runtime").register(hl)
require("Keybinds").register(hl, require("Runtime"))
