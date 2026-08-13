-- Module: Applications
-- Owns Steam client windows and persistent special-workspace applications.

local Applications = {}

local function Lower(value)
    if type(value) ~= "string" then
        return ""
    end
    return string.lower(value)
end

-- Steam client windows

local SteamState = {
    pending = {},
}

local function ProcessComm(pid)
    pid = tonumber(pid)
    if not pid or pid <= 0 then
        return ""
    end

    local handle = io.open("/proc/" .. tostring(pid) .. "/comm", "r")
    if not handle then
        return ""
    end

    local value = handle:read("*l") or ""
    handle:close()
    return Lower(value)
end

local function IsSteamClass(window)
    if not window then
        return false
    end

    return Lower(window.initial_class) == "steam"
        or Lower(window.class) == "steam"
end

local function SteamTitle(window)
    if not window then
        return ""
    end

    local initial_title = window.initial_title or ""
    if initial_title ~= "" then
        return initial_title
    end

    return window.title or ""
end

local function IsManagedSteamPopup(window)
    if not IsSteamClass(window)
        or ProcessComm(window.pid) ~= "steamwebhelper" then
        return false
    end

    local title = SteamTitle(window)
    return title ~= "" and title ~= "Steam"
end

local function ApplySteamGeometry(api, windows, address, entry)
    local window = api.get_window("address:" .. address)
    if not window
        or SteamState.pending[address] ~= entry
        or not IsManagedSteamPopup(window)
        or window.floating ~= true then
        return false
    end

    windows.ApplyFloatingGeometry(api, window)
    SteamState.pending[address] = nil
    return true
end

local function PollForSteamFloating(api, windows, address, entry, attempt)
    api.timer(function()
        if SteamState.pending[address] ~= entry then
            return
        end

        if ApplySteamGeometry(api, windows, address, entry) then
            return
        end

        local window = api.get_window("address:" .. address)
        if not window or not IsManagedSteamPopup(window) then
            SteamState.pending[address] = nil
            return
        end

        if attempt < 10 then
            PollForSteamFloating(api, windows, address, entry, attempt + 1)
        else
            SteamState.pending[address] = nil
        end
    end, { timeout = 50, type = "oneshot" })
end

local function ConsiderSteamWindow(api, windows, window)
    if not IsManagedSteamPopup(window) then
        return
    end

    local address = window.address
    if not address then
        return
    end

    local existing = SteamState.pending[address]
    if window.floating == true then
        -- Share one geometry poll across repeated title and class events.
        if not existing then
            existing = { geometry_polling = false }
            SteamState.pending[address] = existing
        end

        if not existing.geometry_polling then
            existing.geometry_polling = true
            PollForSteamFloating(api, windows, address, existing, 1)
        end
        return
    end

    if existing then
        return
    end

    local entry = { geometry_polling = false }
    SteamState.pending[address] = entry

    -- Fallback for windows whose useful identity was unavailable at map time.
    api.timer(function()
        if SteamState.pending[address] ~= entry then
            return
        end

        local current = api.get_window("address:" .. address)
        if not current or not IsManagedSteamPopup(current) then
            SteamState.pending[address] = nil
            return
        end

        if current.floating == true then
            entry.geometry_polling = true
            PollForSteamFloating(api, windows, address, entry, 1)
            return
        end

        entry.geometry_polling = true
        api.dispatch(api.dsp.window.float({
            action = "enable",
            window = current,
        }))
        PollForSteamFloating(api, windows, address, entry, 1)
    end, { timeout = 100, type = "oneshot" })
end

function Applications.RegisterSteam(api, windows)
    api.window_rule({
        name = "tile-main-steam-client",
        match = {
            initial_class = "^(steam|Steam)$",
            initial_title = "^Steam$",
        },
        tile = true,
    })

    -- Titled secondary windows float before entering the tiled layout.
    api.window_rule({
        name = "float-titled-secondary-steam-windows-at-open",
        match = {
            initial_class = "^(steam|Steam)$",
            initial_title = "negative:^(Steam)?$",
            xwayland = true,
        },
        float = true,
    })

    api.on("window.open", function(window)
        ConsiderSteamWindow(api, windows, window)
    end)
    api.on("window.title", function(window)
        ConsiderSteamWindow(api, windows, window)
    end)
    api.on("window.class", function(window)
        ConsiderSteamWindow(api, windows, window)
    end)

    -- Apply the same policy once to windows already mapped during a reload.
    api.timer(function()
        for _, window in ipairs(api.get_windows({ mapped = true })) do
            ConsiderSteamWindow(api, windows, window)
        end
    end, { timeout = 150, type = "oneshot" })

    api.on("window.close", function(window)
        if window and window.address then
            SteamState.pending[window.address] = nil
        end
    end)
end

-- Persistent special-workspace applications

-- Edit: Application command, special workspace, and accepted window classes.
local SPECIAL_APPLICATIONS = {
    discord = {
        name = "discord",
        workspace = "special:discord",
        command = "discord",
        classes = { discord = true },
    },
    spotify = {
        name = "spotify",
        workspace = "special:spotify",
        command = "spotify-launcher",
        classes = { spotify = true },
    },
}

local SPECIAL_APPLICATION_ORDER = {
    SPECIAL_APPLICATIONS.discord,
    SPECIAL_APPLICATIONS.spotify,
}

local SpecialState = {}
for _, application in ipairs(SPECIAL_APPLICATION_ORDER) do
    SpecialState[application.name] = {
        restore_generation = 0,
        restore_pending = false,
        close_generation = 0,
        show_generation = 0,
        restore_monitor = nil,
    }
end

local function WorkspaceName(workspace)
    if not workspace then
        return ""
    end
    return workspace.config_name or workspace.name or ""
end

local function IsApplicationWorkspace(application, workspace)
    local name = WorkspaceName(workspace)
    return name == application.workspace or name == application.name
end

local function MonitorIdentity(monitor)
    if not monitor then
        return nil
    end
    return monitor.name or monitor.id
end

local function ResolveMonitor(api, identity)
    if identity ~= nil then
        for _, monitor in ipairs(api.get_monitors()) do
            if monitor.name == identity or monitor.id == identity then
                return monitor
            end
        end
    end

    return api.get_active_monitor()
end

local function MonitorShowsApplication(application, monitor)
    return monitor ~= nil
        and IsApplicationWorkspace(
            application,
            monitor.active_special_workspace
        )
end

local function IsApplicationWindow(application, window)
    if not window then
        return false
    end

    return application.classes[Lower(window.initial_class)] == true
        or application.classes[Lower(window.class)] == true
end

local function FindApplicationWindow(api, application)
    local fallback = nil

    for _, window in ipairs(api.get_windows({ mapped = true })) do
        if IsApplicationWindow(application, window) then
            if IsApplicationWorkspace(application, window.workspace) then
                return window
            end
            fallback = fallback or window
        end
    end

    return fallback
end

local function HideApplicationWorkspace(api, application)
    local hidden = false

    for _, monitor in ipairs(api.get_monitors()) do
        if IsApplicationWorkspace(
            application,
            monitor.active_special_workspace
        ) then
            monitor:set_special_workspace({})
            hidden = true
        end
    end

    return hidden
end

local function ShowApplicationOnMonitor(
    api,
    application,
    window,
    monitor_identity
)
    local monitor = ResolveMonitor(api, monitor_identity)
    if not monitor then
        return false
    end

    -- Hyprland moves an active special workspace and its windows when another
    -- monitor opens it, so the focused monitor is the only placement input.
    monitor:set_special_workspace({ workspace = application.workspace })
    api.dispatch(api.dsp.focus({ window = window }))
    return true
end

local function PollForMovedWindow(
    api,
    application,
    address,
    monitor_identity,
    generation,
    attempt
)
    api.timer(function()
        local state = SpecialState[application.name]
        if state.show_generation ~= generation then
            return
        end

        local window = api.get_window("address:" .. address)
        if not window then
            return
        end

        if IsApplicationWorkspace(application, window.workspace) then
            ShowApplicationOnMonitor(
                api,
                application,
                window,
                monitor_identity
            )
            return
        end

        if attempt < 20 then
            PollForMovedWindow(
                api,
                application,
                address,
                monitor_identity,
                generation,
                attempt + 1
            )
        else
            api.exec_cmd(
                "notify-send -u critical 'Special application' "
                    .. "'Could not move "
                    .. application.name
                    .. " to its special workspace.'"
            )
        end
    end, { timeout = 100, type = "oneshot" })
end

local function ShowApplicationWindow(
    api,
    application,
    window,
    monitor_identity
)
    if not window or not window.address then
        return false
    end

    local workspace = window.workspace
    if not IsApplicationWorkspace(application, workspace) then
        local state = SpecialState[application.name]
        state.show_generation = state.show_generation + 1
        local generation = state.show_generation
        local address = window.address

        api.dispatch(api.dsp.window.move({
            workspace = application.workspace,
            follow = false,
            window = window,
        }))
        PollForMovedWindow(
            api,
            application,
            address,
            monitor_identity,
            generation,
            1
        )
        return true
    end

    return ShowApplicationOnMonitor(
        api,
        application,
        window,
        monitor_identity
    )
end

local function PollForRestore(
    api,
    application,
    monitor_identity,
    generation,
    attempt
)
    api.timer(function()
        local state = SpecialState[application.name]
        if generation ~= state.restore_generation or not state.restore_pending then
            return
        end

        local window = FindApplicationWindow(api, application)
        if window then
            state.restore_pending = false
            state.restore_monitor = nil
            ShowApplicationWindow(
                api,
                application,
                window,
                monitor_identity
            )
            return
        end

        if attempt >= 80 then
            state.restore_pending = false
            state.restore_monitor = nil
            api.exec_cmd(
                "notify-send -u critical 'Special application' 'Could not restore "
                    .. application.name
                    .. ".'"
            )
            return
        end

        PollForRestore(
            api,
            application,
            monitor_identity,
            generation,
            attempt + 1
        )
    end, { timeout = 250, type = "oneshot" })
end

local function BeginRestore(api, application, monitor_identity)
    HideApplicationWorkspace(api, application)

    local state = SpecialState[application.name]
    state.restore_generation = state.restore_generation + 1
    local generation = state.restore_generation
    state.restore_pending = true
    state.restore_monitor = monitor_identity

    api.exec_cmd(application.command)
    PollForRestore(
        api,
        application,
        monitor_identity,
        generation,
        1
    )
end

local function ToggleApplication(api, application)
    local target_monitor = api.get_active_monitor()
    local monitor_identity = MonitorIdentity(target_monitor)
    if not target_monitor or monitor_identity == nil then
        api.exec_cmd(
            "notify-send -u critical 'Special application' "
                .. "'Cannot show "
                .. application.name
                .. ": no active monitor.'"
        )
        return
    end

    local window = FindApplicationWindow(api, application)
    if not window then
        BeginRestore(api, application, monitor_identity)
        return
    end

    if MonitorShowsApplication(application, target_monitor) then
        target_monitor:set_special_workspace({})
    else
        ShowApplicationWindow(
            api,
            application,
            window,
            monitor_identity
        )
    end
end

local function PollForCloseCleanup(api, application, generation, attempt)
    api.timer(function()
        local state = SpecialState[application.name]
        if generation ~= state.close_generation then
            return
        end

        if not FindApplicationWindow(api, application) then
            state.restore_pending = false
            state.restore_monitor = nil
            state.restore_generation = state.restore_generation + 1
            state.show_generation = state.show_generation + 1
            HideApplicationWorkspace(api, application)
            return
        end

        if attempt < 30 then
            PollForCloseCleanup(api, application, generation, attempt + 1)
        end
    end, { timeout = 100, type = "oneshot" })
end

local function ScheduleCloseCleanup(api, application)
    local state = SpecialState[application.name]
    state.close_generation = state.close_generation + 1
    PollForCloseCleanup(api, application, state.close_generation, 1)
end

function Applications.RegisterSpecial(api)
    api.on("window.open", function(window)
        for _, application in ipairs(SPECIAL_APPLICATION_ORDER) do
            local state = SpecialState[application.name]
            if state.restore_pending
                and IsApplicationWindow(application, window) then
                local pending_application = application
                local pending_state = state
                local generation = pending_state.restore_generation
                local monitor_identity = pending_state.restore_monitor

                api.timer(function()
                    if generation ~= pending_state.restore_generation
                        or not pending_state.restore_pending then
                        return
                    end

                    local restored = FindApplicationWindow(
                        api,
                        pending_application
                    )
                    if restored then
                        pending_state.restore_pending = false
                        pending_state.restore_monitor = nil
                        ShowApplicationWindow(
                            api,
                            pending_application,
                            restored,
                            monitor_identity
                        )
                    end
                end, { timeout = 120, type = "oneshot" })
                return
            end
        end
    end)

    api.on("window.close", function(window)
        for _, application in ipairs(SPECIAL_APPLICATION_ORDER) do
            if IsApplicationWindow(application, window) then
                ScheduleCloseCleanup(api, application)
                return
            end
        end
    end)
end

function Applications.ToggleDiscord(api)
    ToggleApplication(api, SPECIAL_APPLICATIONS.discord)
end

function Applications.ToggleSpotify(api)
    ToggleApplication(api, SPECIAL_APPLICATIONS.spotify)
end

return Applications
