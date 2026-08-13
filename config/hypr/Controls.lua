-- Module: Controls
-- Maps keyboard, mouse, media, workspace, and screenshot controls.

local Controls = {}

-- Edit: Change the primary modifier or external application commands here.
local MAIN_MOD = "SUPER"
local COMMANDS = {
    terminal = "kitty",
    menu = "rofi -show drun",
    file_manager = "nautilus",
    browser = "librewolf",
    anime_history = "ani-cli --rofi -c",
    anime_search = "ani-cli --rofi",
    power = "~/.config/rofi/scripts/powermenu.sh",
}

local DND_TOGGLE_COMMAND =
    "makoctl mode -t do-not-disturb && "
    .. "if makoctl mode | grep -Fxq do-not-disturb; then "
    .. "notify-send -u low -c dnd-status 'Do not disturb' 'On'; "
    .. "else "
    .. "notify-send -u low -c dnd-status 'Do not disturb' 'Off'; "
    .. "fi"

-- Session

local function RegisterSessionControls(api)
    api.bind(MAIN_MOD .. " + M", api.dsp.exec_cmd(COMMANDS.power))
end

-- Applications

local function RegisterApplicationShortcuts(api)
    api.bind(MAIN_MOD .. " + Q", api.dsp.exec_cmd(COMMANDS.terminal))
    api.bind(
        MAIN_MOD .. " + SHIFT + Q",
        api.dsp.exec_cmd(COMMANDS.terminal, { float = true, center = true })
    )
    api.bind(MAIN_MOD .. " + R", api.dsp.exec_cmd(COMMANDS.menu))
    api.bind(MAIN_MOD .. " + E", api.dsp.exec_cmd(COMMANDS.file_manager))
    api.bind(MAIN_MOD .. " + W", api.dsp.exec_cmd(COMMANDS.browser))
    api.bind(MAIN_MOD .. " + A", api.dsp.exec_cmd(COMMANDS.anime_history))
    api.bind(MAIN_MOD .. " + X", api.dsp.exec_cmd(COMMANDS.anime_search))
end

-- Windows and focus

local function RegisterWindowControls(api, windows)
    api.bind(MAIN_MOD .. " + C", api.dsp.window.close())
    api.bind(MAIN_MOD .. " + V", function()
        return windows.ToggleFloating(api)
    end, { description = "Toggle smart floating window" })
    api.bind(MAIN_MOD .. " + F", api.dsp.window.fullscreen({ action = "toggle" }))
    api.bind(MAIN_MOD .. " + left", api.dsp.focus({ direction = "left" }))
    api.bind(MAIN_MOD .. " + right", api.dsp.focus({ direction = "right" }))
    api.bind(MAIN_MOD .. " + up", api.dsp.focus({ direction = "up" }))
    api.bind(MAIN_MOD .. " + down", api.dsp.focus({ direction = "down" }))
end

-- Mouse

local function RegisterMouseControls(api)
    api.bind(
        MAIN_MOD .. " + mouse:272",
        api.dsp.window.drag(),
        { mouse = true }
    )
    api.bind(
        MAIN_MOD .. " + mouse:273",
        api.dsp.window.resize(),
        { mouse = true }
    )
end

-- Workspaces

local function RegisterWorkspaceControls(api, workspaces, applications)
    api.bind(MAIN_MOD .. " + S", function()
        applications.ToggleSpotify(api)
    end, { description = "Toggle or restore Spotify workspace" })
    api.bind(MAIN_MOD .. " + D", function()
        applications.ToggleDiscord(api)
    end, { description = "Toggle or restore Discord workspace" })

    api.bind(MAIN_MOD .. " + tab", function()
        return workspaces.CycleLayout(api)
    end)

    -- Edit: Extend both bindings together when adding numbered workspaces.
    for workspace = 1, 9 do
        local key = tostring(workspace)
        api.bind(
            MAIN_MOD .. " + " .. key,
            api.dsp.focus({ workspace = workspace })
        )
        api.bind(
            MAIN_MOD .. " + SHIFT + " .. key,
            api.dsp.window.move({ workspace = workspace })
        )
    end

    api.bind(MAIN_MOD .. " + Z", api.dsp.workspace.toggle_special("scratchpad"))
    api.bind(
        MAIN_MOD .. " + SHIFT + Z",
        api.dsp.window.move({ workspace = "special:scratchpad" })
    )
    api.bind(
        MAIN_MOD .. " + mouse_down",
        api.dsp.focus({ workspace = "e+1" })
    )
    api.bind(
        MAIN_MOD .. " + mouse_up",
        api.dsp.focus({ workspace = "e-1" })
    )
end

-- Notifications

local function RegisterNotificationControls(api)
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

-- Hardware and media

local function RegisterHardwareControls(api)
    api.bind(
        MAIN_MOD .. " + space",
        api.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle")
    )
    api.bind(
        "XF86AudioRaiseVolume",
        api.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
        { locked = true, repeating = true }
    )
    api.bind(
        "XF86AudioLowerVolume",
        api.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
        { locked = true, repeating = true }
    )
    api.bind(
        "XF86AudioMute",
        api.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
        { locked = true }
    )
    api.bind(
        "XF86AudioMicMute",
        api.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
        { locked = true }
    )
    api.bind(
        "XF86MonBrightnessUp",
        api.dsp.exec_cmd(
            "command -v brightnessctl >/dev/null 2>&1 "
                .. "&& brightnessctl -e4 -n2 set 5%+"
        ),
        { locked = true, repeating = true }
    )
    api.bind(
        "XF86MonBrightnessDown",
        api.dsp.exec_cmd(
            "command -v brightnessctl >/dev/null 2>&1 "
                .. "&& brightnessctl -e4 -n2 set 5%-"
        ),
        { locked = true, repeating = true }
    )

    api.bind(
        "XF86AudioNext",
        api.dsp.exec_cmd("playerctl next"),
        { locked = true }
    )
    api.bind(
        "XF86AudioPause",
        api.dsp.exec_cmd("playerctl play-pause"),
        { locked = true }
    )
    api.bind(
        "XF86AudioPlay",
        api.dsp.exec_cmd("playerctl play-pause"),
        { locked = true }
    )
    api.bind(
        "XF86AudioPrev",
        api.dsp.exec_cmd("playerctl previous"),
        { locked = true }
    )
end

-- Screenshots

local function RegisterScreenshotControls(api)
    api.bind(
        "PRINT",
        api.dsp.exec_cmd("hyprshot -m region --freeze")
    )
    api.bind(
        "CTRL + PRINT",
        api.dsp.exec_cmd("hyprshot -m region --clipboard-only")
    )
    api.bind(
        "ALT + PRINT",
        api.dsp.exec_cmd("hyprshot -m window -m active --clipboard-only")
    )
end

function Controls.Register(api, workspaces, applications, windows)
    RegisterSessionControls(api)
    RegisterApplicationShortcuts(api)
    RegisterWindowControls(api, windows)
    RegisterMouseControls(api)
    RegisterWorkspaceControls(api, workspaces, applications)
    RegisterNotificationControls(api)
    RegisterHardwareControls(api)
    RegisterScreenshotControls(api)
end

return Controls
