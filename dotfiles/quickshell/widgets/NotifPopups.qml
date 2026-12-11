import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../core"
import "../services"

// Tarjetas flotantes de notificación (esquina superior derecha, en el monitor con foco).
// Con "No molestar" Notifs.popups queda vacío y esta ventana no existe.
PanelWindow {
    id: win

    screen: {
        const m = Hyprland.focusedMonitor
        return (m && Quickshell.screens.find(s => s.name === m.name)) || Quickshell.screens[0]
    }

    visible: Notifs.popups.length > 0
    color: "transparent"
    anchors.top: true
    anchors.right: true
    margins.top: Settings.notchGap + 8
    margins.right: 16
    implicitWidth: 340
    implicitHeight: Math.max(1, stack.implicitHeight)
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:notifs"

    Column {
        id: stack
        width: parent.width
        spacing: 8

        Repeater {
            model: Notifs.popups

            delegate: Rectangle {
                id: card
                required property var modelData

                width: stack.width
                implicitHeight: body.implicitHeight + 24
                height: implicitHeight
                radius: 18
                color: Theme.notch
                border.width: 1
                border.color: Theme.border

                Column {
                    id: body
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.margins: 14
                    spacing: 2
                    Text {
                        width: parent.width
                        text: card.modelData.appName
                        elide: Text.ElideRight
                        color: Theme.accent
                        font.family: Theme.font
                        font.pixelSize: 10
                    }
                    Text {
                        width: parent.width
                        text: card.modelData.summary
                        elide: Text.ElideRight
                        color: Theme.text
                        font.family: Theme.font
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }
                    Text {
                        width: parent.width
                        visible: text !== ""
                        text: card.modelData.body
                        textFormat: Text.PlainText
                        maximumLineCount: 3
                        wrapMode: Text.WordWrap
                        elide: Text.ElideRight
                        color: Theme.subtext
                        font.family: Theme.font
                        font.pixelSize: 12
                    }
                }

                // clic: oculta la tarjeta (la notificación sigue en el panel "Avisos")
                MouseArea {
                    anchors.fill: parent
                    onClicked: Notifs.hidePopup(card.modelData)
                }

                Timer {
                    running: true
                    interval: card.modelData.expireTimeout > 0 ? card.modelData.expireTimeout * 1000 : 5000
                    onTriggered: Notifs.hidePopup(card.modelData)
                }
            }
        }
    }
}
