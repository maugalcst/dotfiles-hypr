#!/bin/bash

workspace=$(hyprctl activeworkspace -j | jq -r '.id')

case "$workspace" in
    1) name="HERMES" ;;
    2) name="ATLAS" ;;
    3) name="NYX" ;;
    4) name="AION" ;;
    5) name="NOUS" ;;
    *) name="UNKNOWN" ;;
esac

windows=$(hyprctl clients -j | jq "[.[] | select(.workspace.id == $workspace)] | length")
uptime_short=$(awk '{s=int($1); h=int(s/3600); m=int((s%3600)/60); printf "%dh%dm", h, m}' /proc/uptime)

echo "mau@nous · $name · WIN $windows · $uptime_short"
