#!/usr/bin/env bash
if [[ "$(dunstctl is-paused)" == "true" ]]; then
    echo '{"text": "󰂛", "class": "paused", "tooltip": "no molestar"}'
else
    echo '{"text": "󰂚", "class": "active", "tooltip": "notificaciones activas"}'
fi
