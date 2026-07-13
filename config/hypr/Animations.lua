-- Kaiki's Hyprland Lua config.
-- File: Animations.lua
-- Purpose: Defines animation curves and animation behavior for Kaiki's Hyprland setup.
-- Organized into labeled sections with short comments for readability.

-- # ANIMATION CURVES #
-- Bezier curves used by the animation rules.
hl.curve("sCurve", { type = "bezier", points = { {0.83, 0.06},    {0.02, 0.85}    } })
hl.curve("sps", { type = "bezier", points = { {0.61, 0.97}, {0.45, 0.07}    } })

-- # SPRING CURVES #
-- Spring curve used where a softer motion is desired.
hl.curve("easy", { type = "spring", mass = 1, stiffness = 71.2633, dampening = 15.8273644 })

-- # ANIMATION RULES #
-- Enable and tune animations for Hyprland components.
hl.animation({ leaf = "global",        enabled = true,  speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true,  speed = 1.5, bezier = "sCurve" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 1.75, bezier = "sCurve", style = "slide" })
hl.animation({ leaf = "windowsIn",       enabled = true,  speed = 1.75, bezier = "sCurve", style = "slide" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 3.03, bezier = "sCurve" })
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 3.5, bezier = "sps", style = "slide" })
