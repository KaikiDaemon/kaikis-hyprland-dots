-- Hyprland Lua config.
-- File: Configuration.lua ~/.config/hypr/Configuration.lua
-- Purpose: Defines stable appearance, input, layout, animation, and window policy.

local Configuration = {}

local local_ok, local_config = pcall(require, "Local")
if not local_ok or type(local_config) ~= "table" then
    local_config = {}
end

-- Animation curves:
-- Register named curves before any animation rule refers to them.
local function apply_curves(api)
    api.curve("sCurve", {
        type = "bezier",
        points = { { 0.83, 0.06 }, { 0.02, 0.85 } },
    })
    api.curve("sps", {
        type = "bezier",
        points = { { 0.61, 0.97 }, { 0.45, 0.07 } },
    })
    api.curve("easy", {
        type = "spring",
        mass = 1,
        stiffness = 71.2633,
        dampening = 15.8273644,
    })
end

-- Animation rules:
local function apply_animations(api)
    api.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
    api.animation({ leaf = "border", enabled = true, speed = 1.5, bezier = "sCurve" })
    api.animation({ leaf = "windows", enabled = true, speed = 1.75, bezier = "sCurve", style = "slide" })
    api.animation({ leaf = "windowsIn", enabled = true, speed = 1.75, bezier = "sCurve", style = "slide" })
    api.animation({ leaf = "fade", enabled = true, speed = 3.03, bezier = "sCurve" })
    api.animation({ leaf = "workspaces", enabled = true, speed = 3.5, bezier = "sps", style = "slide" })
end

-- Core appearance and input:
local function apply_core(api)
    api.config({
        general = {
            gaps_in = 2,
            gaps_out = 4,
            border_size = 1,
            col = {
                active_border = {
                    colors = { "rgba(180,197,255,.4)", "rgba(27,45,96,.4)" },
                    angle = 90,
                },
                inactive_border = "rgba(0,0,0,1)",
            },
            resize_on_border = false,
            allow_tearing = false,
            layout = "dwindle",
        },
        decoration = {
            rounding = 6,
            rounding_power = 4,
            active_opacity = 1.0,
            inactive_opacity = 0.8,
            shadow = { enabled = false },
            blur = { enabled = false },
        },
        animations = { enabled = true },
        ecosystem = {
            no_donation_nag = true,
        },
    })

    api.config({
        misc = {
            force_default_wallpaper = 1,
            disable_hyprland_logo = true,
        },
    })

    api.config({
        input = {
            kb_layout = "us",
            numlock_by_default = true,
            follow_mouse = 1,
            sensitivity = 0,
            touchpad = { natural_scroll = false },
        },
    })
end

-- Layout defaults:
local function apply_layouts(api)
    api.config({
        dwindle = {
            smart_split = false,
            preserve_split = true,
        },
    })
    api.config({
        scrolling = {
            column_width = 0.80,
            follow_focus = true,
            direction = "left",
            fullscreen_on_one_column = false,
            wrap_focus = true,
        },
    })
    api.config({
        master = {
            slave_count_for_center_master = 5,
            center_master_fallback = "right",
        },
    })
end

-- Window policy:
-- Application rules only route windows; Runtime owns startup and Keybinds owns toggles.
-- Generic compatibility rules follow app routing so exceptions remain easy to audit.
local function apply_window_rules(api)
    api.window_rule({
        name = "route-code-to-code-workspace",
        match = { initial_class = "^(Code|code-oss)$" },
        workspace = "name:CODE",
        tile = true,
    })

    -- Personal Discord/Spotify routing is opt-in through ignored Local.lua.
    if local_config.enable_media_special_workspaces then
        api.window_rule({
            name = "route-discord",
            match = { initial_class = "^discord$" },
            workspace = "special:discord silent",
            tile = true,
        })
        api.window_rule({
            name = "route-spotify",
            match = { initial_class = "^(Spotify|spotify)$" },
            workspace = "special:spotify silent",
            tile = true,
        })
    end

    api.window_rule({
        name = "suppress-maximize-events",
        match = { class = ".*" },
        suppress_event = "maximize",
    })

    api.window_rule({
        name = "fix-xwayland-drags",
        match = {
            class = "^$",
            title = "^$",
            xwayland = true,
            float = true,
            fullscreen = false,
            pin = false,
        },
        no_focus = true,
    })

    api.window_rule({
        name = "move-hyprland-run",
        match = { class = "hyprland-run" },
        move = "20 monitor_h-120",
        float = true,
    })
end

-- Application order:
-- Curves precede their consumers; stable settings precede layout and window policy.
function Configuration.apply(api)
    apply_curves(api)
    apply_animations(api)
    apply_core(api)
    apply_layouts(api)
    apply_window_rules(api)
end

return Configuration
