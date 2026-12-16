//@ pragma Env QS_ICON_THEME=Papirus-Dark
//@ pragma DropExpensiveFonts
import QtQuick
import Quickshell
import Quickshell.Io
import "core"
import "services"
import "widgets"
import "widgets/Notch"

// Archivo raíz: solo ensambla piezas. Toda la lógica vive en widgets/ y core/.
ShellRoot {
    // Los singletons se crean al primer uso; esto arranca los servicios desde el inicio
    // (luz nocturna restaurada, servidor de notificaciones, estado de Wi-Fi).
    Component.onCompleted: { Net.init(); Performance.init(); NightLight.init(); Notifs.init() }

    // Tarjetas flotantes de notificación
    NotifPopups {}

    // Un notch por monitor. Solo el del monitor con foco se expande.
    Variants {
        model: Quickshell.screens

        delegate: Component {
            Notch {
                required property var modelData
                screen: modelData
            }
        }
    }

    // Control desde fuera (atajos de Hyprland):
    //   qs ipc call notch toggle launcher|themes|walls|control|power|clipboard|fonts|notifs
    //   qs ipc call notch togglePill     (píldora flotante fija ⇄ notch)
    //   qs ipc call notch close
    IpcHandler {
        target: "notch"

        function toggle(mode: string): void { console.log("[ipc] toggle", mode); ShellState.open(mode) }
        function open(mode: string): void   { ShellState.mode = mode }
        function close(): void              { ShellState.close() }
        function togglePill(): void         { ShellState.togglePill() }
    }

    // Modo rendimiento desde Hyprland (SUPER + SHIFT + P):
    //   qs ipc call performance toggle|enable|disable
    IpcHandler {
        target: "performance"

        function toggle(): void  { Performance.toggle() }
        function enable(): void  { Performance.setEnabled(true) }
        function disable(): void { Performance.setEnabled(false) }
    }
}
