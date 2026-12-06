//@ pragma Env QS_ICON_THEME=Papirus-Dark
import QtQuick
import Quickshell
import Quickshell.Io
import "core"
import "widgets/Notch"

// Archivo raíz: solo ensambla piezas. Toda la lógica vive en widgets/ y core/.
ShellRoot {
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
    //   qs ipc call notch toggle launcher|themes|walls|control|power
    //   qs ipc call notch close
    IpcHandler {
        target: "notch"

        function toggle(mode: string): void { console.log("[ipc] toggle", mode); ShellState.open(mode) }
        function open(mode: string): void   { ShellState.mode = mode }
        function close(): void              { ShellState.close() }
    }
}
