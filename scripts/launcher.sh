#!/usr/bin/env bash
# Launcher nous: si rofi ya está abierto lo cierra (toggle)
pkill -x rofi && exit 0
rofi -show "${1:-drun}" \
    -modi "drun,run,window,CLIP:$HOME/.config/hypr/scripts/clip-mode.sh" \
    -display-drun "APPS" -display-run "RUN" -display-window "WIN" \
    -drun-display-format "{name}" \
    -window-format "{c}  {t}" \
    -show-icons -icon-theme "Colloid-Dark" \
    -theme "$HOME/.config/rofi/launcher.rasi"
