import QtQuick
import Quickshell
import Quickshell.Io
import "../core"

// Historial del portapapeles (cliphist). Requiere que corra:
//   wl-paste --type text  --watch cliphist store
//   wl-paste --type image --watch cliphist store      (ya está en hypr/modules/autostart.lua)
// ↑ ↓ moverte · Enter copia la entrada · Ctrl+D la borra · escribe para filtrar
Item {
    id: root
    focus: true

    property var entries: []          // líneas crudas de `cliphist list`: "<id>\t<texto>"
    property string query: ""

    readonly property var filtered: {
        const q = query.toLowerCase()
        return entries.filter(l => q === "" || l.toLowerCase().indexOf(q) !== -1)
    }
    onFilteredChanged: list.currentIndex = 0

    function reload() { listProc.running = true }

    // texto visible de una línea (sin el id)
    function label(line) {
        const i = line.indexOf("\t")
        return (i >= 0 ? line.slice(i + 1) : line).replace(/\s+/g, " ").trim()
    }

    function copy(line) {
        if (!line) return
        ShellState.close()
        // cliphist decode necesita la línea completa (con su id) por stdin
        Quickshell.execDetached(["sh", "-c", "printf '%s\\n' \"$1\" | cliphist decode | wl-copy", "sh", line])
    }

    function remove(line) {
        if (!line) return
        Quickshell.execDetached(["sh", "-c", "printf '%s\\n' \"$1\" | cliphist delete", "sh", line])
        delayedReload.restart()
    }

    Timer { id: delayedReload; interval: 250; onTriggered: root.reload() }

    Process {
        id: listProc
        running: true
        command: ["sh", "-c", "cliphist list | head -n 200"]
        stdout: StdioCollector {
            onStreamFinished: root.entries = text.split("\n").filter(l => l.length > 0)
        }
    }
    Component.onCompleted: search.focusInput()

    function handleKey(e) {
        if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab) {
            list.incrementCurrentIndex(); e.accepted = true
        } else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab) {
            list.decrementCurrentIndex(); e.accepted = true
        } else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
            copy(filtered[list.currentIndex]); e.accepted = true
        } else if (e.key === Qt.Key_D && (e.modifiers & Qt.ControlModifier)) {
            remove(filtered[list.currentIndex]); e.accepted = true
        }
    }

    SearchBar {
        id: search
        x: 16; y: 16
        width: parent.width - 32
        label: "Portapapeles"
        placeholder: "Buscar…"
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
            required property string modelData
            required property int index
            readonly property bool isCurrent: ListView.isCurrentItem

            width: ListView.view.width
            height: 36
            radius: 10
            color: isCurrent ? Theme.cardHi : "transparent"

            Rectangle {
                visible: row.isCurrent
                width: 3; height: 16; radius: 1.5
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.accent
            }
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                text: root.label(row.modelData)
                elide: Text.ElideRight
                color: row.isCurrent ? Theme.text : Theme.subtext
                font.family: Theme.font
                font.pixelSize: 11
            }
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: list.currentIndex = row.index
                onClicked: root.copy(row.modelData)
            }
        }
    }

    Text {
        visible: root.filtered.length === 0
        anchors.centerIn: list
        horizontalAlignment: Text.AlignHCenter
        text: root.entries.length === 0
            ? "Historial vacío.\n¿Está corriendo `wl-paste --watch cliphist store`?"
            : "Sin resultados"
        color: Theme.subtext
        font.family: Theme.font
        font.pixelSize: 11
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 18
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12
        text: "Enter copiar  ·  Ctrl+D borrar  ·  Esc cerrar"
        color: Theme.subtext
        opacity: 0.7
        font.family: Theme.font
        font.pixelSize: 10
    }
}
