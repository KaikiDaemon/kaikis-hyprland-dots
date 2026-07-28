-- Hyprland keyboard and pointer bindings.
-- File: Keybinds.lua ~/.config/hypr/Keybinds.lua
-- Purpose: Defines keyboard, mouse, media, workspace, and screenshot bindings.

-- Ownership:
-- This file maps inputs to dispatchers; stateful behavior remains in Runtime.

local Keybinds = {}

-- Commands:
-- Suspend is explicit and direct; there is intentionally no lock or lid-switch action.
local MAIN_MOD = "SUPER"
local COMMANDS = {
    terminal = "kitty",
    menu = "rofi -show drun",
    file_manager = "nautilus",
    browser = "librewolf",
    wallpaper_next = [[sh -c '. "$HOME/.config/hypr/wallpaper-switcher.env" 2>/dev/null || :; exec "$HOME/.config/hypr/wallpaper-switcher.py" next']],
    wallpaper_mode = [[sh -c '. "$HOME/.config/hypr/wallpaper-switcher.env" 2>/dev/null || :; exec "$HOME/.config/hypr/wallpaper-switcher.py" mode-cycle']],
}
local local_ok, local_config = pcall(require, "Local")
if local_ok and type(local_config) == "table" then
    for name, command in pairs(local_config.commands or {}) do
        if COMMANDS[name] ~= nil then
            COMMANDS[name] = command
        end
    end
end

-- System and window controls:
local function register_window_controls(api)
    api.bind(MAIN_MOD .. " + M", api.dsp.exit())
    api.bind(MAIN_MOD .. " + C", api.dsp.window.close())
    api.bind(MAIN_MOD .. " + V", api.dsp.window.float({ action = "toggle" }))
    api.bind(MAIN_MOD .. " + F", api.dsp.window.fullscreen({ action = "toggle" }))
    api.bind(MAIN_MOD .. " + left", api.dsp.focus({ direction = "left" }))
    api.bind(MAIN_MOD .. " + right", api.dsp.focus({ direction = "right" }))
    api.bind(MAIN_MOD .. " + up", api.dsp.focus({ direction = "up" }))
    api.bind(MAIN_MOD .. " + down", api.dsp.focus({ direction = "down" }))
end

-- Application launchers. Personal applications are opt-in through ignored Local.lua.
local function register_launchers(api)
    api.bind(MAIN_MOD .. " + Q", api.dsp.exec_cmd(COMMANDS.terminal))
    api.bind(MAIN_MOD .. " + R", api.dsp.exec_cmd(COMMANDS.menu))
    api.bind(MAIN_MOD .. " + E", api.dsp.exec_cmd(COMMANDS.file_manager))
    api.bind(MAIN_MOD .. " + W", api.dsp.exec_cmd(COMMANDS.browser))
    if local_config.enable_media_special_workspaces then
        api.bind(MAIN_MOD .. " + S", api.dsp.workspace.toggle_special("spotify"))
        api.bind(MAIN_MOD .. " + D", api.dsp.workspace.toggle_special("discord"))
    end
    for _, launcher in ipairs(local_config.optional_launchers or {}) do
        if type(launcher) == "table" and type(launcher.key) == "string" and type(launcher.command) == "string" then
            api.bind(launcher.key, api.dsp.exec_cmd(launcher.command))
        end
    end
    api.bind(MAIN_MOD .. " + L", api.dsp.exec_cmd(COMMANDS.wallpaper_next))
    api.bind(MAIN_MOD .. " + O", api.dsp.exec_cmd(COMMANDS.wallpaper_mode))
end

-- Microphone and notification controls:
local DND_TOGGLE_COMMAND =
    "makoctl mode -t do-not-disturb && "
    .. "if makoctl mode | grep -Fxq do-not-disturb; then "
    .. "notify-send -u low -c dnd-status 'Do not disturb' 'On'; "
    .. "else "
    .. "notify-send -u low -c dnd-status 'Do not disturb' 'Off'; "
    .. "fi"

local function register_audio_and_notifications(api)
    api.bind(
        MAIN_MOD .. " + space",
        api.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle")
    )
    api.bind(
        MAIN_MOD .. " + SHIFT + space",
        api.dsp.exec_cmd(DND_TOGGLE_COMMAND)
    )
    api.bind(
        MAIN_MOD .. " + bracketleft",
        api.dsp.exec_cmd("makoctl restore")
    )
    api.bind(
        MAIN_MOD .. " + bracketright",
        api.dsp.exec_cmd("makoctl dismiss")
    )
end

-- Workspace controls:
-- Number bindings generate matching focus and move actions for workspaces 1–9.
local function register_workspaces(api, runtime)
    api.bind(MAIN_MOD .. " + tab", function()
        return runtime.cycle_workspace_layout(api)
    end)

    for workspace = 1, 9 do
        local key = tostring(workspace)
        api.bind(MAIN_MOD .. " + " .. key, api.dsp.focus({ workspace = workspace }))
        api.bind(MAIN_MOD .. " + SHIFT + " .. key, api.dsp.window.move({ workspace = workspace }))
    end

    api.bind(MAIN_MOD .. " + Z", api.dsp.workspace.toggle_special("scratchpad"))
    api.bind(
        MAIN_MOD .. " + SHIFT + Z",
        api.dsp.window.move({ workspace = "special:scratchpad" })
    )
    api.bind(MAIN_MOD .. " + mouse_down", api.dsp.focus({ workspace = "e+1" }))
    api.bind(MAIN_MOD .. " + mouse_up", api.dsp.focus({ workspace = "e-1" }))
end

-- Mouse window controls:
local function register_mouse(api)
    api.bind(MAIN_MOD .. " + mouse:272", api.dsp.window.drag(), { mouse = true })
    api.bind(MAIN_MOD .. " + mouse:273", api.dsp.window.resize(), { mouse = true })
end

-- Media keys:
-- Volume and brightness repeat while held and remain available on locked surfaces.
local function register_media(api)
    api.bind("XF86AudioRaiseVolume", api.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
    api.bind("XF86AudioLowerVolume", api.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
    api.bind("XF86AudioMute", api.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true, repeating = true })
    api.bind("XF86AudioMicMute", api.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true, repeating = true })
    api.bind("XF86MonBrightnessUp", api.dsp.exec_cmd("command -v brightnessctl >/dev/null 2>&1 && brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
    api.bind("XF86MonBrightnessDown", api.dsp.exec_cmd("command -v brightnessctl >/dev/null 2>&1 && brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

    api.bind("XF86AudioNext", api.dsp.exec_cmd("playerctl next"), { locked = true })
    api.bind("XF86AudioPause", api.dsp.exec_cmd("playerctl play-pause"), { locked = true })
    api.bind("XF86AudioPlay", api.dsp.exec_cmd("playerctl play-pause"), { locked = true })
    api.bind("XF86AudioPrev", api.dsp.exec_cmd("playerctl previous"), { locked = true })
end

-- Screenshots:
local function register_screenshots(api)
    api.bind("PRINT", api.dsp.exec_cmd("hyprshot -m output -m region --freeze"))
    api.bind("CTRL + PRINT", api.dsp.exec_cmd("hyprshot -m region --clipboard-only"))
    api.bind("ALT + PRINT", api.dsp.exec_cmd("hyprshot -m window -m active --clipboard-only"))
end

-- Registration order mirrors the user-facing sections above.
function Keybinds.register(api, runtime)
    register_window_controls(api)
    register_launchers(api)
    register_audio_and_notifications(api)
    register_workspaces(api, runtime)
    register_mouse(api)
    register_media(api)
    register_screenshots(api)
end

return Keybinds
