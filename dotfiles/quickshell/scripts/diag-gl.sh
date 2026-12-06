#!/usr/bin/env bash
# diag-gl.sh — diagnóstico de OpenGL/EGL DENTRO de Hyprland (se lanza con SUPER+SHIFT+D).
# Escribe todo en ~/.cache/shell/diag-gl.log. Durará ~30 s; verás abrirse y cerrarse ventanas de kitty.
mkdir -p "$HOME/.cache/shell"
OUT="$HOME/.cache/shell/diag-gl.log"
exec >"$OUT" 2>&1

echo "== sesión =="
env | grep -E '^(WAYLAND_DISPLAY|DISPLAY|XDG_SESSION_TYPE|XDG_CURRENT_DESKTOP|LIBGL|MESA|__GL|QT_|WLR|AQ_|LD_LIBRARY_PATH|__EGL)' | sort
echo; echo "== /dev/dri =="; ls -l /dev/dri

echo; echo "== eglinfo (todas las plataformas; mira la de Wayland) =="
timeout 90 nix-shell -p mesa-demos --run "eglinfo -B" 2>&1 | head -80

try() {   # try <etiqueta> <comando…>   → código 0 = kitty abrió y terminó bien
    local label="$1"; shift
    echo; echo "== kitty: $label =="
    timeout 8 "$@" sleep 2
    echo "→ código de salida: $?"
}
try "por defecto"                    kitty
try "LIBGL_ALWAYS_SOFTWARE=1"        env LIBGL_ALWAYS_SOFTWARE=1 kitty
try "vía XWayland (GLX)"             kitty -o linux_display_server=x11
try "MESA crocus forzado"            env MESA_LOADER_DRIVER_OVERRIDE=crocus kitty
echo; echo "== fin =="
