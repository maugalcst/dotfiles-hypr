-- Antes: $mainMod, $terminal, $shots (variables de hyprlang)
-- Ahora: variables locales de Lua; se concatenan con ..
local mainMod  = "SUPER"
local terminal = "kitty"
local shots    = os.getenv("HOME") .. "/capturas"

local bind = hl.bind
local exec = hl.dsp.exec_cmd
local M = mainMod .. " + "

-- Apps
bind(M .. "Return",       exec(terminal))
bind(M .. "Q",            hl.dsp.window.close())
bind(M .. "SHIFT + CTRL + M", hl.dsp.exit())
bind(M .. "E",            exec("nemo"))
bind(M .. "SHIFT + E",    exec("kitty -e yazi"))
bind(M .. "R",            exec("~/.config/hypr/scripts/launcher.sh"))
bind(M .. "Z",            exec("zen"))
bind(M .. "F",            hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
bind(M .. "V",            exec("~/.config/hypr/scripts/float-center.sh"))
bind(M .. "SHIFT + V",    exec("~/.config/hypr/scripts/clipboard.sh"))
bind(M .. "SHIFT + C",    exec("hyprpicker -a && notify-send -u low \"color\" \"$(wl-paste)\""))
bind(M .. "P",            hl.dsp.window.pseudo())
bind(M .. "SHIFT + P",    exec("~/.config/hypr/scripts/monitor-menu.sh"))

-- Navegación (focus) y mover ventanas, generados con un loop
local dirs = { "left", "right", "up", "down" }
for _, d in ipairs(dirs) do
    bind(M .. d,             hl.dsp.focus({ direction = d }))
    bind(M .. "SHIFT + " .. d, hl.dsp.window.move({ direction = d }))
end
bind(M .. "ALT + up",   hl.dsp.focus({ monitor = "HDMI-A-1" }))
bind(M .. "ALT + down", hl.dsp.focus({ monitor = "eDP-1" }))

-- Redimensionar (antes binde -> ahora flag repeating)
local step = 50
local resize = {
    right = {  step, 0 },
    left  = { -step, 0 },
    up    = { 0, -step },
    down  = { 0,  step },
}
for key, xy in pairs(resize) do
    bind(M .. "CTRL + " .. key,
        hl.dsp.window.resize({ x = xy[1], y = xy[2], relative = true }),
        { repeating = true })
end

-- Workspaces 1-5
for i = 1, 5 do
    bind(M .. i,              hl.dsp.focus({ workspace = i }))
    bind(M .. "SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end
bind(M .. "ALT + left",  hl.dsp.focus({ workspace = "e-1" }))
bind(M .. "ALT + right", hl.dsp.focus({ workspace = "e+1" }))

-- Scratchpad
bind(M .. "S",         hl.dsp.workspace.toggle_special("magic"))
bind(M .. "SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Mouse (antes bindm -> ahora flag mouse)
bind(M .. "mouse:272", hl.dsp.window.drag(),   { mouse = true })
bind(M .. "mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Screenshots
local function shot(args, msg)
    return exec("hyprshot " .. args ..
        ' && notify-send "󰄀 Screenshot" "' .. msg .. '" -u low')
end
bind("Print",         shot("-z -m region -o " .. shots,          "Región guardada"))
bind("SHIFT + Print", shot("-z -m region --clipboard-only",      "Copiado al portapapeles"))
bind("CTRL + Print",  shot("-m active -m output -o " .. shots,   "Monitor guardado"))
bind("ALT + Print",   shot("-m active -m window -o " .. shots,   "Ventana guardada"))

-- Hardware
local tink = " && paplay ~/.config/sounds/tink.aiff"
bind("XF86AudioRaiseVolume",  exec("swayosd-client --output-volume raise" .. tink))
bind("XF86AudioLowerVolume",  exec("swayosd-client --output-volume lower" .. tink))
bind("XF86AudioMute",         exec("swayosd-client --output-volume mute-toggle"))
bind("XF86MonBrightnessUp",   exec("swayosd-client --brightness raise" .. tink))
bind("XF86MonBrightnessDown", exec("swayosd-client --brightness lower" .. tink))

-- Utilidades
bind(M .. "SHIFT + R", exec("hyprctl reload"))
bind(M .. "Escape",    exec("wlogout --protocol layer-shell"))
bind(M .. "L",         exec("hyprlock"))
bind(M .. "Space",     exec("cliphist list | rofi -dmenu | cliphist decode | wl-copy"))
bind(M .. "SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
bind(M .. "W",         exec("~/.config/hypr/scripts/wallpicker.sh"))
bind(M .. "SHIFT + W", exec("~/.config/hypr/scripts/anipicker.sh"))
bind(M .. "N",            exec("~/.config/hypr/scripts/notif-history.sh"))
bind(M .. "B",            exec("~/.config/hypr/scripts/bt-menu.sh"))
