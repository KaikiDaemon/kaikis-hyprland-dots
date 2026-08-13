-- Module: Desktop
-- Owns compositor-wide appearance, input, rendering, and animations.

local Desktop = {}

-- Edit: Window spacing, borders, opacity, VRR, and input defaults.
local function ApplyCoreSettings(api)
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
        },
        decoration = {
            rounding = 6,
            rounding_power = 4,
            active_opacity = 1.0,
            inactive_opacity = 0.8,
            shadow = { enabled = false },
            blur = { enabled = false },
        },
        ecosystem = {
            no_update_news = true,
            no_donation_nag = true,
        },
    })

    api.config({
        render = {
            direct_scanout = 2,
        },
    })

    api.config({
        misc = {
            force_default_wallpaper = 0,
            disable_hyprland_logo = true,
            disable_splash_rendering = true,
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

local function ApplyAnimationCurves(api)
    api.curve("easeOutQuint", {
        type = "bezier",
        points = { { 0.23, 1 }, { 0.32, 1 } },
    })
    api.curve("linear", {
        type = "bezier",
        points = { { 0, 0 }, { 1, 1 } },
    })
    api.curve("almostLinear", {
        type = "bezier",
        points = { { 0.5, 0.5 }, { 0.75, 1 } },
    })
    api.curve("quick", {
        type = "bezier",
        points = { { 0.15, 0 }, { 0.1, 1 } },
    })
end

-- Edit: Animation speed and style values. Curves stay monotonic to avoid overshoot.
local function ApplyAnimationRules(api)
    api.animation({
        leaf = "global",
        enabled = true,
        speed = 10,
        bezier = "default",
    })
    api.animation({
        leaf = "border",
        enabled = true,
        speed = 5.39,
        bezier = "easeOutQuint",
    })

    api.animation({
        leaf = "windows",
        enabled = true,
        speed = 4.79,
        bezier = "easeOutQuint",
    })
    api.animation({
        leaf = "windowsIn",
        enabled = true,
        speed = 4.1,
        bezier = "easeOutQuint",
        style = "gnomed",
    })
    api.animation({
        leaf = "windowsOut",
        enabled = true,
        speed = 1.49,
        bezier = "linear",
        style = "gnomed",
    })

    api.animation({
        leaf = "fadeIn",
        enabled = true,
        speed = 1.73,
        bezier = "almostLinear",
    })
    api.animation({
        leaf = "fadeOut",
        enabled = true,
        speed = 1.46,
        bezier = "almostLinear",
    })
    api.animation({
        leaf = "fade",
        enabled = true,
        speed = 3.03,
        bezier = "quick",
    })

    api.animation({
        leaf = "layers",
        enabled = true,
        speed = 3.81,
        bezier = "easeOutQuint",
    })
    api.animation({
        leaf = "layersIn",
        enabled = true,
        speed = 4,
        bezier = "easeOutQuint",
        style = "fade",
    })
    api.animation({
        leaf = "layersOut",
        enabled = true,
        speed = 1.5,
        bezier = "linear",
        style = "fade",
    })
    api.animation({
        leaf = "fadeLayersIn",
        enabled = true,
        speed = 1.79,
        bezier = "almostLinear",
    })
    api.animation({
        leaf = "fadeLayersOut",
        enabled = true,
        speed = 1.39,
        bezier = "almostLinear",
    })

    api.animation({
        leaf = "workspaces",
        enabled = true,
        speed = 1.94,
        bezier = "almostLinear",
        style = "fade",
    })
    api.animation({
        leaf = "workspacesIn",
        enabled = true,
        speed = 1.21,
        bezier = "almostLinear",
        style = "fade",
    })
    api.animation({
        leaf = "workspacesOut",
        enabled = true,
        speed = 1.94,
        bezier = "almostLinear",
        style = "fade",
    })

    api.animation({
        leaf = "specialWorkspace",
        enabled = true,
        speed = 1.94,
        bezier = "almostLinear",
        style = "slidefadevert",
    })
    api.animation({
        leaf = "specialWorkspaceIn",
        enabled = true,
        speed = 1.21,
        bezier = "almostLinear",
        style = "slidefadevert",
    })
    api.animation({
        leaf = "specialWorkspaceOut",
        enabled = true,
        speed = 1.94,
        bezier = "almostLinear",
        style = "slidefadevert",
    })

    api.animation({
        leaf = "zoomFactor",
        enabled = true,
        speed = 7,
        bezier = "quick",
    })
end

function Desktop.Apply(api)
    -- Preserve the tested registration order: animations before core policy.
    ApplyAnimationCurves(api)
    ApplyAnimationRules(api)
    api.config({ animations = { enabled = true } })
    ApplyCoreSettings(api)
end

return Desktop
