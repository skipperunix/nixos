import QtQuick
import Quickshell
import Quickshell.Io
import "../core"

// Selector de temas: lista vertical con búsqueda.
// Cada tema es una CARPETA en themes/<nombre>/ con su paleta FIJA (palette.json)
// y sus propios fondos (wallpapers/). Enter o clic aplica el tema a todo el sistema:
// notch, kitty, GTK3/4 e iconos. El panel sigue abierto para ver el recoloreo en vivo.
Item {
    id: root
    focus: true

    property var themes: []
    property string query: ""
    readonly property var filtered:
        themes.filter(t => t.name.toLowerCase().indexOf(query.toLowerCase()) !== -1)

    function syncIndex() {
        let i = 0
        if (query === "")
            i = Math.max(0, filtered.findIndex(t => t.name === Theme.themeName))
        list.currentIndex = i
    }
    onFilteredChanged: syncIndex()

    function apply() {
        const t = filtered[list.currentIndex]
        if (t) ShellState.applyTheme(t.name)
    }

    function handleKey(e) {
        if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab) {
            list.incrementCurrentIndex(); e.accepted = true
        } else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab) {
            list.decrementCurrentIndex(); e.accepted = true
        } else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
            apply(); e.accepted = true
        }
    }

    // Lista de temas = lo que hay en themes/*/palette.json (lo calcula el script)
    Process {
        running: true
        command: ["bash", ShellState.script, "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.themes = JSON.parse(text) } catch (e) { root.themes = [] }
            }
        }
    }
    Component.onCompleted: search.focusInput()

    SearchBar {
        id: search
        x: 16; y: 16
        width: parent.width - 32
        label: "Seleccionar tema"
        placeholder: "Buscar temas…"
        onTextChanged: root.query = text
        onKey: e => root.handleKey(e)
    }

    ListView {
        id: list
        x: 16; y: 64
        width: parent.width - 32
        height: parent.height - 64 - 34
        clip: true
        spacing: 3
        model: root.filtered
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: 0

        delegate: Rectangle {
            id: row
            required property var modelData
            required property int index
            readonly property bool isCurrent: ListView.isCurrentItem
            readonly property bool isActive: modelData.name === Theme.themeName
            // el tema dinámico muestra los colores vivos del sistema
            readonly property var dots: modelData.dynamic
                ? [Theme.accent, Theme.red, Theme.green, Theme.yellow, Theme.blue, Theme.magenta]
                : modelData.dots

            width: ListView.view.width
            height: 40
            radius: 12
            color: isCurrent ? Theme.cardHi : "transparent"

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData.name + (row.modelData.dynamic ? "  ✦ según el fondo" : "")
                color: row.isActive ? Theme.accent : (row.isCurrent ? Theme.text : Theme.subtext)
                font.family: Theme.font
                font.pixelSize: 12
                font.weight: row.isActive ? Font.DemiBold : Font.Normal
            }

            Row {
                anchors.right: parent.right
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                spacing: 5
                Repeater {
                    model: row.dots
                    delegate: Rectangle {
                        required property var modelData
                        width: 10; height: 10; radius: 5
                        color: modelData
                        border.width: 1
                        border.color: Theme.border
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: list.currentIndex = row.index
                onClicked: { list.currentIndex = row.index; root.apply() }
            }
        }
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 18
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12
        text: "↑ ↓ navegar  ·  Enter aplicar  ·  Esc cerrar"
        color: Theme.subtext
        opacity: 0.7
        font.family: Theme.font
        font.pixelSize: 10
    }
}
