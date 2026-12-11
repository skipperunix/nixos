#!/usr/bin/env bash
# apply_font.sh ui|mono "Familia"
#   ui   -> fuente de interfaz GTK (el shell la lee de Settings.uiFont)
#   mono -> fuente de kitty (se recarga en caliente) y fuente monoespaciada GTK
# Lo llama ShellState.applyFont() desde el selector de fuentes.
set -euo pipefail

kind="${1:?uso: apply_font.sh ui|mono \"Familia\"}"
family="${2:?falta la familia}"

case "$kind" in
    ui)
        gsettings set org.gnome.desktop.interface font-name "$family 11" || true
        ;;
    mono)
        conf="$HOME/.config/kitty/shell-font.conf"     # kitty lo incluye con `globinclude` (ver notch-shell.nix)
        mkdir -p "$(dirname "$conf")"
        printf 'font_family %s\n' "$family" > "$conf"
        gsettings set org.gnome.desktop.interface monospace-font-name "$family 11" || true
        pkill -USR1 kitty || true                       # SIGUSR1 = recargar la configuración
        ;;
    *)
        echo "tipo desconocido: $kind (usa ui|mono)" >&2
        exit 1
        ;;
esac
