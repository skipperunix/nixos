#!/usr/bin/env bash
# install_pixelcastle.sh — instala la fuente Pixelcastle (Leonhard Katschner / Brave Type, SIL OFL) en tu HOME.
#
#   bash ~/.config/quickshell/scripts/install_pixelcastle.sh                 # la descarga sola
#   bash ~/.config/quickshell/scripts/install_pixelcastle.sh ~/Descargas/Pixelcastle-Font.zip   # o usa tu archivo
#
# Acepta un .zip, un .otf o un .ttf. Resultado: ~/.local/share/fonts/Pixelcastle/
# Al final imprime el nombre EXACTO de la familia: ese es el que va en FontMenu.qml.
set -euo pipefail

URL="https://designbeep.com/wp-content/uploads/2026/04/Pixelcastle-Font.zip"
DEST="$HOME/.local/share/fonts/Pixelcastle"

for c in curl unzip fc-scan fc-cache; do
    command -v "$c" >/dev/null 2>&1 && continue
    if [ -z "${PC_IN_NIX_SHELL:-}" ]; then
        echo "Falta $c — reintento dentro de nix shell…"
        PC_IN_NIX_SHELL=1 exec nix shell nixpkgs#curl nixpkgs#unzip nixpkgs#fontconfig -c bash "$0" "$@"
    fi
    echo "falta $c" >&2; exit 1
done

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

src="${1:-}"
if [ -z "$src" ]; then
    echo "→ descargando Pixelcastle…"
    curl -fL --progress-bar -A "Mozilla/5.0" -o "$work/pixelcastle.zip" "$URL" || {
        echo "No pude descargarla (el sitio puede bloquear curl)." >&2
        echo "Bájala con el navegador desde https://designbeep.com/2026/04/11/pixelcastle-font/ y ejecuta:" >&2
        echo "  bash $0 ~/Descargas/Pixelcastle-Font.zip" >&2
        exit 1
    }
    src="$work/pixelcastle.zip"
fi

mkdir -p "$work/out"
case "${src,,}" in
    *.zip)       unzip -oq "$src" -d "$work/out" ;;
    *.otf|*.ttf) cp "$src" "$work/out/" ;;
    *)           echo "formato no soportado: $src (usa .zip, .otf o .ttf)" >&2; exit 1 ;;
esac

mkdir -p "$DEST"
# solo OTF/TTF (se omiten los WOFF, que son para web); conserva .txt de licencia si vienen
find "$work/out" -type f \( -iname '*.otf' -o -iname '*.ttf' \) -exec cp -f {} "$DEST"/ \;
find "$work/out" -type f \( -iname '*license*' -o -iname '*ofl*' -o -iname 'readme*' \) -exec cp -f {} "$DEST"/ \; 2>/dev/null || true
mapfile -t installed < <(find "$DEST" -maxdepth 1 -type f \( -iname '*.otf' -o -iname '*.ttf' \) | sort)
((${#installed[@]})) || { echo "el archivo no traía .otf/.ttf" >&2; exit 1; }
fc-cache -f "$DEST"

echo
echo "Listo. Familias instaladas:"
families="$(fc-scan --format '%{family[0]}\n' "${installed[@]}" | sort -u)"
echo "$families"

# Deja FontMenu.qml con el nombre real (el más corto si hay varias familias, p. ej. sin "Dingbats").
detected="$(echo "$families" | awk '{print length, $0}' | sort -n | head -1 | cut -d' ' -f2-)"
menu="$HOME/.config/quickshell/widgets/FontMenu.qml"
if [ -n "$detected" ] && [ -w "$menu" ]; then
    sed -i -E "s|\"[^\"]*\"(,[[:space:]]*// @pixelcastle)|\"$detected\"\1|" "$menu"
    echo "FontMenu.qml → \"$detected\""
else
    echo "Pon \"$detected\" a mano en la línea @pixelcastle de widgets/FontMenu.qml"
fi
