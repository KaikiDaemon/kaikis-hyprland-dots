local repo = assert(arg[1], "repository path argument is required")
local Session = dofile(repo .. "/config/hypr/Session.lua")

local event_name
local startup_callback
local commands = {}
local api = {
    on = function(name, callback)
        event_name = name
        startup_callback = callback
    end,
    exec_cmd = function(command)
        table.insert(commands, command)
    end,
}

Session.RegisterStartup(api)
assert(event_name == "hyprland.start", "startup callback must use hyprland.start")
assert(type(startup_callback) == "function", "startup callback was not registered")
startup_callback()

assert(
    commands[1]
        and commands[1]:find("systemctl --user import-environment", 1, true),
    "systemd user environment import must run first"
)
assert(
    commands[1]:find("HYPRLAND_INSTANCE_SIGNATURE", 1, true),
    "systemd user environment import is missing HYPRLAND_INSTANCE_SIGNATURE"
)
assert(
    commands[2]
        and commands[2]:find(
            "dbus-update-activation-environment --systemd",
            1,
            true
        ),
    "D-Bus activation environment import must run second"
)
assert(
    commands[2]:find("HYPRLAND_INSTANCE_SIGNATURE", 1, true),
    "D-Bus activation import is missing HYPRLAND_INSTANCE_SIGNATURE"
)

print("session_environment_import_test=passed")
