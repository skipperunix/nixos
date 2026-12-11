import QtQuick
import "../core"

// Tarjeta de ajuste rápido (Wi-Fi, Bluetooth, ...). Se pinta con el acento si está activa.
Rectangle {
    id: root

    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property bool active: false
    signal clicked()

    implicitHeight: 54
    radius: 18
    color: mouse.containsMouse ? Theme.cardHi : Theme.card
    Behavior on color { ColorAnimation { duration: 120 } }

    Row {
        anchors.verticalCenter: parent.verticalCenter
        x: 10
        spacing: 10

        Rectangle {
            width: 34; height: 34; radius: 17
            color: root.active ? Theme.accent : Theme.cardHi
            Behavior on color { ColorAnimation { duration: 200 } }

            Text {
                anchors.centerIn: parent
                text: root.icon
                color: root.active ? Theme.accentText : Theme.text
                font.family: Theme.iconFont
                font.pixelSize: 15
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: root.width - 34 - 30
            spacing: 1

            Text {
                width: parent.width
                text: root.title
                elide: Text.ElideRight
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }
            Text {
                width: parent.width
                text: root.subtitle
                elide: Text.ElideRight
                color: Theme.subtext
                font.family: Theme.font
                font.pixelSize: 10
            }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
