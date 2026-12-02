#!/usr/bin/env bash
# Historial del portapapeles: elegir con rofi y copiar
sel=$(cliphist list | rofi -dmenu -i -p "  clip" -display-columns 2)
[[ -z "$sel" ]] && exit 0
echo "$sel" | cliphist decode | wl-copy
