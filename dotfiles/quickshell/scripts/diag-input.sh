#!/usr/bin/env bash
# diag-input.sh — diagnóstico de teclado/foco DENTRO de Hyprland (SUPER+SHIFT+I).
# Resultado en ~/.cache/shell/diag-input.log (tarda ~12 s; se abre una kitty de prueba).
mkdir -p "$HOME/.cache/shell"
OUT="$HOME/.cache/shell/diag-input.log"
exec >"$OUT" 2>&1

echo "== versión =="; hyprctl version | head -4
echo; echo "== errores de config =="; hyprctl configerrors
echo; echo "== layout de teclado =="; hyprctl getoption input:kb_layout
echo; echo "== teclados =="; hyprctl devices | sed -n '/Keyboards/,/Tablets/p' | head -30
echo; echo "== atajos registrados =="; hyprctl binds | head -150
echo; echo "== capas (layer-shell: el notch, awww…) =="; hyprctl layers

echo; echo "== kitty de prueba: debe mostrar PRUEBA-DE-RENDER 10 s =="
kitty sh -c 'echo PRUEBA-DE-RENDER; echo si-ves-esto-el-render-funciona; sleep 10' &
KP=$!
sleep 4
echo "-- ventana activa con kitty abierta --"; hyprctl activewindow
echo "-- clientes --";  hyprctl clients | grep -E "^Window|class:|title:|focusHistoryID|at:|size:"
echo "-- prueba: cerrar la activa con hyprctl (killactive) --"
hyprctl dispatch killactive
sleep 1
echo "-- ¿sigue kitty viva? --"; pgrep -a kitty || echo "kitty cerrada"
kill "$KP" 2>/dev/null
echo; echo "== fin =="
