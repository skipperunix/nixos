pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import "../core"

// Servidor de notificaciones propio (hace de mako/dunst: NO debe haber otro demonio corriendo).
//   model  : todas las notificaciones guardadas (lista del panel "Avisos")
//   popups : las que se muestran como tarjeta flotante bajo el notch
// Con "No molestar" las notificaciones se guardan pero no aparece la tarjeta (salvo urgencia crítica).
Singleton {
    id: root

    readonly property var model: server.trackedNotifications
    readonly property int count: server.trackedNotifications.values.length
    property var popups: []

    function init() {}

    function hidePopup(n) { root.popups = root.popups.filter(p => p !== n) }

    function clearAll() {
        const all = server.trackedNotifications.values.slice()
        all.forEach(n => n.dismiss())
        root.popups = []
    }

    function toggleDnd() { Settings.dnd = !Settings.dnd }

    NotificationServer {
        id: server
        keepOnReload: false
        bodySupported: true
        actionsSupported: true
        imageSupported: true

        onNotification: n => {
            n.tracked = true       // sin esto la notificación se descarta
            if (!Settings.dnd || n.urgency === NotificationUrgency.Critical)
                root.popups = root.popups.concat([n])
            n.closed.connect(() => root.hidePopup(n))
        }
    }

    // qs ipc call notifs toggleDnd | clear
    IpcHandler {
        target: "notifs"
        function toggleDnd(): void { root.toggleDnd() }
        function clear(): void { root.clearAll() }
    }
}
