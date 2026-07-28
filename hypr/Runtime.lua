-- Session startup and workspace layout cycling.
local Runtime = {}

local ok, local_config = pcall(require, "Local")
if not ok or type(local_config) ~= "table" then
    local_config = {}
end

local STARTUP_COMMANDS = {
    "pgrep -x waybar >/dev/null || waybar",
    "pgrep -x hyprpaper >/dev/null || hyprpaper",
}
if local_config.wallpaper_enabled then
    table.insert(STARTUP_COMMANDS, [[sh -c '. "$HOME/.config/hypr/wallpaper-switcher.env" 2>/dev/null || :; exec "$HOME/.config/hypr/wallpaper-switcher.py" startup']])
end
for _, command in ipairs(local_config.startup_commands or {}) do
    table.insert(STARTUP_COMMANDS, command)
end

local LAYOUTS = { "scrolling", "master", "dwindle" }

local function next_layout(current_layout)
    for index, layout in ipairs(LAYOUTS) do
        if layout == current_layout then
            return LAYOUTS[(index % #LAYOUTS) + 1]
        end
    end
    return LAYOUTS[1]
end

function Runtime.cycle_workspace_layout(api)
    local monitor = api.get_active_monitor()
    local workspace = monitor and (monitor.active_special_workspace or monitor.active_workspace)
    if not workspace then
        api.exec_cmd("notify-send -u critical 'Workspace layout' 'Cannot change layout: no active workspace.'")
        return false
    end
    local layout = next_layout(workspace.tiled_layout)
    local target = workspace.config_name
    if not target or target == "" then
        api.exec_cmd("notify-send -u critical 'Workspace layout' 'Cannot change layout: active workspace has no configuration name.'")
        return false
    end
    local subject = workspace.special and "special workspace" or "workspace"
    api.workspace_rule({ workspace = tostring(target), layout = layout })
    api.exec_cmd("notify-send -u low 'Workspace layout' 'Changed " .. subject .. " layout to " .. layout .. ".'")
    return true
end

function Runtime.register(api)
    api.on("hyprland.start", function()
        for _, command in ipairs(STARTUP_COMMANDS) do
            api.exec_cmd(command)
        end
        api.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    end)
end

return Runtime
