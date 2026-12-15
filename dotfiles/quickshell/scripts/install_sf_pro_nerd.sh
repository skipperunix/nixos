#!/usr/bin/env bash
# install_sf_pro_nerd.sh — descarga SF Pro de Apple, la parchea con Nerd Fonts y la instala en tu HOME.
#
# Por qué un script y no un paquete de Nix: SF Pro es de Apple (no redistribuible), así que se baja
# directo de Apple en TU equipo, igual que hace el paquete nerd-fonts-apple del AUR. Se ejecuta una vez.
#
#   bash ~/.config/quickshell/scripts/install_sf_pro_nerd.sh
#
# Resultado: ~/.local/share/fonts/SF-Pro-Nerd/*.otf  (fontconfig las ve sin reconstruir NixOS)
set -euo pipefail

URL="https://devimages-cdn.apple.com/design/resources/download/SF-Pro.dmg"
DEST="$HOME/.local/share/fonts/SF-Pro-Nerd"

# herramientas: si no están en el PATH, se piden con `nix shell` y se reejecuta el script
need=(7zz nerd-font-patcher curl fc-scan)
missing=()
for c in "${need[@]}"; do command -v "$c" >/dev/null 2>&1 || missing+=("$c"); done
if ((${#missing[@]})) && [ -z "${SF_PRO_IN_NIX_SHELL:-}" ]; then
    echo "Faltan: ${missing[*]} — reintento dentro de nix shell…"
    SF_PRO_IN_NIX_SHELL=1 exec nix shell nixpkgs#_7zz nixpkgs#nerd-font-patcher nixpkgs#curl nixpkgs#fontconfig \
        -c bash "$0" "$@"
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cd "$work"

echo "→ descargando SF-Pro.dmg…"
curl -fL --progress-bar -o SF-Pro.dmg "$URL"

echo "→ extrayendo…"
7zz x -y -bso0 -bsp0 SF-Pro.dmg >/dev/null || true            # el dmg trae un .pkg dentro
pkg="$(find . -name '*.pkg' -print -quit)"
[ -n "$pkg" ] || { echo "no encontré el .pkg dentro del dmg (¿cambió Apple el formato?)" >&2; exit 1; }
mkdir pkg && (cd pkg && 7zz x -y -bso0 -bsp0 "../$pkg" >/dev/null)
payload="$(find pkg -name 'Payload*' -print -quit)"
[ -n "$payload" ] || { echo "no encontré el Payload del .pkg" >&2; exit 1; }
mkdir fonts && (cd fonts && 7zz x -y -bso0 -bsp0 "../$payload" >/dev/null)

mapfile -t src < <(find fonts -type f \( -iname 'SF-Pro*.otf' -o -iname 'SF-Pro*.ttf' \) ! -iname '*Rounded*' | sort)
((${#src[@]})) || { echo "no hay archivos SF-Pro*.otf/ttf en el paquete" >&2; exit 1; }
echo "→ parcheando ${#src[@]} archivos (puede tardar unos minutos)…"

mkdir -p patched
for f in "${src[@]}"; do
    nerd-font-patcher -q -c "$f" -out patched >/dev/null 2>&1 || echo "  (falló: $f)" >&2
done
ls patched/* >/dev/null 2>&1 || { echo "el parcheador no generó nada" >&2; exit 1; }

mkdir -p "$DEST"
cp -f patched/* "$DEST"/
fc-cache -f "$DEST"

echo
echo "Listo. Familias instaladas:"
families="$(fc-scan --format '%{family[0]}\n' "$DEST"/* | sort -u)"
echo "$families"

# Deja FontMenu.qml con el nombre real (el más corto si hay varias familias).
detected="$(echo "$families" | awk '{print length, $0}' | sort -n | head -1 | cut -d' ' -f2-)"
menu="$HOME/.config/quickshell/widgets/FontMenu.qml"
if [ -n "$detected" ] && [ -w "$menu" ]; then
    sed -i -E "s|\"[^\"]*\"(,[[:space:]]*// @sf-pro)|\"$detected\"\1|" "$menu"
    echo "FontMenu.qml → \"$detected\""
else
    echo "Pon \"$detected\" a mano en la línea @sf-pro de widgets/FontMenu.qml"
fi
