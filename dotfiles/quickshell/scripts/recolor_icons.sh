#!/usr/bin/env bash
# recolor_icons.sh <acento #rrggbb> [dark|light]
#
# Genera ~/.local/share/icons/Shell-Papirus: un tema de iconos LOCAL que hereda de
# Papirus y solo sobreescribe las carpetas (folder*, user-*) con el color del tema.
#
# Por qué así: en NixOS /nix/store es de solo lectura, así que `papirus-folders`
# (que cambia symlinks dentro del tema) no puede usarse. Un tema en el HOME sí.
# Los iconos de aplicaciones conservan sus colores (igual que con papirus-folders).
set -uo pipefail

accent=${1:-}; mode=${2:-dark}
[[ "$accent" =~ ^#[0-9a-fA-F]{6}$ ]] || { echo "uso: recolor_icons.sh #rrggbb [dark|light]" >&2; exit 1; }

OUT="${XDG_DATA_HOME:-$HOME/.local/share}/icons/Shell-Papirus"
SIZES=(22x22 24x24 32x32 48x48 64x64)

find_theme() {   # $1=nombre del tema → imprime su ruta
    local all="${XDG_DATA_DIRS:-}:$HOME/.nix-profile/share:/etc/profiles/per-user/${USER:-$(id -un)}/share:/run/current-system/sw/share:/usr/share:$HOME/.local/share"
    local -a dirs d
    IFS=: read -ra dirs <<< "$all"
    for d in "${dirs[@]}"; do
        [ -n "$d" ] && [ -d "$d/icons/$1" ] && { printf '%s\n' "$d/icons/$1"; return 0; }
    done
    return 1
}

BASE=$(find_theme Papirus) || { echo "[recolor_icons] Papirus no está instalado (pkgs.papirus-icon-theme); omito" >&2; exit 0; }
PARENT=Papirus-Dark; [ "$mode" = light ] && PARENT=Papirus-Light
find_theme "$PARENT" >/dev/null || PARENT=Papirus

# oscurece un color por un factor (0..1):  shade "#rrggbb" 0.82
shade() {
    local h=${1#\#} f=$2 r g b
    r=$((16#${h:0:2})); g=$((16#${h:2:2})); b=$((16#${h:4:2}))
    printf '#%02x%02x%02x' \
        "$(awk -v v="$r" -v f="$f" 'BEGIN{printf "%d", v*f}')" \
        "$(awk -v v="$g" -v f="$f" 'BEGIN{printf "%d", v*f}')" \
        "$(awk -v v="$b" -v f="$f" 'BEGIN{printf "%d", v*f}')"
}

# mezcla un color con blanco (t=0..1):  tint "#rrggbb" 0.75
tint() {
    local h=${1#\#} t=$2 r g b
    r=$((16#${h:0:2})); g=$((16#${h:2:2})); b=$((16#${h:4:2}))
    printf '#%02x%02x%02x' \
        "$(awk -v v="$r" -v t="$t" 'BEGIN{printf "%d", v+(255-v)*t}')" \
        "$(awk -v v="$g" -v t="$t" 'BEGIN{printf "%d", v+(255-v)*t}')" \
        "$(awk -v v="$b" -v t="$t" 'BEGIN{printf "%d", v+(255-v)*t}')"
}

FRONT=${accent,,}                 # reemplaza #5294e2 (cara frontal)
BACK=$(shade "$FRONT" 0.82)       # reemplaza #4877b1 (parte trasera)
GLYPH=$(shade "$FRONT" 0.35)      # reemplaza #1d344f (símbolo interior: documentos, música...)
# color muy oscuro (p. ej. e-ink): el glifo oscuro no se vería → lo aclaramos
lum=$(( (16#${FRONT:1:2}*299 + 16#${FRONT:3:2}*587 + 16#${FRONT:5:2}*114) / 1000 ))
[ "$lum" -lt 90 ] && GLYPH=$(tint "$FRONT" 0.8)

rm -rf "$OUT.new"; mkdir -p "$OUT.new"
dirs=()
count=0
for size in "${SIZES[@]}"; do
    src="$BASE/$size/places"
    [ -d "$src" ] || continue
    mkdir -p "$OUT.new/$size/places"
    for f in "$src"/folder-blue.svg "$src"/folder-blue-*.svg "$src"/user-blue.svg "$src"/user-blue-*.svg; do
        [ -e "$f" ] || continue
        name=$(basename "$f"); new=${name/-blue/}
        sed -e "s/#5294e2/$FRONT/Ig" -e "s/#4877b1/$BACK/Ig" -e "s/#1d344f/$GLYPH/Ig" \
            "$f" > "$OUT.new/$size/places/$new"
        count=$((count + 1))
    done
    dirs+=("$size/places")
done

if [ "$count" -eq 0 ]; then
    echo "[recolor_icons] no encontré carpetas folder-blue*.svg en $BASE; omito" >&2
    rm -rf "$OUT.new"; exit 0
fi

{
    echo "[Icon Theme]"
    echo "Name=Shell-Papirus"
    echo "Comment=Papirus con carpetas recoloreadas por el tema (generado por apply_theme.sh)"
    echo "Inherits=$PARENT"
    echo "Example=folder"
    echo
    echo "Directories=$(IFS=,; echo "${dirs[*]}")"
    for d in "${dirs[@]}"; do
        echo
        echo "[$d]"
        echo "Context=Places"
        echo "Size=${d%%x*}"
        echo "Type=Fixed"
    done
} > "$OUT.new/index.theme"

rm -rf "$OUT"; mv "$OUT.new" "$OUT"
# actualiza la fecha para que GTK/Qt detecten el cambio
touch "$OUT"
echo "[recolor_icons] $count iconos → $OUT (acento $FRONT, hereda de $PARENT)" >&2
