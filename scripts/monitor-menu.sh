#!/usr/bin/env bash
# Menú rápido de monitores: paleta mínima
LAP="eDP-1"
EXT="HDMI-A-1"
LAPTOP='mode = "2880x1920@120", position = "0x340", scale = 2'

# ── modo actual (se resalta en accent) ────────
mons=$(hyprctl monitors all -j)
has_ext=$(jq --arg e "$EXT" 'any(.[]; .name == $e)' <<< "$mons")
lap_off=$(jq --arg l "$LAP" '.[] | select(.name == $l) | .disabled' <<< "$mons")
ext_off=$(jq --arg e "$EXT" '.[] | select(.name == $e) | .disabled' <<< "$mons")
ext_mir=$(jq -r --arg e "$EXT" '.[] | select(.name == $e) | .mirrorOf' <<< "$mons")

if   [[ $has_ext != true || $ext_off == true ]]; then cur=2
elif [[ $lap_off == true ]]; then cur=3
elif [[ $ext_mir != none && $ext_mir != null ]]; then cur=1
else cur=0
fi

# ── filas: número tenue + modo ────────────────
row() { printf '<span alpha="40%%">%s</span>   %s' "$1" "$2"; }
entries=(
    "$(row 01 'extender')"
    "$(row 02 'duplicar')"
    "$(row 03 'solo laptop')"
    "$(row 04 'solo externo')"
    "$(row 05 'configurar')"
)

choice=$(printf '%s\n' "${entries[@]}" | rofi -dmenu \
    -markup-rows -format i -no-custom \
    -a "$cur" -selected-row "$cur" \
    -p "NOUS // DISPLAY" \
    -kb-select-1 "1" -kb-select-2 "2" -kb-select-3 "3" \
    -kb-select-4 "4" -kb-select-5 "5" \
    -theme "$HOME/.config/rofi/monitor.rasi")

mon() { hyprctl eval "hl.monitor({ output = \"$1\", $2 })" >/dev/null; }

case "$choice" in
    0) hyprctl reload >/dev/null
       xrandr --output HDMI-A-1 --primary 2>/dev/null
       xrandr --output HDMI-A-1 --primary 2>/dev/null
       xrandr --output HDMI-A-1 --primary 2>/dev/null
       xrandr --output HDMI-A-1 --primary 2>/dev/null
       notify-send "Monitores" "Extendido" ;;
    1) mon "$LAP" "$LAPTOP"
       mon "$EXT" 'mode = "preferred", position = "auto", scale = 1, mirror = "eDP-1"'
       notify-send "Monitores" "Duplicado" ;;
    2) mon "$LAP" "$LAPTOP"
       mon "$EXT" 'disabled = true'
       notify-send "Monitores" "Solo laptop" ;;
    3) mon "$EXT" 'mode = "1920x1080@144", position = "0x0", scale = 1'
       mon "$LAP" 'disabled = true'
       notify-send "Monitores" "Solo externo" ;;
    4) nwg-displays & ;;
esac
