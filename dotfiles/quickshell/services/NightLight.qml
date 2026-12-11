pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../core"

// Luz nocturna con hyprsunset. El proceso vive mientras Settings.nightLight sea true;
// al apagarlo, Quickshell lo termina y hyprsunset restaura el color de la pantalla.
Singleton {
    id: root

    function init() {}
    function toggle() { Settings.nightLight = !Settings.nightLight }

    Process {
        running: Settings.nightLight
        command: ["hyprsunset", "-t", String(Settings.nightTemp)]
    }

    // qs ipc call night toggle
    IpcHandler {
        target: "night"
        function toggle(): void { root.toggle() }
    }
}
