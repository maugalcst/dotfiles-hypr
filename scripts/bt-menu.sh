#!/usr/bin/env bash
# Menú rápido de Bluetooth: encender/apagar y conectar dispositivos emparejados
pkill -x rofi && exit 0

ACC=$(jq -r .colors.color6 ~/.cache/wal/colors.json)   # accent de pywal

notify() { notify-send -a "bluetooth" -h string:x-dunst-stack-tag:bt "$@"; }
pad()    { printf "%-${2}s" "$1"; }
esc()    { sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g'; }

# Ícono según el tipo que reporta bluez ("Icon:" en bluetoothctl info)
icon_for() {
    case $1 in
        audio-headphones|audio-headset) echo "󰋋" ;;
        audio-card)                     echo "󰓃" ;;
        input-mouse)                    echo "󰍽" ;;
        input-keyboard)                 echo "󰌌" ;;
        input-gaming)                   echo "󰊗" ;;
        phone)                          echo "󰏲" ;;
        computer)                       echo "󰍹" ;;
        *)                              echo "󰂯" ;;
    esac
}

# Filas: lo que se ve, lo que hace y si es separador (no seleccionable)
rows=() actions=() seps=()
add() { rows+=("$1"); actions+=("$2"); seps+=("${3:-0}"); }
LINE='<span alpha="22%">────────────────────────────────────</span>'

powered=$(bluetoothctl show | awk '/Powered:/ {print $2}')

# ── interruptor ───────────────────────────────
if [[ $powered == yes ]]; then
    add "<span foreground=\"$ACC\">󰂯</span>  $(pad BLUETOOTH 20)<span alpha=\"45%\">encendido</span>" power
else
    add "<span alpha=\"45%\">󰂲</span>  $(pad BLUETOOTH 20)<span alpha=\"45%\">apagado</span>" power
fi

# ── dispositivos emparejados ──────────────────
if [[ $powered == yes ]]; then
    mapfile -t devs < <(bluetoothctl devices Paired)
    for d in "${devs[@]}"; do
        read -r _ mac name <<< "$d"
        info=$(bluetoothctl info "$mac")
        ic=$(icon_for "$(awk '/Icon:/ {print $2}' <<< "$info")")
        bat=$(sed -n 's/.*Battery Percentage:.*(\([0-9]*\)).*/\1%/p' <<< "$info")
        label=$(pad "$name" 14 | esc)
        if grep -q "Connected: yes" <<< "$info"; then
            add "<span foreground=\"$ACC\">$ic</span>  $label<span alpha=\"45%\">$(pad "$bat" 6)</span><span foreground=\"$ACC\">conectado</span>" "dev $mac $name"
        else
            add "$ic  $label<span alpha=\"45%\">$(pad "$bat" 6)·</span>" "dev $mac $name"
        fi
    done
fi

# ── configurar ────────────────────────────────
add "󰒓  configurar…" config

choice=$(for i in "${!rows[@]}"; do
    if (( seps[i] )); then printf '%s\0nonselectable\x1ftrue\n' "${rows[$i]}"
    else                   printf '%s\n' "${rows[$i]}"; fi
done | rofi -dmenu -markup-rows -format i -no-custom \
    -p "NOUS // BT" \
    -theme-str "window { width: 380px; } listview { lines: ${#rows[@]}; }" \
    -theme "$HOME/.config/rofi/monitor.rasi")

[[ -z "$choice" ]] && exit 0
read -r action mac name <<< "${actions[$choice]}"

case $action in
    power)
        if [[ $powered == yes ]]; then
            bluetoothctl power off >/dev/null && notify "Bluetooth" "Apagado"
        else
            bluetoothctl power on  >/dev/null && notify "Bluetooth" "Encendido"
        fi ;;
    dev)
        if bluetoothctl info "$mac" | grep -q "Connected: yes"; then
            bluetoothctl disconnect "$mac" >/dev/null && notify "$name" "Desconectado"
        else
            notify -u low "$name" "Conectando…"
            if bluetoothctl connect "$mac" >/dev/null; then
                notify "$name" "Conectado"
            else
                notify -u critical "$name" "No se pudo conectar"
            fi
        fi ;;
    config)
        blueman-manager & ;;
esac
