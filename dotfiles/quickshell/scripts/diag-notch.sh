#!/usr/bin/env bash
# diag-notch.sh — averigua QUÉ parte del notch le quita el foco a las ventanas (SUPER+SHIFT+K).
# Para cada variante: reinicia qs, abre una kitty y mira si Hyprland le da el foco.
# Resultado: ~/.cache/shell/diag-notch.log     (tarda ~50 s; NO toques el teclado ni el ratón)
mkdir -p "$HOME/.cache/shell"
OUT="$HOME/.cache/shell/diag-notch.log"
exec >"$OUT" 2>&1

run() {   # run <etiqueta> [VAR=valor …]
    local label="$1"; shift
    pkill quickshell 2>/dev/null; sleep 1
    env "$@" setsid qs >>"$HOME/.cache/shell/qs.log" 2>&1 &
    sleep 4
    kitty sleep 7 >/dev/null 2>&1 &
    sleep 4
    local act; act=$(hyprctl activewindow | head -3 | tr '\n' ' ')
    echo "[$label]  ventana activa: ${act:-<vacío>}"
    pkill -x kitty 2>/dev/null; sleep 1
}

echo "== $(hyprctl version | head -1) =="
pkill quickshell 2>/dev/null; sleep 1
echo "-- control: SIN notch --"
kitty sleep 7 >/dev/null 2>&1 &
sleep 4; echo "[sin qs]  ventana activa: $(hyprctl activewindow | head -3 | tr '\n' ' ')"; pkill -x kitty; sleep 1

run "notch por defecto"                 NOTCH_X=0
run "capa TOP en vez de OVERLAY"        NOTCH_LAYER=top
run "sin foco de teclado nunca"         NOTCH_KB=none
run "sin HyprlandFocusGrab"             NOTCH_NOGRAB=1
run "TOP + sin teclado + sin grab"      NOTCH_LAYER=top NOTCH_KB=none NOTCH_NOGRAB=1

pkill quickshell 2>/dev/null; sleep 1
setsid qs >>"$HOME/.cache/shell/qs.log" 2>&1 &
echo "== fin (qs reiniciado) =="
