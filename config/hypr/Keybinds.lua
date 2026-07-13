-- Kaiki's Hyprland Lua config.
-- File: Keybinds.lua
-- Purpose: Defines Kaiki's keyboard, mouse, media, workspace, and screenshot bindings.
-- Organized into labeled sections with short comments for readability.

-- # USER PROGRAMS #
-- Commands launched by application keybinds.
local terminal    = "kitty"
local menu        = "rofi -show drun"
local fileManager = "nautilus"
local browser     = "librewolf"
local music       = "spotify-launcher"
local discord     = "discord"
local anihist     = "ani-cli --rofi -c"
local anicli      = "ani-cli --rofi"

-- # MODIFIER KEY #
-- Main modifier used for most custom keybinds.
local mainMod = "SUPER"

-- # SYSTEM AND WINDOW CONTROLS #
-- Session, window, and directional focus controls.
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("systemctl suspend"))
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- # APPLICATION LAUNCHERS #
-- Launch frequently used applications.
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd(music))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(discord))
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd(anihist))
hl.bind(mainMod .. " + X", hl.dsp.exec_cmd(anicli))

-- # MICROPHONE TOGGLE #
-- Force-select the Fifine mic, then toggle the default source mute state.
hl.bind(mainMod .. " + space", function ()
    hl.dispatch(hl.dsp.exec_cmd("pactl set-default-source alsa_input.usb-3142_fifine_Microphone_000000000000-00.mono-fallback"))
    hl.dispatch(hl.dsp.exec_cmd("pactl set-source-mute @DEFAULT_SOURCE@ toggle"))
end)

-- # LAYOUT SWITCHER #
-- Cycle the active workspace through the configured layout list.
hl.bind(mainMod .. " + tab", function ()
    local layouts     = { "scrolling", "master", "dwindle" }
    local workspace   = hl.get_active_workspace()

    local next_layout = "scrolling"

    for i = 1, #layouts do
        if layouts[i] == workspace.tiled_layout then
            local next_layout_idx = (i % #layouts) + 1
            next_layout = layouts[next_layout_idx]
            break
        end
    end

    if workspace.special then
        hl.dispatch(hl.dsp.exec_cmd("notify-send 'Swapping Scratch-Pad' 'Changed to "..next_layout..".'"))
        hl.workspace_rule({ workspace = tostring(workspace.name), layout = next_layout })
    else
        hl.dispatch(hl.dsp.exec_cmd("notify-send 'Swapping Workspace' 'Changed to "..next_layout..".'"))
        hl.workspace_rule({ workspace = tostring(workspace.id), layout = next_layout })
    end
end)

-- # WORKSPACE SWITCHING #
-- Bind number keys to switch or move windows to workspaces.
for i = 1, 9 do
    local key = i % 9
    hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i}))
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }))
end

-- # SCRATCHPAD #
-- Toggle and move windows to the scratchpad workspace.
hl.bind(mainMod .. " + Z",         hl.dsp.workspace.toggle_special("scratchpad"))
hl.bind(mainMod .. " + SHIFT + Z", hl.dsp.window.move({ workspace = "special:scratchpad" }))

-- # WORKSPACE SCROLLING #
-- Scroll through existing workspaces with the mouse wheel.
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- # MOUSE WINDOW CONTROL #
-- Drag and resize windows with mouse buttons.
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- # MULTIMEDIA KEYS #
-- Handle volume, mute, mic mute, and brightness keys.
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })

-- # PLAYER CONTROLS #
-- Control media playback through playerctl.
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

-- # SCREENSHOTS #
-- Capture screenshots with Hyprshot.
hl.bind("PRINT", hl.dsp.exec_cmd("hyprshot -m output -m region --freeze"))
hl.bind("CTRL + PRINT", hl.dsp.exec_cmd("hyprshot -m region --clipboard-only"))
hl.bind("ALT + PRINT", hl.dsp.exec_cmd("hyprshot -m active --clipboard-only"))
