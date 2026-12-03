#!/usr/bin/env bash
# Wallpicker nous: tira de miniaturas abajo
WALLDIR="$HOME/Pictures/wallpapers"
THUMBS="$HOME/.cache/wallthumbs"
THEME="$HOME/.config/rofi/wallpicker.rasi"
mkdir -p "$THUMBS"

# Toggle: si rofi ya está abierto, ciérralo
pkill -x rofi && exit 0

mapfile -t walls < <(find "$WALLDIR" -type f \( -iname "*.jpg" -o -iname "*.jpeg" \
    -o -iname "*.png" -o -iname "*.webp" \) | sort)
(( ${#walls[@]} == 0 )) && { notify-send "Wallpicker" "No hay imágenes en $WALLDIR"; exit 1; }

# ── miniaturas cuadradas (solo nuevas o modificadas) ──
for img in "${walls[@]}"; do
    t="$THUMBS/$(basename "$img").jpg"
    [[ -f "$t" && "$t" -nt "$img" ]] || \
        magick "${img}[0]" -resize 512x512^ -gravity center -extent 512x512 -quality 85 "$t"
done

# ── wallpaper actual: se marca como activo ──
current=$(cat ~/.cache/wal/wal 2>/dev/null)
active=""
for i in "${!walls[@]}"; do
    [[ "${walls[$i]}" == "$current" ]] && active=$i
done

# ── columnas según el ancho del monitor enfocado ──
width=$(hyprctl monitors -j | jq '.[] | select(.focused) | (.width / .scale | floor)')
avail=$(( width * 94 / 100 - 46 ))              # ancho útil de la tira
gap=16                                           # = spacing del listview
cols=$(( (avail + gap) / (220 + gap) ))          # mosaicos de ~220px
colw=$(( (avail - gap * (cols - 1)) / cols ))    # ancho exacto de columna
size=$(( colw - 10 ))                            # menos padding 4+4 y borde 1+1

PICK=$({
    for img in "${walls[@]}"; do
        printf '%s\0icon\x1f%s\n' "$(basename "$img")" "$THUMBS/$(basename "$img").jpg"
    done
} | rofi -dmenu -i -show-icons -icon-theme "Colloid-Dark" \
    -p "NOUS // WALL · ${#walls[@]}" \
    ${active:+-a "$active" -selected-row "$active"} \
    -kb-move-char-back "Control+b" -kb-move-char-forward "Control+f" \
    -kb-row-left "Left" -kb-row-right "Right" \
    -theme-str "listview { columns: $cols; } element-icon { size: ${size}px; }" \
    -kb-custom-1 "Control+r" \
    -theme "$THEME")
rc=$?

if (( rc == 10 )); then                 # Ctrl+R: aleatorio
    WALL=$(printf '%s\n' "${walls[@]}" | grep -vxF "$current" | shuf -n1)
else
    [[ -z "$PICK" ]] && exit 0
    for img in "${walls[@]}"; do
        [[ "$(basename "$img")" == "$PICK" ]] && WALL="$img"
    done
fi

~/.config/hypr/scripts/wallpaper.sh "$WALL"
