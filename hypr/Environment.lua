-- Portable cursor defaults plus optional machine-specific environment values.
local ok, local_config = pcall(require, "Local")
if not ok or type(local_config) ~= "table" then
    local_config = {}
end

local values = {
    { "XCURSOR_SIZE", "24" },
    { "HYPRCURSOR_SIZE", "24" },
}
for _, item in ipairs(local_config.environment or {}) do
    table.insert(values, item)
end
for _, item in ipairs(values) do
    hl.env(item[1], item[2])
end
