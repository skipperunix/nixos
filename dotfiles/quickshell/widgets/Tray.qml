import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import "../core"

// Bandeja del sistema (StatusNotifierItem): LocalSend, Discord, nm-applet, etc.
// Clic izq = activar · clic der = menú · clic medio = acción secundaria.
// (En LocalSend activa "minimizar a la bandeja" en sus ajustes para que aparezca aquí.)
Row {
    id: root
    spacing: 6

    readonly property int count: SystemTray.items.values.length

    Repeater {
        model: SystemTray.items

        delegate: Item {
            id: slot
            required property var modelData
            width: 32; height: 32

            Rectangle {
                anchors.fill: parent
                radius: 10
                color: mouse.containsMouse ? Theme.cardHi : Theme.card
                Behavior on color { ColorAnimation { duration: 120 } }
            }

            IconImage {
                anchors.centerIn: parent
                width: 18; height: 18
                source: slot.modelData.icon
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

                function showMenu(m) {
                    if (!slot.modelData.hasMenu) return
                    const p = slot.mapToItem(null, m.x, m.y)
                    slot.modelData.display(slot.QsWindow.window, p.x, p.y)
                }

                onClicked: m => {
                    if (m.button === Qt.LeftButton) {
                        if (slot.modelData.onlyMenu) showMenu(m)
                        else slot.modelData.activate()
                    } else if (m.button === Qt.MiddleButton) {
                        slot.modelData.secondaryActivate()
                    } else {
                        showMenu(m)
                    }
                }
            }
        }
    }
}
