#!/usr/bin/env bash
# screenshot.sh <region|screen|edit>
#   region  seleccionas un área → se guarda en ~/Pictures/Screenshots y se copia al portapapeles
#   screen  pantalla completa   → se guarda y se copia
#   edit    seleccionas un área → se abre en satty para anotar (flechas, texto, difuminar)
# Requiere: grim slurp wl-clipboard (+ satty para "edit")
set -uo pipefail

mode=${1:-region}
DIR="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
mkdir -p "$DIR"
FILE="$DIR/captura_$(date +%Y%m%d_%H%M%S).png"

notify() { command -v notify-send >/dev/null 2>&1 && notify-send -a Capturas "$1" "$2" || true; }

case "$mode" in
    region)
        geom=$(slurp -d) || exit 0            # Esc cancela
        grim -g "$geom" "$FILE" || exit 1
        wl-copy < "$FILE"
        notify "Captura guardada" "$FILE"
        ;;
    screen)
        grim "$FILE" || exit 1
        wl-copy < "$FILE"
        notify "Pantalla guardada" "$FILE"
        ;;
    edit)
        geom=$(slurp -d) || exit 0
        grim -g "$geom" - | satty --filename - --output-filename "$FILE" \
            --early-exit --copy-command wl-copy --initial-tool arrow
        ;;
    *)
        echo "uso: screenshot.sh region|screen|edit" >&2
        exit 1
        ;;
esac
