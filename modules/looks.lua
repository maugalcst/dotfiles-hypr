-- Colores de pywal.
-- Antes: source = ~/.cache/wal/colors-hyprland.conf
-- Lua no puede hacer "source" de un .conf, así que leemos ese mismo
-- archivo y extraemos las líneas "$nombre = valor". Así tu template
-- de pywal sigue funcionando igual.
local function wal_colors()
    local colors = {}
    local path = os.getenv("HOME") .. "/.cache/wal/colors-hyprland.conf"
    local f = io.open(path, "r")
    if not f then return colors end
    for line in f:lines() do
        local name, value = line:match("^%s*%$([%w_]+)%s*=%s*(%S+)")
        if name then colors[name] = value end
    end
    f:close()
    return colors
end

local c = wal_colors()
-- Respaldo por si no existe el archivo de pywal
local fg = c.foreground or "rgb(c5c8c6)"
local bg = c.background or "rgb(1d1f21)"

hl.config({
    general = {
        border_size = 1,
        col = {
            active_border = fg,
            inactive_border = bg,
        },
        gaps_in = 5,
        gaps_out = 10,
        resize_on_border = true,
        extend_border_grab_area = 15,
        hover_icon_on_border = true,
    },

    decoration = {
        rounding = 2,
        active_opacity = 1.0,
        inactive_opacity = 0.85,
        blur = {
            enabled = true,
            size = 6,
            passes = 3,
            new_optimizations = true,
        },
        shadow = {
            enabled = false,
        },
    },
})
