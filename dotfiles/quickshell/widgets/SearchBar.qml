import QtQuick
import "../core"

// Barra de búsqueda reutilizable (temas, fondos, launcher, portapapeles).
// Intercepta las teclas ANTES que el TextInput: úsala con onKey para flechas/Enter.
Rectangle {
    id: root

    property string label: ""          // título en color de acento ("Seleccionar tema")
    property string placeholder: ""
    property alias text: input.text
    signal key(var event)

    function focusInput() { input.forceActiveFocus() }

    implicitHeight: 36
    radius: 12
    color: "transparent"
    border.width: 1
    border.color: input.activeFocus ? Theme.accent : Theme.border
    Behavior on border.color { ColorAnimation { duration: 150 } }

    Text {
        id: title
        visible: root.label !== ""
        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        text: root.label
        color: Theme.accent
        font.family: Theme.font
        font.pixelSize: 12
        font.weight: Font.DemiBold
    }

    TextInput {
        id: input
        anchors.left: title.visible ? title.right : parent.left
        anchors.leftMargin: title.visible ? 10 : 12
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.text
        selectionColor: Theme.accent
        selectedTextColor: Theme.accentText
        font.family: Theme.font
        font.pixelSize: 12
        clip: true
        focus: true
        Keys.onPressed: e => root.key(e)

        Text {
            visible: !input.text.length
            text: root.placeholder
            color: Theme.subtext
            opacity: 0.6
            font: input.font
        }
    }
}
