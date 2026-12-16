pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Modo rendimiento: apaga blur, sombras y animaciones de Hyprland sin tocar
// el resto de la configuración. Se controla desde el centro de control o con
// SUPER + SHIFT + P (IPC: `qs ipc call performance toggle`).
Singleton {
    id: root

    property bool enabled: false

    function init() {
        readState.running = true
    }

    function setEnabled(on) {
        if (enabled === on) return
        enabled = on
        apply()
    }

    function toggle() {
        setEnabled(!enabled)
    }

    function apply() {
        const value = enabled ? "false" : "true"
        const code = 'hl.config({ ["decoration.blur.enabled"] = ' + value +
            ', ["decoration.shadow.enabled"] = ' + value +
            ', ["animations.enabled"] = ' + value + ' })'
        Quickshell.execDetached(["hyprctl", "eval", code])
    }

    // Sincroniza el estado si Quickshell se reinicia con el modo ya activo.
    Process {
        id: readState
        command: ["sh", "-c",
            "hyprctl -j getoption decoration:blur:enabled; " +
            "hyprctl -j getoption decoration:shadow:enabled; " +
            "hyprctl -j getoption animations:enabled"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n").filter(l => l.length > 0)
                if (lines.length === 0) return
                let allOff = true
                for (const line of lines) {
                    try {
                        allOff = allOff && JSON.parse(line).bool === false
                    } catch (e) {
                        allOff = false
                    }
                }
                root.enabled = allOff
            }
        }
    }
}
