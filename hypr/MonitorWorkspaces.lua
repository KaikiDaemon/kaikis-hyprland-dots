-- Portable workspace defaults plus optional local output placement.
local MonitorWorkspaces = {}

local ok, local_config = pcall(require, "Local")
if not ok or type(local_config) ~= "table" then
    local_config = {}
end

local WORKSPACES = {}
for workspace = 1, 9 do
    table.insert(WORKSPACES, { workspace = tostring(workspace), persistent = true })
end
table.insert(WORKSPACES, { workspace = "name:CODE", layout = "master" })
table.insert(WORKSPACES, { workspace = "special:scratchpad" })
if local_config.enable_media_special_workspaces then
    table.insert(WORKSPACES, { workspace = "special:discord" })
    table.insert(WORKSPACES, { workspace = "special:spotify" })
end

function MonitorWorkspaces.apply(api)
    for _, monitor in ipairs(local_config.monitors or {}) do
        api.monitor(monitor)
    end
    for _, workspace in ipairs(WORKSPACES) do
        api.workspace_rule(workspace)
    end
    -- Local rules are last so they can add monitor affinity or override defaults.
    for _, workspace in ipairs(local_config.workspaces or {}) do
        api.workspace_rule(workspace)
    end
end

return MonitorWorkspaces
