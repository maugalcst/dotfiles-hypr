#!/usr/bin/env bash
# Historial de notificaciones de dunst en rofi
#   Enter: vuelve a mostrar la notificación · Alt+X: borra el historial
pkill -x rofi && exit 0

# dunst guarda el tiempo en reloj monotónico (µs desde el arranque)
now=$(python3 -c 'import time; print(int(time.monotonic() * 1e6))')

rows=$(dunstctl history | jq -r --argjson now "$now" '
  def esc: gsub("&"; "&amp;") | gsub("<"; "&lt;") | gsub(">"; "&gt;");
  def ago: (($now - .) / 1000000 | floor) as $s
    | if   $s < 60    then "ahora"
      elif $s < 3600  then "\($s / 60 | floor)m"
      elif $s < 86400 then "\($s / 3600 | floor)h"
      else                 "\($s / 86400 | floor)d" end;
  .data[0][]
  | "\(.id.data)\t<span alpha=\"45%\">\((.timestamp.data | ago) + "      " | .[0:6])</span> \(.appname.data | esc)  <span alpha=\"45%\">·</span>  \(.summary.data | esc)"
')

if [[ -z "$rows" ]]; then
    notify-send -u low -a "dunst" "Historial vacío" "No hay notificaciones guardadas"
    exit 0
fi

pick=$(rofi -dmenu -i -markup-rows \
    -display-columns 2 \
    -p "NOUS // NOTIF · $(wc -l <<< "$rows")" \
    -kb-custom-1 "Alt+x" \
    -theme-str 'window { width: 640px; } element-text { font: "JetBrainsMono Nerd Font 10"; }' \
    <<< "$rows")
rc=$?

case $rc in
    0)  [[ -n "$pick" ]] && dunstctl history-pop "$(cut -f1 <<< "$pick")" ;;
    10) dunstctl history-clear ;;
esac
