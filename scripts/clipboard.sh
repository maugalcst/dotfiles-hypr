#!/usr/bin/env bash
# Historial del portapapeles: elegir con rofi y copiar
sel=$(cliphist list | rofi -dmenu -i -p "NOUS // CLIP" -display-columns 2 -theme-str "window { width: 720px; }")
[[ -z "$sel" ]] && exit 0
echo "$sel" | cliphist decode | wl-copy
