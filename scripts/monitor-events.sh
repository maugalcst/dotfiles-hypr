#!/usr/bin/env bash
# Eventos de monitores: al conectar el externo lo marca como principal
# para XWayland (juegos y apps X11 usan su resolución) y avisa.
EXT="HDMI-A-1"
SOCK="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"

set_primary() { sleep "$1"; xrandr --output "$EXT" --primary 2>/dev/null; }

# Al iniciar sesión, si ya está conectado (espera a que XWayland arranque)
hyprctl monitors -j | jq -e --arg e "$EXT" 'any(.[]; .name == $e)' >/dev/null \
    && set_primary 3

# Escucha los eventos de Hyprland
socat -U - "UNIX-CONNECT:$SOCK" | while read -r line; do
    case $line in
        "monitoradded>>$EXT")
            set_primary 1
            notify-send -a "monitores" "Monitor conectado" "$EXT · principal" ;;
        "monitorremoved>>$EXT")
            notify-send -u low -a "monitores" "Monitor desconectado" "$EXT" ;;
    esac
done
