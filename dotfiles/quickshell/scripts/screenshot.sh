#!/usr/bin/env bash
# screenshot.sh <region|screen|window|edit|edit-window>
#   region       seleccionas un área      → se guarda en ~/Pictures/Screenshots y se copia al portapapeles
#   screen       pantalla completa        → se guarda y se copia
#   window       eliges una ventana       → se guarda y se copia
#   edit         seleccionas un área      → se abre en satty para anotar (flechas, texto, difuminar)
#   edit-window  eliges una ventana       → se abre en satty
# Requiere: grim slurp wl-clipboard jq (+ satty para editar). Opcional: wayfreeze (congela la pantalla al elegir).
set -uo pipefail

mode=${1:-region}
DIR="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
mkdir -p "$DIR"
FILE="$DIR/captura_$(date +%Y%m%d_%H%M%S).png"
TMP="$(mktemp --suffix=.png)"
freeze_pid=""

cleanup() {
    [ -n "$freeze_pid" ] && kill "$freeze_pid" 2>/dev/null
    rm -f "$TMP"
}
trap cleanup EXIT

notify() { command -v notify-send >/dev/null 2>&1 && notify-send -a Capturas -i "$FILE" "$1" "$2" || true; }

# Congela la pantalla mientras eliges (solo si wayfreeze está instalado).
freeze() {
    if command -v wayfreeze >/dev/null 2>&1; then
        wayfreeze &
        freeze_pid=$!
        sleep 0.2
    fi
}

pick_region() { slurp -d; }

pick_window() {
    # Ventanas visibles = las de los espacios de trabajo activos de cada monitor.
    local ws
    ws="$(hyprctl monitors -j | jq -c '[.[].activeWorkspace.id]')"
    hyprctl clients -j \
        | jq -r --argjson ws "$ws" \
            '.[] | select(.mapped and (.workspace.id as $w | $ws | index($w))) | "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"' \
        | slurp -r
}

case "$mode" in
    region | edit | window | edit-window) freeze ;;   # fuera de $(...) para que freeze_pid llegue aquí
esac

geom=""
case "$mode" in
    region | edit)        geom=$(pick_region) || exit 0 ;;    # Esc cancela
    window | edit-window) geom=$(pick_window) || exit 0 ;;
    screen)               ;;
    *) echo "uso: screenshot.sh region|screen|window|edit|edit-window" >&2; exit 1 ;;
esac
[ "$mode" != screen ] && [ -z "$geom" ] && exit 0

if [ -n "$geom" ]; then grim -g "$geom" "$TMP" || exit 1; else grim "$TMP" || exit 1; fi

# Se descongela ANTES de abrir satty o de notificar.
[ -n "$freeze_pid" ] && kill "$freeze_pid" 2>/dev/null && freeze_pid=""

case "$mode" in
    edit | edit-window)
        satty --filename "$TMP" --output-filename "$FILE" \
            --early-exit --copy-command wl-copy --initial-tool arrow
        ;;
    *)
        cp "$TMP" "$FILE"
        wl-copy < "$FILE"
        notify "Captura guardada" "$FILE"
        ;;
esac
