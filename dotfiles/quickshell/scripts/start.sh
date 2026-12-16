#!/usr/bin/env bash
# start.sh — arranque del shell al iniciar Hyprland (lo llama modules/autostart.lua).
# Registro de todo (incluidos los errores de `qs`): ~/.cache/shell/startup.log
mkdir -p "$HOME/.cache/shell" "$HOME/.local/state/shell"   # state/shell = ajustes (Settings.qml)
LOG="$HOME/.cache/shell/startup.log"
exec >>"$LOG" 2>&1
echo "=== $(date '+%F %T')  WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-<vacío>} ==="

start() {   # start <cmd> [args…]  → en segundo plano, o avisa si falta el programa
    if command -v "$1" >/dev/null 2>&1; then
        echo "→ $*"
        nohup "$@" >>"$LOG" 2>&1 &
    else
        echo "FALTA en el PATH: $1"
    fi
}

# Cursor Bibata Modern Ice: Hyprland (en caliente) y apps GTK
hyprctl setcursor Bibata-Modern-Ice 24 || echo "hyprctl setcursor falló"
gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Modern-Ice' || true
gsettings set org.gnome.desktop.interface cursor-size 24 || true

start awww-daemon                                           # daemon de fondos (antes swww)
start qs                                                    # notch + paneles + bandeja
start wl-paste --type text  --watch cliphist store          # historial de portapapeles
start wl-paste --type image --watch cliphist store
# LocalSend ya no arranca oculto: se abre bajo demanda desde el lanzador.

# Espera a que awww-daemon abra su socket (máx. 2 s) sin sleep fijo.
for _ in {1..20}; do
    awww query >/dev/null 2>&1 && break
    sleep 0.1
done
bash "$HOME/.config/quickshell/scripts/apply_theme.sh" restore
echo "=== arranque terminado ==="
