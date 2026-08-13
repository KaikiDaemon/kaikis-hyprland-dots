-- Module: Workspaces
-- Owns layouts, monitor topology, workspace placement, and layout cycling.

local Workspaces = {}

-- Edit: Super+Tab cycles layouts in this order.
local LAYOUT_CYCLE = { "scrolling", "master", "dwindle" }

-- Edit: Physical outputs, modes, positions, and scale.
local MONITORS = {
    { output = "DP-2", mode = "1920x1080@144", position = "0x0", scale = "1" },
    { output = "DP-1", mode = "1920x1080@144", position = "1920x0", scale = "1" },
    { output = "HDMI-A-1", mode = "1360x768@60", position = "1240x-768", scale = "1" },
}

-- Edit: Workspace-to-monitor assignments and persistent workspaces.
local WORKSPACE_RULES = {
    { workspace = "1", monitor = "DP-2", default = true, persistent = true },
    { workspace = "2", monitor = "DP-2", persistent = true },
    { workspace = "3", monitor = "DP-2", persistent = true },
    { workspace = "4", monitor = "DP-1", persistent = true },
    { workspace = "5", monitor = "DP-1", persistent = true },
    { workspace = "6", monitor = "DP-1", persistent = true },
    { workspace = "7", monitor = "HDMI-A-1", persistent = true },
    { workspace = "8", monitor = "HDMI-A-1", persistent = true },
    { workspace = "9", monitor = "HDMI-A-1", persistent = true },
    { workspace = "name:CODE", monitor = "DP-2", layout = "master" },
}

local function NextLayout(current_layout)
    for index, layout in ipairs(LAYOUT_CYCLE) do
        if layout == current_layout then
            return LAYOUT_CYCLE[(index % #LAYOUT_CYCLE) + 1]
        end
    end
    return LAYOUT_CYCLE[1]
end

function Workspaces.ApplyLayouts(api)
    api.config({
        general = {
            layout = "dwindle",
        },
    })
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
            orientation = "left",
            mfact = 0.55,
            new_status = "slave",
        },
    })
end

function Workspaces.ApplyTopology(api)
    for _, monitor in ipairs(MONITORS) do
        api.monitor(monitor)
    end

    for _, rule in ipairs(WORKSPACE_RULES) do
        api.workspace_rule(rule)
    end
end

function Workspaces.CycleLayout(api)
    local monitor = api.get_active_monitor()
    local workspace = monitor
        and (monitor.active_special_workspace or monitor.active_workspace)

    if not workspace then
        api.exec_cmd(
            "notify-send -u critical 'Workspace layout' "
                .. "'Cannot change layout: no active workspace.'"
        )
        return false
    end

    local target = workspace.config_name
    if not target or target == "" then
        api.exec_cmd(
            "notify-send -u critical 'Workspace layout' "
                .. "'Cannot change layout: active workspace has no configuration name.'"
        )
        return false
    end

    local layout = NextLayout(workspace.tiled_layout)
    local subject = workspace.special and "special workspace" or "workspace"

    api.workspace_rule({ workspace = tostring(target), layout = layout })
    api.exec_cmd(
        "notify-send -u low 'Workspace layout' 'Changed "
            .. subject
            .. " layout to "
            .. layout
            .. ".'"
    )
    return true
end

return Workspaces
