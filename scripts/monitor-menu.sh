#!/usr/bin/env bash
# Menú rápido de monitores (estilo Win+P)
INT="eDP-1"
EXT="HDMI-A-1"
LAPTOP='mode = "2880x1920@120", position = "0x0", scale = 2'
EXTMODE='mode = "1920x1080@144", position = "-240x-1080", scale = 1'

ev() { hyprctl eval "$1" >/dev/null; }

if ! hyprctl monitors all -j | jq -e ".[] | select(.name == \"$EXT\")" >/dev/null; then
    notify-send -u low "monitores" "no hay monitor externo conectado"
    exit 0
fi

choice=$(printf "󰍺  extender\n󰍹  duplicar\n󰌢  solo laptop\n󰍹  solo externo\n  configurar…" \
    | rofi -dmenu -i -p "  pantalla")

case "$choice" in
    *extender)
        ev "hl.monitor({ output = \"$INT\", $LAPTOP, disabled = false })"
        ev "hl.monitor({ output = \"$EXT\", $EXTMODE, disabled = false, mirror = \"\" })" ;;
    *duplicar)
        ev "hl.monitor({ output = \"$INT\", $LAPTOP, disabled = false })"
        ev "hl.monitor({ output = \"$EXT\", $EXTMODE, disabled = false, mirror = \"$INT\" })" ;;
    *"solo laptop")
        ev "hl.monitor({ output = \"$INT\", $LAPTOP, disabled = false })"
        ev "hl.monitor({ output = \"$EXT\", disabled = true })" ;;
    *"solo externo")
        ev "hl.monitor({ output = \"$EXT\", $EXTMODE, disabled = false, mirror = \"\" })"
        ev "hl.monitor({ output = \"$INT\", disabled = true })" ;;
    *configurar*)
        nwg-displays & ;;
esac
