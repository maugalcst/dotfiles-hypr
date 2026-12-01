#!/usr/bin/env bash
# Detecta si la ventana activa está flotando
floating=$(hyprctl activewindow -j | jq -r '.floating')

hyprctl dispatch togglefloating active

# Si NO estaba flotando (o sea, la acabamos de volver flotante), redimensiona y centra
if [[ "$floating" == "false" ]]; then
    hyprctl dispatch resizeactive exact 45% 55%
    hyprctl dispatch centerwindow
fi
