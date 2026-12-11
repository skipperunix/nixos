import QtQuick
import Quickshell
import "../core"
import "../services"

// Panel "Avisos": historial de notificaciones + interruptor de No molestar.
// Clic en una notificación = descartarla. SUPER + N abre/cierra el panel.
Item {
    id: root
    focus: true

    Row {
        id: head
        x: 16; y: 16
        width: parent.width - 32
        height: 34
        spacing: 8

        Text {
            width: parent.width - dndBtn.width - clearBtn.width - 16
            anchors.verticalCenter: parent.verticalCenter
            text: "Avisos" + (Notifs.count > 0 ? "  ·  " + Notifs.count : "")
            color: Theme.accent
            font.family: Theme.font
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }

        Rectangle {
            id: dndBtn
            width: 118; height: 30; radius: 15
            anchors.verticalCenter: parent.verticalCenter
            color: Settings.dnd ? Theme.accent : (dndMouse.containsMouse ? Theme.cardHi : Theme.card)
            Behavior on color { ColorAnimation { duration: 120 } }
            Row {
                anchors.centerIn: parent
                spacing: 6
                Text {
                    text: Settings.dnd ? "\uf1f6" : "\uf0f3"
                    color: Settings.dnd ? Theme.accentText : Theme.text
                    font.family: Theme.iconFont
                    font.pixelSize: 12
                    anchors.verticalCenter: parent.verticalCenter
                }
                Text {
                    text: "No molestar"
                    color: Settings.dnd ? Theme.accentText : Theme.text
                    font.family: Theme.font
                    font.pixelSize: 11
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
            MouseArea {
                id: dndMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Notifs.toggleDnd()
            }
        }

        Rectangle {
            id: clearBtn
            width: 70; height: 30; radius: 15
            anchors.verticalCenter: parent.verticalCenter
            opacity: Notifs.count > 0 ? 1 : 0.4
            color: clearMouse.containsMouse && Notifs.count > 0 ? Theme.cardHi : Theme.card
            Text {
                anchors.centerIn: parent
                text: "Limpiar"
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 11
            }
            MouseArea {
                id: clearMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Notifs.clearAll()
            }
        }
    }

    // vacío
    Column {
        anchors.centerIn: parent
        spacing: 4
        visible: Notifs.count === 0
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Todo al día"
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Settings.dnd ? "No molestar está activado" : "No hay notificaciones nuevas"
            color: Theme.subtext
            font.family: Theme.font
            font.pixelSize: 11
        }
    }

    ListView {
        x: 16; y: 60
        width: parent.width - 32
        height: parent.height - 60 - 34
        clip: true
        spacing: 6
        visible: Notifs.count > 0
        model: Notifs.model
        boundsBehavior: Flickable.StopAtBounds

        delegate: Rectangle {
            id: item
            required property var modelData
            width: ListView.view.width
            height: txt.implicitHeight + 18
            radius: 14
            color: itemMouse.containsMouse ? Theme.cardHi : Theme.card
            Behavior on color { ColorAnimation { duration: 120 } }

            Column {
                id: txt
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.margins: 12
                spacing: 2
                Text {
                    width: parent.width
                    text: item.modelData.appName
                    elide: Text.ElideRight
                    color: Theme.accent
                    font.family: Theme.font
                    font.pixelSize: 9
                }
                Text {
                    width: parent.width
                    text: item.modelData.summary
                    elide: Text.ElideRight
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }
                Text {
                    width: parent.width
                    visible: text !== ""
                    text: item.modelData.body
                    textFormat: Text.PlainText
                    maximumLineCount: 2
                    wrapMode: Text.WordWrap
                    elide: Text.ElideRight
                    color: Theme.subtext
                    font.family: Theme.font
                    font.pixelSize: 11
                }
            }
            MouseArea {
                id: itemMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: item.modelData.dismiss()
            }
        }
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 18
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12
        text: "Clic descarta  ·  Esc cerrar"
        color: Theme.subtext
        opacity: 0.7
        font.family: Theme.font
        font.pixelSize: 10
    }
}
