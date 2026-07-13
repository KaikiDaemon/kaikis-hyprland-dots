-- Kaiki's Hyprland Lua config.
-- File: AutoStart.lua
-- Purpose: Starts Kaiki's selected desktop services and apps when Hyprland starts.
-- Organized into labeled sections with short comments for readability.

-- # HYPRPAPER PATH REPAIR #
-- Keep repository-managed wallpaper paths aligned with the active user's home.
local function resolve_account_home()
    -- Prefer the location of this config file. This remains correct even when
    -- a wrapper launches Hyprland with an overridden HOME environment variable.
    local source = debug.getinfo(1, "S").source
    if source and source:sub(1, 1) == "@" then
        local script_path = source:sub(2)
        local home = script_path:match("^(.*)/%.config/hypr/AutoStart%.lua$")
        if home and home ~= "" then
            return home
        end
    end

    -- Fall back to the system account database rather than trusting $HOME.
    local user = os.getenv("USER")
    if user and user ~= "" then
        local command = "getent passwd " ..
            string.format("%q", user) ..
            " 2>/dev/null"
        local process = io.popen(command, "r")
        if process then
            local entry = process:read("*l")
            process:close()

            if entry then
                local home = entry:match(
                    "^[^:]*:[^:]*:[^:]*:[^:]*:[^:]*:([^:]+):"
                )
                if home and home ~= "" then
                    return home
                end
            end
        end
    end

    return nil
end

local function repair_hyprpaper_paths()
    local home = resolve_account_home()
    if not home then
        return false, "unable to resolve the account home directory"
    end

    local config_path = home .. "/.config/hypr/hyprpaper.conf"
    local config_file, read_error = io.open(config_path, "r")
    if not config_file then
        return false, "cannot read " .. config_path .. ": " .. tostring(read_error)
    end

    local contents = config_file:read("*a")
    config_file:close()

    local expected_prefix = home .. "/.config/hypr/wallpaper/"
    local updated, replacements = contents:gsub(
        "/home/[^/%s]+/%.config/hypr/wallpaper/",
        expected_prefix
    )

    if replacements == 0 or updated == contents then
        return true, "hyprpaper wallpaper paths already match " .. home
    end

    local temporary_path = config_path .. ".tmp"
    local temporary_file, write_error = io.open(temporary_path, "w")
    if not temporary_file then
        return false, "cannot write " .. temporary_path .. ": " .. tostring(write_error)
    end

    local write_ok, result = temporary_file:write(updated)
    if not write_ok then
        temporary_file:close()
        os.remove(temporary_path)
        return false, "cannot update " .. temporary_path .. ": " .. tostring(result)
    end

    local close_ok, close_error = temporary_file:close()
    if not close_ok then
        os.remove(temporary_path)
        return false, "cannot close " .. temporary_path .. ": " .. tostring(close_error)
    end

    local rename_ok, rename_error = os.rename(temporary_path, config_path)
    if not rename_ok then
        os.remove(temporary_path)
        return false, "cannot replace " .. config_path .. ": " .. tostring(rename_error)
    end

    return true, "repaired " .. tostring(replacements) .. " hyprpaper wallpaper paths"
end

-- Permit safe validation without requiring Hyprland's Lua runtime.
if arg and arg[1] == "--repair-hyprpaper-paths" then
    local ok, message = repair_hyprpaper_paths()
    io.write((ok and "PASS: " or "ERROR: ") .. message .. "\n")
    if not ok then
        os.exit(1)
    end
    return
end


-- Load optional machine-local startup commands.
-- AutoStart.local.lua is excluded from the public repository.
local function load_local_startup()
    local source = debug.getinfo(1, "S").source
    if not source or source:sub(1, 1) ~= "@" then
        return
    end

    local directory = source:sub(2):match("^(.*)/AutoStart%%.lua$")
    if not directory then
        return
    end

    local local_path = directory .. "/AutoStart.local.lua"
    local file = io.open(local_path, "r")
    if not file then
        return
    end
    file:close()

    local loaded, load_error = pcall(dofile, local_path)
    if not loaded then
        io.stderr:write(
            "Failed to load local startup config: " ..
            tostring(load_error) .. "\n"
        )
    end
end

load_local_startup()

-- # HYPRLAND STARTUP #
-- Run these commands once Hyprland starts.
hl.on("hyprland.start", function ()
    -- Repair machine-specific wallpaper paths before Hyprpaper starts.
    local paths_ok, paths_message = repair_hyprpaper_paths()
    if not paths_ok then
        io.stderr:write("Hyprpaper path repair failed: " .. paths_message .. "\n")
    end

    -- Start user desktop apps without spawning duplicates.
    hl.exec_cmd("pgrep -x waybar >/dev/null || waybar")
    hl.exec_cmd("pgrep -x hyprpaper >/dev/null || hyprpaper")
    hl.exec_cmd("pgrep -x protonvpn-app >/dev/null || protonvpn-app")
    hl.exec_cmd("pgrep -x Discord >/dev/null || discord --start-minimized")
    hl.exec_cmd("pgrep -x spotify >/dev/null || spotify-launcher -- --start-minimized")

    -- Apply desktop and session integration settings.
    hl.exec_cmd("xdg-settings set default-web-browser librewolf.desktop")
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
end)
