#!/usr/bin/env bash
# apply_theme.sh — sincroniza tema + fondo + apps + iconos en todo el sistema.
#
#   apply_theme.sh theme <nombre>   aplica themes/<nombre>/palette.json (paleta FIJA)
#                                   y el último fondo usado en ese tema
#   apply_theme.sh wall <ruta>      cambia el fondo; en el tema dinámico re-extrae colores
#   apply_theme.sh list             JSON con los temas disponibles (lo usa el selector)
#   apply_theme.sh restore          al iniciar sesión: reaplica fondo, plantillas e iconos
#
# Estructura de un tema:  themes/<nombre>/palette.json  +  themes/<nombre>/wallpapers/*
# Salida:  ~/.cache/shell/colors.json  (lo lee Theme.qml)  +  plantillas de templates/
set -uo pipefail

CFG="${XDG_CONFIG_HOME:-$HOME/.config}"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/shell"
QS_DIR="$CFG/quickshell"
THEMES_DIR="$QS_DIR/themes"
TPL_DIR="$QS_DIR/templates"
MATUGEN_CFG="$CFG/matugen/config.toml"
COLORS="$CACHE/colors.json"          # paleta completa + metadatos (Theme.qml)
WALLS="$CACHE/walls.json"            # { "<tema>": "<último fondo>" }
DEFAULT_THEME="gruvbox"
SELF_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

mkdir -p "$CACHE"

# stderr también a un log: Quickshell lanza esto con execDetached y los errores se perdían
LOGF="$CACHE/apply_theme.log"
[ -f "$LOGF" ] && [ "$(wc -l <"$LOGF")" -gt 300 ] && tail -n 100 "$LOGF" >"$LOGF.tmp" && mv "$LOGF.tmp" "$LOGF"
exec 2> >(tee -a "$LOGF" >&2)

log()  { printf '[apply_theme] %s\n' "$*" >&2; }
need() { command -v "$1" >/dev/null 2>&1 || { log "falta '$1' en el PATH"; exit 1; }; }
need jq

# ── utilidades ──────────────────────────────────────────────────────────────
state() { [ -f "$COLORS" ] && jq -r --arg k "$1" '.[$k] // empty' "$COLORS" 2>/dev/null; }

first_wall() {   # primera imagen de themes/<tema>/wallpapers
    find -L "$THEMES_DIR/$1/wallpapers" -maxdepth 1 -type f \
        \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) 2>/dev/null \
        | sort | head -n1
}

wall_for_theme() {   # último fondo de ese tema, o el primero de su carpeta
    local w=""
    [ -f "$WALLS" ] && w=$(jq -r --arg t "$1" '.[$t] // empty' "$WALLS" 2>/dev/null)
    if [ -n "$w" ] && [ -f "$w" ]; then printf '%s\n' "$w"; else first_wall "$1"; fi
}

remember_wall() {   # $1=tema $2=ruta
    local cur="{}"; [ -f "$WALLS" ] && cur=$(cat "$WALLS")
    printf '%s' "$cur" | jq --arg t "$1" --arg w "$2" '. + {($t): $w}' > "$WALLS.tmp" 2>/dev/null \
        && mv "$WALLS.tmp" "$WALLS"
}

# ── fondo de pantalla (awww, antes swww) ────────────────────────────────────
set_wall() {
    local path=$1
    # awww solo funciona dentro de Wayland (Hyprland). En X11/XFCE o en una TTY se omite sin error:
    # el fondo se aplicará solo al entrar a Hyprland (autostart → `apply_theme.sh restore`).
    if [ -z "${WAYLAND_DISPLAY:-}" ]; then
        log "sin sesión Wayland: el fondo se aplicará al entrar a Hyprland"
        return 0
    fi
    command -v awww >/dev/null 2>&1 || { log "falta 'awww' en el PATH: no se cambió el fondo"; return 0; }
    if ! awww query >/dev/null 2>&1; then
        nohup awww-daemon >/dev/null 2>&1 &
        sleep 0.8
    fi
    awww img "$path" --transition-type grow --transition-pos top --transition-duration 1.2 || true
}

# ── paleta ──────────────────────────────────────────────────────────────────
# Escribe en stdout la paleta COMPLETA (con valores por defecto y metadatos)
build_palette() {   # $1=tema  $2=fondo
    local theme=$1 wall=$2 pfile="$THEMES_DIR/$1/palette.json" base mode dynamic
    [ -f "$pfile" ] || { log "tema desconocido: $theme (falta $pfile)"; return 1; }

    dynamic=$(jq -r '.dynamic // false' "$pfile")
    if [ "$dynamic" = true ]; then
        need matugen
        [ -f "$wall" ] || { log "el tema dinámico necesita un fondo en $THEMES_DIR/$theme/wallpapers/"; return 1; }
        mode=$(jq -r '.mode // "dark"' "$pfile")
        # matugen >= 4 abre un prompt para elegir color; sin TTY se cuelga/falla.
        # --source-color-index 0 lo evita; si la versión es vieja y no conoce el flag, reintenta sin él.
        matugen image "$wall" -m "$mode" -c "$MATUGEN_CFG" --source-color-index 0 </dev/null >&2 \
            || matugen image "$wall" -m "$mode" -c "$MATUGEN_CFG" </dev/null >&2 \
            || { log "matugen falló con $wall"; return 1; }
        base="$CACHE/palette.matugen.json"
        [ -f "$base" ] || { log "matugen no generó $base"; return 1; }
    else
        base="$pfile"
    fi

    jq --arg t "$theme" --arg w "$wall" --arg m "${mode:-}" '
        (if $m != "" then $m else (.mode // "dark") end) as $mode
        | del(._note)
        | . + { accentText: (.accentText // .bg),
                orange:   (.orange   // .yellow),
                icons:    (.icons    // .accent),
                theme: $t, wallpaper: $w, mode: $mode,
                dynamic: (.dynamic // false) }' "$base"
}

# ── plantillas → archivos de las apps ───────────────────────────────────────
render_templates() {
    [ -f "$COLORS" ] || return 0
    local sedf="$CACHE/render.sed" src dest
    jq -r 'to_entries[] | select(.value|type=="string")
           | "s|{{\(.key)}}|\(.value)|g",
             (select(.value|startswith("#")) | "s|{{\(.key)_nohash}}|\(.value|ltrimstr("#"))|g")' \
        "$COLORS" > "$sedf"

    while read -r src dest _; do
        case "$src" in ''|'#'*) continue ;; esac
        dest="${dest/#\~/$HOME}"
        [ -f "$TPL_DIR/$src" ] || { log "falta plantilla $TPL_DIR/$src"; continue; }
        mkdir -p "$(dirname "$dest")"
        sed -f "$sedf" "$TPL_DIR/$src" > "$dest.tmp" && mv "$dest.tmp" "$dest"
    done < "$TPL_DIR/targets.conf"
}

sync_apps() {
    local mode accent icons
    mode=$(state mode); accent=$(state accent); icons=$(state icons); icons=${icons:-$accent}

    # modo claro/oscuro para GTK, LibreWolf y el portal
    if command -v dconf >/dev/null 2>&1; then
        local scheme=prefer-dark gtk=adw-gtk3-dark
        if [ "$mode" = light ]; then scheme=prefer-light; gtk=adw-gtk3; fi
        dconf write /org/gnome/desktop/interface/color-scheme "'$scheme'" || log "dconf: no se pudo cambiar color-scheme"
        dconf write /org/gnome/desktop/interface/gtk-theme "'$gtk'" || log "dconf: no se pudo cambiar gtk-theme"
    else
        log "falta dconf en el PATH: no se cambió el modo claro/oscuro"
    fi

    if command -v gsettings >/dev/null 2>&1; then
        if [ "$mode" = light ]; then
            gsettings set org.gnome.desktop.interface color-scheme prefer-light 2>/dev/null || true
            gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3 2>/dev/null || true
        else
            gsettings set org.gnome.desktop.interface color-scheme prefer-dark 2>/dev/null || true
            gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3-dark 2>/dev/null || true
        fi
        gsettings set org.gnome.desktop.interface icon-theme Shell-Papirus 2>/dev/null || true
    fi

    # iconos de carpetas con el color del tema
    bash "$SELF_DIR/recolor_icons.sh" "$icons" "$mode" || true

    # kitty: recarga la config en todas las instancias abiertas
    pkill -USR1 -x kitty 2>/dev/null || true

    # borde activo de Hyprland (mejor esfuerzo; en la config Lua puede no aplicar)
    command -v hyprctl >/dev/null 2>&1 && \
        hyprctl keyword general:col.active_border "rgb(${accent#\#})" >/dev/null 2>&1 || true
}

apply() {   # $1=tema $2=fondo
    local theme=$1 wall=$2 tmp
    tmp=$(build_palette "$theme" "$wall") || return 1
    printf '%s\n' "$tmp" > "$COLORS"       # EN SITIO (no mv) para no perder el inotify de Quickshell
    render_templates
    sync_apps
}

# ── comandos ────────────────────────────────────────────────────────────────
cmd=${1:-}
case "$cmd" in
    list)
        for d in "$THEMES_DIR"/*/; do
            [ -f "${d}palette.json" ] || continue
            n=$(basename "$d")
            c=$(find -L "${d}wallpapers" -maxdepth 1 -type f \
                    \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) 2>/dev/null | wc -l)
            jq -c --arg n "$n" --argjson c "$c" '{
                name: $n, mode: (.mode // "dark"), dynamic: (.dynamic // false), count: $c,
                dots: (if .dynamic then [] else [.accent, .red, .green, .yellow, .blue, .magenta] end)
            }' "${d}palette.json"
        done | jq -s '.'
        ;;

    theme)
        exec 9>"$CACHE/apply.lock"; flock -w 20 9 || exit 1
        theme=${2:?uso: apply_theme.sh theme <nombre>}
        own=$(wall_for_theme "$theme")        # fondo PROPIO del tema (recordado o el primero de su carpeta)
        wall=$own
        # tema sin fondos propios todavía: conserva el fondo actual, pero NO lo memoriza como suyo
        [ -n "$wall" ] || wall=$(state wallpaper)
        apply "$theme" "$wall" || exit 1
        if [ -n "$own" ] && [ -f "$own" ]; then
            set_wall "$own"
            remember_wall "$theme" "$own"
        fi
        ;;

    wall)
        exec 9>"$CACHE/apply.lock"; flock -w 20 9 || exit 1
        wall=${2:?uso: apply_theme.sh wall <ruta>}
        [ -f "$wall" ] || { log "no existe: $wall"; exit 1; }
        theme=$(state theme); theme=${theme:-$DEFAULT_THEME}
        set_wall "$wall"
        remember_wall "$theme" "$wall"
        if [ "$(state dynamic)" = true ]; then
            apply "$theme" "$wall"            # paleta dinámica: se re-extrae del fondo
        else
            # paleta fija: solo anotamos qué fondo hay (no se recolorea nada)
            jq --arg w "$wall" '.wallpaper = $w' "$COLORS" > "$COLORS.tmp" && cat "$COLORS.tmp" > "$COLORS" && rm -f "$COLORS.tmp"
        fi
        ;;

    restore)
        exec 9>"$CACHE/apply.lock"; flock -w 20 9 || exit 1
        if [ ! -f "$COLORS" ]; then
            theme=$DEFAULT_THEME
            wall=$(wall_for_theme "$theme")
            apply "$theme" "$wall" || exit 1
        else
            theme=$(state theme); wall=$(state wallpaper)
            render_templates
            sync_apps
        fi
        [ -n "${wall:-}" ] && [ -f "$wall" ] && set_wall "$wall"
        ;;

    *)
        sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'
        exit 1
        ;;
esac
