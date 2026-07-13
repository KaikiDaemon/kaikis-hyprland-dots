-- Kaiki's Hyprland Lua config.
-- File: hyprland.lua
-- Purpose: Loads each modular part of Kaiki's Hyprland Lua configuration.
-- Organized into labeled sections with short comments for readability.

-- # MODULE LOAD ORDER #
-- Load environment variables first.
require("Environment")

-- Load animation curves and animation rules.
require("Animations")

-- Load startup commands.
require("AutoStart")

-- Load general Hyprland settings.
require("Config")

-- Load keyboard, mouse, media, workspace, and screenshot binds.
require("Keybinds")

-- Load monitor layout and workspace placement.
require("Monitors")

-- Load layout-specific settings.
require("Layouts")
