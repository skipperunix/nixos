pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Ajustes persistentes del shell (JSON): lo que el usuario cambia desde la interfaz.
// Archivo: ~/.local/state/shell/settings.json  (lo crea start.sh; se puede editar a mano,
// Quickshell lo recarga solo). Cualquier widget lee `Settings.x` y se actualiza solo.
Singleton {
    id: root

    property alias uiFont:    adapter.uiFont       // fuente de texto del shell (+ GTK)
    property alias monoFont:  adapter.monoFont     // fuente de la terminal (kitty)
    property alias iconFont:  adapter.iconFont     // fuente de los glifos
    property alias notchGap:  adapter.notchGap     // px entre el borde inferior del notch y las ventanas
    property alias nightLight: adapter.nightLight
    property alias nightTemp: adapter.nightTemp    // Kelvin
    property alias dnd:       adapter.dnd          // No molestar
    property alias pillMode:  adapter.pillMode     // píldora flotante fija (SUPER + TAB)

    // Alto del notch cerrado y gaps_out de Hyprland (20 = valor por defecto de Hyprland).
    // Si cambias `general.gaps_out` en hypr/, iguala `gapsOut` aquí.
    readonly property int notchHeight: 32
    readonly property int gapsOut: 20

    // Píldora flotante (modo SUPER + TAB): alto y distancia al borde superior de la pantalla.
    readonly property int pillHeight: 34
    readonly property int pillTop: 10

    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.local/state/shell/settings.json"
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            // primer arranque: aún no existe → se crea con los valores por defecto
            if (error === FileViewError.FileNotFound)
                writeAdapter()
        }

        adapter: JsonAdapter {
            id: adapter
            property string uiFont:   "JetBrainsMono Nerd Font"
            property string monoFont: "JetBrainsMono Nerd Font"
            property string iconFont: "JetBrainsMono Nerd Font"
            property int    notchGap: 10
            property bool   nightLight: false
            property int    nightTemp: 4000
            property bool   dnd: false
            property bool   pillMode: false
        }
    }
}
