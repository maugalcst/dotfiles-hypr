-- ~/.config/hypr/hyprland.lua
-- Punto de entrada. Cada require() es un scope aparte:
-- si un módulo falla, los demás siguen cargando.
-- Errores: hyprctl configerrors

require("modules/env")
require("modules/monitors")
require("modules/input")
require("modules/looks")
require("modules/animations")
require("modules/workspaces")
require("modules/autostart")
require("modules/keybinds")
require("modules/rules")
