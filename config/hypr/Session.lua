-- Module: Session
-- Owns session environment and guarded startup commands.

local Session = {}

-- Edit: Cursor size and GPU-specific environment values.
local ENVIRONMENT = {
    { "XCURSOR_SIZE", "24" },
    { "HYPRCURSOR_SIZE", "24" },
    { "LIBVA_DRIVER_NAME", "nvidia" },
    { "__GLX_VENDOR_LIBRARY_NAME", "nvidia" },
}

-- Edit: Add startup commands here and keep a duplicate guard when practical.
local STARTUP_COMMANDS = {
    "pgrep -x waybar >/dev/null || waybar",
    "command -v protonvpn-app >/dev/null 2>&1 "
        .. "&& (pgrep -x protonvpn-app >/dev/null || protonvpn-app)",
    "pgrep -x discord >/dev/null || discord",
    "pgrep -x spotify >/dev/null || spotify-launcher",
}

function Session.ApplyEnvironment(api)
    for _, item in ipairs(ENVIRONMENT) do
        api.env(item[1], item[2])
    end
end

function Session.RegisterStartup(api)
    api.on("hyprland.start", function()
        -- Publish Wayland desktop values before D-Bus or systemd activation.
        api.exec_cmd(
            "systemctl --user import-environment "
                .. "WAYLAND_DISPLAY XDG_CURRENT_DESKTOP "
                .. "HYPRLAND_INSTANCE_SIGNATURE"
        )
        api.exec_cmd(
            "dbus-update-activation-environment --systemd "
                .. "WAYLAND_DISPLAY XDG_CURRENT_DESKTOP "
                .. "HYPRLAND_INSTANCE_SIGNATURE"
        )

        for _, command in ipairs(STARTUP_COMMANDS) do
            api.exec_cmd(command)
        end
    end)
end

return Session
