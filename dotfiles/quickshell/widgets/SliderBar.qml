import QtQuick
import "../core"

// Barra tipo "pastilla" (volumen / brillo). `value` va de 0 a 1.
// Emite moved(v) mientras arrastras; quien la usa decide qué hacer con el valor.
Item {
    id: root

    property real value: 0
    property string icon: ""
    signal moved(real v)

    implicitHeight: 30

    Rectangle {
        id: track
        anchors.fill: parent
        radius: height / 2
        color: Theme.cardHi

        Rectangle {
            id: fill
            height: parent.height
            width: Math.max(height, parent.width * Math.max(0, Math.min(1, root.value)))
            radius: height / 2
            color: Theme.accent

            Behavior on width {
                enabled: !drag.pressed
                NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
            }

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                text: root.icon
                color: Theme.accentText
                font.family: Theme.iconFont
                font.pixelSize: 13
            }
        }
    }

    MouseArea {
        id: drag
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        function setFrom(x) { root.moved(Math.max(0, Math.min(1, x / width))) }
        onPressed: m => setFrom(m.x)
        onPositionChanged: m => { if (pressed) setFrom(m.x) }
    }
}
