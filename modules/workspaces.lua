-- Una tabla de datos + un loop, en vez de 5 líneas repetidas
local workspaces = {
    { id = "1", name = "hermes", monitor = "HDMI-A-1" },
    { id = "2", name = "atlas",  monitor = "HDMI-A-1" },
    { id = "3", name = "nyx",    monitor = "HDMI-A-1" },
    { id = "4", name = "aion",   monitor = "HDMI-A-1" },
    { id = "5", name = "nous",   monitor = "eDP-1" },
}

for _, ws in ipairs(workspaces) do
    hl.workspace_rule({
        workspace = ws.id,
        default_name = ws.name,
        monitor = ws.monitor,
        persistent = true,
    })
end
