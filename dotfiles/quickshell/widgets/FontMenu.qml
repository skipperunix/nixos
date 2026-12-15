import QtQuick
import Quickshell
import "../core"

// Selector de fuentes: lista con búsqueda, cada fila se dibuja con su propia fuente.
//   Enter / clic en "Interfaz"   → fuente del shell + GTK (Settings.uiFont)
//   Shift+Enter / clic en "Terminal" → fuente de kitty (Settings.monoFont)
// Los iconos del shell usan Theme.iconFont (otra fuente), así que cambiar la de texto no los rompe.
Item {
    id: root
    focus: true

    // Para añadir otra fuente: una línea con su nombre EXACTO de fontconfig (fc-list : family).
    readonly property var catalog: [
        "Adwaita Sans",
        "Google Sans Flex",
        "Maple Mono NF",
        "Adwaita Mono",
        "Monocraft",
        "SFMono Nerd Font",
        "SFPro Nerd Font",       // @sf-pro  (scripts/install_sf_pro_nerd.sh ajusta este nombre al real)
        "Pixelcastle",           // @pixelcastle  (scripts/install_pixelcastle.sh ajusta este nombre al real)
        "Jacquard 24",
        "JetBrainsMono Nerd Font"
    ]

    property string query: ""
    readonly property var filtered:
        catalog.filter(n => n.toLowerCase().indexOf(query.toLowerCase()) !== -1)

    function apply(kind, name) { if (name) ShellState.applyFont(kind, name) }

    function handleKey(e) {
        if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab) {
            list.incrementCurrentIndex(); e.accepted = true
        } else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab) {
            list.decrementCurrentIndex(); e.accepted = true
        } else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
            apply((e.modifiers & Qt.ShiftModifier) ? "mono" : "ui", filtered[list.currentIndex])
            e.accepted = true
        }
    }

    onFilteredChanged: list.currentIndex = 0
    Component.onCompleted: search.focusInput()

    SearchBar {
        id: search
        x: 16; y: 16
        width: parent.width - 32
        label: "Seleccionar fuente"
        placeholder: "Buscar fuentes…"
        onTextChanged: root.query = text
        onKey: e => root.handleKey(e)
    }

    ListView {
        id: list
        x: 16; y: 64
        width: parent.width - 32
        height: parent.height - 64 - 34
        clip: true
        spacing: 4
        model: root.filtered
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: 0

        delegate: Rectangle {
            id: row
            required property string modelData
            required property int index
            readonly property bool isCurrent: ListView.isCurrentItem
            readonly property bool isUi: Settings.uiFont === modelData
            readonly property bool isMono: Settings.monoFont === modelData

            width: ListView.view.width
            height: 62
            radius: 14
            color: isCurrent ? Theme.cardHi : "transparent"

            // la muestra usa la propia fuente (no Theme.font)
            Column {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                spacing: 3
                Text {
                    text: row.modelData
                    color: Theme.text
                    font.family: row.modelData
                    font.pixelSize: 15
                }
                Text {
                    text: "Aa Bb Cc 0123 {}[]() → ≠"
                    color: Theme.subtext
                    font.family: row.modelData
                    font.pixelSize: 11
                }
            }

            Row {
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                spacing: 5
                Repeater {
                    model: [ { kind: "ui", label: "Interfaz" }, { kind: "mono", label: "Terminal" } ]
                    delegate: Rectangle {
                        id: chip
                        required property var modelData
                        readonly property bool active: modelData.kind === "ui" ? row.isUi : row.isMono
                        width: 64; height: 26; radius: 13
                        color: active ? Theme.accent : (chipMouse.containsMouse ? Theme.border : Theme.card)
                        Behavior on color { ColorAnimation { duration: 120 } }
                        Text {
                            anchors.centerIn: parent
                            text: chip.modelData.label
                            color: chip.active ? Theme.accentText : Theme.text
                            font.family: Theme.font
                            font.pixelSize: 10
                        }
                        MouseArea {
                            id: chipMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.apply(chip.modelData.kind, row.modelData)
                        }
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                z: -1
                hoverEnabled: true
                onEntered: list.currentIndex = row.index
            }
        }
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 18
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12
        text: "Enter interfaz  ·  Shift+Enter terminal  ·  Esc cerrar"
        color: Theme.subtext
        opacity: 0.7
        font.family: Theme.font
        font.pixelSize: 10
    }
}
