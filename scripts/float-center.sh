#!/usr/bin/env bash
# Toggle flotante; al volver flotante, redimensiona al 45%x55% del monitor y centra

floating=$(hyprctl activewindow -j | jq -r '.floating')

hyprctl dispatch 'hl.dsp.window.float({ action = "toggle" })'

if [[ "$floating" == "false" ]]; then
    # tamaño lógico del monitor enfocado (respeta el scale)
    read W H <<< $(hyprctl monitors -j | jq -r '.[] | select(.focused) | "\(.width / .scale * 0.45 | floor) \(.height / .scale * 0.55 | floor)"')
    hyprctl dispatch "hl.dsp.window.resize({ x = $W, y = $H })"
    hyprctl dispatch 'hl.dsp.window.center()'
fi
