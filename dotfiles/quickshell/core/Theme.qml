pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Variables globales de color (reactivas).
//
// Flujo:  apply_theme.sh → ~/.cache/shell/colors.json (paleta completa + metadatos)
//         FileView vigila el archivo → JsonAdapter actualiza `j`
//         → las propiedades de abajo cambian (con animación)
//         → TODO widget que use Theme.xxx se recolorea solo.
//
// La paleta es la de themes/<tema>/palette.json: FIJA, no depende del fondo
// (salvo el tema dinámico "material-you", que la saca del fondo con matugen).
Singleton {
    id: root

    // ── paleta ─────────────────────────────────────────────────────────────
    property color bg:       j.bg        // fondo base (terminal, ventanas)
    property color card:     j.surface   // tarjetas / superficies
    property color cardHi:   j.surface2  // hover / selección
    property color border:   j.border
    property color fg:       j.fg        // texto
    property color fgDim:    j.fgDim     // texto secundario
    property color accent:   j.accent
    property color accentText: j.accentText  // texto sobre el acento
    property color red:      j.red
    property color green:    j.green
    property color yellow:   j.yellow
    property color blue:     j.blue
    property color magenta:  j.magenta
    property color cyan:     j.cyan
    property color orange:   j.orange

    Behavior on bg       { ColorAnimation { duration: 450 } }
    Behavior on card     { ColorAnimation { duration: 450 } }
    Behavior on cardHi   { ColorAnimation { duration: 450 } }
    Behavior on border   { ColorAnimation { duration: 450 } }
    Behavior on fg       { ColorAnimation { duration: 450 } }
    Behavior on fgDim    { ColorAnimation { duration: 450 } }
    Behavior on accent   { ColorAnimation { duration: 450 } }
    Behavior on accentText { ColorAnimation { duration: 450 } }
    Behavior on red      { ColorAnimation { duration: 450 } }
    Behavior on green    { ColorAnimation { duration: 450 } }
    Behavior on yellow   { ColorAnimation { duration: 450 } }
    Behavior on blue     { ColorAnimation { duration: 450 } }
    Behavior on magenta  { ColorAnimation { duration: 450 } }
    Behavior on cyan     { ColorAnimation { duration: 450 } }
    Behavior on orange   { ColorAnimation { duration: 450 } }

    // ── alias semánticos (los que usan los widgets) ────────────────────────
    // En temas oscuros el notch es un poco más oscuro que el fondo; en claros, igual.
    readonly property color notch:   mode === "light" ? bg : Qt.darker(bg, 1.25)
    readonly property color text:    fg
    readonly property color subtext: fgDim

    // ── tipografía / medidas ───────────────────────────────────────────────
    // font     = fuente de TEXTO de toda la interfaz (se cambia en el panel "Fuentes").
    // iconFont = fuente de los glifos (Nerd Font); los iconos siempre usan esta.
    readonly property string font: Settings.uiFont
    readonly property string iconFont: Settings.iconFont
    readonly property int radius: 18

    // ── metadatos que escribe apply_theme.sh ───────────────────────────────
    readonly property string themeName: j.theme
    readonly property string wallpaper: j.wallpaper
    readonly property string mode:      j.mode      // "dark" | "light"
    readonly property bool   dynamic:   j.dynamic   // true = colores salen del fondo

    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.cache/shell/colors.json"
        blockLoading: true          // evita el parpadeo de colores por defecto
        watchChanges: true
        onFileChanged: reload()
        onLoadFailed: {}            // sin archivo todavía → valores por defecto

        adapter: JsonAdapter {
            id: j
            // valores por defecto = gruvbox
            property string bg:       "#282828"
            property string surface:  "#3c3836"
            property string surface2: "#504945"
            property string border:   "#665c54"
            property string fg:       "#ebdbb2"
            property string fgDim:    "#a89984"
            property string accent:   "#fabd2f"
            property string accentText: "#282828"
            property string red:      "#fb4934"
            property string green:    "#b8bb26"
            property string yellow:   "#fabd2f"
            property string blue:     "#83a598"
            property string magenta:  "#d3869b"
            property string cyan:     "#8ec07c"
            property string orange:   "#fe8019"

            property string theme:     "gruvbox"
            property string wallpaper: ""
            property string mode:      "dark"
            property bool   dynamic:   false
        }
    }
}
