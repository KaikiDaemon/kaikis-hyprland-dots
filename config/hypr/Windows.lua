-- Module: Windows
-- Owns generic window behavior, routing rules, game tagging, and smart floating.

local Windows = {}

-- Smart floating

local FloatingState = {
    generation = {},
}

local function Clamp(value, minimum, maximum)
    if value < minimum then
        return minimum
    end
    if value > maximum then
        return maximum
    end
    return value
end

local function ClearFloatingGeneration(address, generation)
    if FloatingState.generation[address] == generation then
        FloatingState.generation[address] = nil
    end
end

-- Edit: Manual floating uses these proportions and absolute size limits.
local function FloatingDimensions(monitor)
    local reserved = monitor.reserved or {}
    local width = monitor.width or (monitor.size and monitor.size.width) or 0
    local height = monitor.height or (monitor.size and monitor.size.height) or 0

    local work_width = math.max(
        320,
        width - (reserved.left or 0) - (reserved.right or 0)
    )
    local work_height = math.max(
        240,
        height - (reserved.top or 0) - (reserved.bottom or 0)
    )

    local maximum_width = math.max(320, math.min(1280, work_width - 80))
    local maximum_height = math.max(240, math.min(800, work_height - 80))
    local minimum_width = math.min(900, maximum_width)
    local minimum_height = math.min(540, maximum_height)

    return Clamp(
        math.floor(work_width * 0.62),
        minimum_width,
        maximum_width
    ), Clamp(
        math.floor(work_height * 0.68),
        minimum_height,
        maximum_height
    )
end

function Windows.ApplyFloatingGeometry(api, window)
    local monitor = window.monitor
        or (window.workspace and window.workspace.monitor)
        or api.get_active_monitor()
    if not monitor then
        return false
    end

    local width, height = FloatingDimensions(monitor)
    api.dispatch(api.dsp.window.resize({
        x = width,
        y = height,
        relative = false,
        window = window,
    }))
    api.dispatch(api.dsp.window.center({ window = window }))
    return true
end

local function PollForFloating(api, address, generation, attempt)
    api.timer(function()
        if FloatingState.generation[address] ~= generation then
            return
        end

        local window = api.get_window("address:" .. address)
        if not window then
            ClearFloatingGeneration(address, generation)
            return
        end

        if window.floating == true then
            Windows.ApplyFloatingGeometry(api, window)
            ClearFloatingGeneration(address, generation)
            return
        end

        if attempt < 10 then
            PollForFloating(api, address, generation, attempt + 1)
        else
            ClearFloatingGeneration(address, generation)
        end
    end, { timeout = 50, type = "oneshot" })
end

function Windows.ToggleFloating(api)
    local window = api.get_active_window()
    if not window then
        return nil
    end

    local address = window.address
    local was_floating = window.floating == true
    local result = api.dispatch(api.dsp.window.float({
        action = "toggle",
        window = window,
    }))

    if not address then
        return result
    end

    if was_floating then
        FloatingState.generation[address] = nil
        return result
    end

    FloatingState.generation[address] =
        (FloatingState.generation[address] or 0) + 1
    local generation = FloatingState.generation[address]
    PollForFloating(api, address, generation, 1)
    return result
end

-- Focused-window cursor placement

local CursorState = {
    generation = {},
}

local function SameGeometry(left, right)
    return left
        and right
        and left.x == right.x
        and left.y == right.y
        and left.width == right.width
        and left.height == right.height
end

local function WindowGeometry(window)
    if not window or not window.at or not window.size then
        return nil
    end
    if window.size.x <= 0 or window.size.y <= 0 then
        return nil
    end

    return {
        x = window.at.x,
        y = window.at.y,
        width = window.size.x,
        height = window.size.y,
    }
end

local function ClearCursorGeneration(address, generation)
    if CursorState.generation[address] == generation then
        CursorState.generation[address] = nil
    end
end

local function PollForStableFocusedGeometry(
    api,
    address,
    generation,
    attempt,
    previous,
    stable_count
)
    api.timer(function()
        if CursorState.generation[address] ~= generation then
            return
        end

        local window = api.get_window("address:" .. address)
        if not window then
            ClearCursorGeneration(address, generation)
            return
        end

        local active = api.get_active_window()
        if not active or active.address ~= address then
            if attempt < 20 then
                PollForStableFocusedGeometry(
                    api,
                    address,
                    generation,
                    attempt + 1,
                    nil,
                    0
                )
            else
                ClearCursorGeneration(address, generation)
            end
            return
        end

        local geometry = WindowGeometry(window)
        if not geometry then
            if attempt < 20 then
                PollForStableFocusedGeometry(
                    api,
                    address,
                    generation,
                    attempt + 1,
                    previous,
                    0
                )
            else
                ClearCursorGeneration(address, generation)
            end
            return
        end

        local next_stable_count = 0
        if SameGeometry(previous, geometry) then
            next_stable_count = stable_count + 1
        end

        if next_stable_count >= 2 or attempt >= 20 then
            api.dispatch(api.dsp.cursor.move({
                x = math.floor(geometry.x + (geometry.width * 0.5)),
                y = math.floor(geometry.y + (geometry.height * 0.5)),
            }))
            ClearCursorGeneration(address, generation)
            return
        end

        PollForStableFocusedGeometry(
            api,
            address,
            generation,
            attempt + 1,
            geometry,
            next_stable_count
        )
    end, { timeout = 30, type = "oneshot" })
end

local function RegisterCursorPlacement(api)
    api.on("window.open", function(window)
        if not window or not window.address then
            return
        end

        local address = window.address
        CursorState.generation[address] =
            (CursorState.generation[address] or 0) + 1
        local generation = CursorState.generation[address]

        PollForStableFocusedGeometry(
            api,
            address,
            generation,
            1,
            nil,
            0
        )
    end)

    api.on("window.close", function(window)
        if window and window.address then
            CursorState.generation[window.address] = nil
        end
    end)
end

-- Static window rules

local function ApplyRoutingRules(api)
    api.window_rule({
        name = "route-code-to-code-workspace",
        match = { initial_class = "^(Code|code-oss)$" },
        workspace = "name:CODE",
        tile = true,
    })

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

local function ApplyCompatibilityRules(api)
    -- Static event suppression must use properties available when a window opens.
    api.window_rule({
        name = "suppress-maximize-events-except-games",
        match = {
            initial_class = "negative:^(Minecraft.*|steam_app_[0-9]+)$",
        },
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

-- Edit: Add only captured, stable game class rules here.
local function ApplyGameRules(api)
    api.window_rule({
        name = "mark-minecraft-as-game-content",
        match = {
            initial_class = "^Minecraft.*$",
            xwayland = true,
        },
        content = "game",
    })

    api.window_rule({
        name = "mark-standard-steam-games-as-game-content",
        match = {
            initial_class = "^steam_app_[0-9]+$",
            xwayland = true,
        },
        content = "game",
    })
end

function Windows.Apply(api)
    RegisterCursorPlacement(api)
    ApplyRoutingRules(api)
    ApplyCompatibilityRules(api)
    ApplyGameRules(api)
end

return Windows
