#!/usr/bin/env bash
# Modo de rofi para cliphist: sin argumento lista, con argumento copia
if [[ -z "$1" ]]; then
    cliphist list | while IFS=$'\t' read -r id content; do
        printf '%s\0info\x1f%s\n' "$content" "$id"
    done
else
    printf '%s\t\n' "$ROFI_INFO" | cliphist decode | wl-copy >/dev/null 2>&1
fi
