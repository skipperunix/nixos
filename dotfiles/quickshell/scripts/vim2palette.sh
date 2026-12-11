#!/usr/bin/env bash
# vim2palette.sh <esquema.vim>   >   themes/<nombre>/palette.json
#
# Convierte un esquema de colores de vim (líneas `hi Grupo guifg=#xxxxxx guibg=#xxxxxx`)
# en un palette.json para este shell. Es una conversión por heurística: revisa el
# resultado, y ajusta a mano lo que no te guste.
#
#   Normal(bg/fg)→bg/fg · Comment→fgDim · CursorLine→surface · Visual→surface2
#   LineNr/VertSplit→border · String→green · Function→blue · Keyword/Statement→magenta
#   Type→yellow · Constant/Number→orange · Special→cyan · Error→red · acento = Function
#
# Si tu esquema define los colores en variables (let s:rojo = '#...'), este script no los
# ve: usa la lista "colores encontrados" que imprime por stderr para rellenarlo a mano.
set -uo pipefail
f=${1:?uso: vim2palette.sh esquema.vim}
[ -f "$f" ] || { echo "no existe: $f" >&2; exit 1; }
command -v jq >/dev/null || { echo "falta jq" >&2; exit 1; }

# grupo<TAB>fg<TAB>bg  (última definición gana)
table=$(sed -nE 's/^[[:space:]]*(hi|highlight)!?[[:space:]]+([A-Za-z@.]+)[[:space:]]+(.*)$/\2\t\3/p' "$f" | awk -F'\t' '
  { g=$1; fg=""; bg=""
    if (match($2, /guifg=#[0-9A-Fa-f]{6}/)) fg=substr($2, RSTART+6, 7)
    if (match($2, /guibg=#[0-9A-Fa-f]{6}/)) bg=substr($2, RSTART+6, 7)
    if (fg != "" || bg != "") { F[g]=(fg!=""?fg:F[g]); B[g]=(bg!=""?bg:B[g]) } }
  END { for (g in F) print g "\t" F[g] "\t" B[g]; for (g in B) if (!(g in F)) print g "\t\t" B[g] }')

get() {  # grupo campo(2=fg,3=bg) → #hex en minúsculas o vacío
    printf '%s\n' "$table" | awk -F'\t' -v g="$1" -v c="$2" '$1==g {print tolower($c)}' | head -n1
}
pick() { local v; for g in "$@"; do v=$(get "${g%%:*}" "${g##*:}"); [ -n "$v" ] && { echo "$v"; return; }; done; }

bg=$(pick Normal:3)
fg=$(pick Normal:2)
dim=$(pick Comment:2 LineNr:2)
surface=$(pick CursorLine:3 ColorColumn:3 Pmenu:3 StatusLine:3)
surface2=$(pick Visual:3 PmenuSel:3 CursorLine:3)
border=$(pick VertSplit:2 WinSeparator:2 LineNr:2 NonText:2)
green=$(pick String:2 DiffAdd:2 diffAdded:2)
blue=$(pick Function:2 Identifier:2)
magenta=$(pick Keyword:2 Statement:2 Conditional:2)
yellow=$(pick Type:2 WarningMsg:2 Search:3)
orange=$(pick Constant:2 Number:2 Boolean:2)
cyan=$(pick Special:2 Operator:2 PreProc:2)
red=$(pick Error:2 ErrorMsg:2 DiffDelete:2 diffRemoved:2)
accent=$(pick Function:2 Keyword:2 Statement:2)

# luminancia aproximada para decidir modo claro/oscuro
lum() { local h=${1#\#}; echo $(( (16#${h:0:2}*299 + 16#${h:2:2}*587 + 16#${h:4:2}*114) / 1000 )); }
mode=dark; [ -n "$bg" ] && [ "$(lum "$bg")" -gt 140 ] && mode=light

missing=()
for k in bg fg dim surface surface2 border green blue magenta yellow orange cyan red accent; do
    [ -z "${!k}" ] && missing+=("$k")
done

echo "── colores encontrados en $f (más usados primero) ──" >&2
grep -oiE '#[0-9a-f]{6}' "$f" | tr 'A-F' 'a-f' | sort | uniq -c | sort -rn | head -24 >&2
[ ${#missing[@]} -gt 0 ] && echo "── NO encontré: ${missing[*]} (salen como \"#ff00ff\": complétalos a mano) ──" >&2

jq -n --arg mode "$mode" --arg bg "${bg:-#ff00ff}" --arg fg "${fg:-#ff00ff}" --arg dim "${dim:-#ff00ff}" \
      --arg surface "${surface:-${bg:-#ff00ff}}" --arg surface2 "${surface2:-${surface:-#ff00ff}}" \
      --arg border "${border:-${dim:-#ff00ff}}" --arg accent "${accent:-${blue:-#ff00ff}}" \
      --arg red "${red:-#ff00ff}" --arg green "${green:-#ff00ff}" --arg yellow "${yellow:-#ff00ff}" \
      --arg blue "${blue:-#ff00ff}" --arg magenta "${magenta:-#ff00ff}" --arg cyan "${cyan:-#ff00ff}" \
      --arg orange "${orange:-${yellow:-#ff00ff}}" \
      '{mode:$mode, bg:$bg, surface:$surface, surface2:$surface2, border:$border, fg:$fg, fgDim:$dim,
        accent:$accent, accentText:$bg, red:$red, green:$green, yellow:$yellow, blue:$blue,
        magenta:$magenta, cyan:$cyan, orange:$orange}'
