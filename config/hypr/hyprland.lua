-- Hyprland configuration entry point.
-- Module order is explicit because later services depend on earlier policy.

local Session = require("Session")
local Desktop = require("Desktop")
local Workspaces = require("Workspaces")
local Windows = require("Windows")
local Applications = require("Applications")
local Controls = require("Controls")

-- Preserve the tested registration order while grouping related code.
Session.ApplyEnvironment(hl)
Desktop.Apply(hl)
Workspaces.ApplyLayouts(hl)
Windows.Apply(hl)
Applications.RegisterSteam(hl, Windows)
Workspaces.ApplyTopology(hl)
Session.RegisterStartup(hl)
Applications.RegisterSpecial(hl)
Controls.Register(hl, Workspaces, Applications, Windows)
