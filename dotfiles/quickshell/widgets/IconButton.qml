import QtQuick
import "../core"

// Botón de icono (glifo Nerd Font) reutilizable.
Item {
    id: root

    property string icon: ""
    property int size: 15
    property color color: Theme.text
    signal clicked()

    implicitWidth: size + 14
    implicitHeight: size + 12
    opacity: enabled ? 1 : 0.35

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Theme.cardHi
        opacity: mouse.containsMouse && root.enabled ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 120 } }
    }

    Text {
        anchors.centerIn: parent
        text: root.icon
        color: root.color
        font.family: Theme.iconFont
        font.pixelSize: root.size
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
