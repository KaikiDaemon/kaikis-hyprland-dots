-- Kaiki's Hyprland Lua config.
-- File: Environment.lua
-- Purpose: Defines environment variables for Kaiki's NVIDIA-specific Hyprland setup.
-- Organized into labeled sections with short comments for readability.

-- # CURSOR SETTINGS #
-- Set cursor sizing for XCursor and Hyprcursor.
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- # NVIDIA SETTINGS #
-- These values are intentional for this NVIDIA-specific system.
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("GBM_BACKEND", "nvidia-drm")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
