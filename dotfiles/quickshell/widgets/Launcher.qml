import QtQuick
import Quickshell
import "../core"

// Lanzador de aplicaciones (lee los .desktop del sistema).
// Escribe para filtrar · ↑ ↓ para moverte · Enter para abrir.
Item {
    id: root
    focus: true

    property string query: ""

    readonly property var results: {
        const q = query.trim().toLowerCase()
        const all = DesktopEntries.applications.values.filter(a => !a.noDisplay)
        const score = a => {
            const n = a.name.toLowerCase()
            if (n.startsWith(q)) return 0
            if (n.indexOf(q) !== -1) return 1
            if ((a.genericName || "").toLowerCase().indexOf(q) !== -1) return 2
            if ((a.comment || "").toLowerCase().indexOf(q) !== -1) return 3
            return -1
        }
        if (q === "")
            return all.slice().sort((a, b) => a.name.localeCompare(b.name)).slice(0, 80)
        return all.map(a => ({ a: a, s: score(a) }))
                  .filter(x => x.s >= 0)
                  .sort((x, y) => x.s - y.s || x.a.name.localeCompare(y.a.name))
                  .map(x => x.a)
                  .slice(0, 80)
    }
    onResultsChanged: list.currentIndex = 0

    function launch(e) {
        if (!e) return
        ShellState.close()
        if (e.runInTerminal)
            Quickshell.execDetached(["kitty", "-e"].concat(Array.from(e.command)))
        else
            e.execute()
    }

    function handleKey(e) {
        if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab) {
            list.incrementCurrentIndex(); e.accepted = true
        } else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab) {
            list.decrementCurrentIndex(); e.accepted = true
        } else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
            launch(results[list.currentIndex]); e.accepted = true
        }
    }
    Component.onCompleted: search.focusInput()

    SearchBar {
        id: search
        x: 16; y: 14
        width: parent.width - 32
        placeholder: "Buscar aplicaciones…"
        onTextChanged: root.query = text
        onKey: e => root.handleKey(e)
    }

    ListView {
        id: list
        x: 8; y: 60
        width: parent.width - 16
        height: parent.height - 60 - 10
        clip: true
        model: root.results
        spacing: 2
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: 0

        delegate: Rectangle {
            id: row
            required property var modelData
            required property int index
            readonly property bool sel: ListView.isCurrentItem

            width: ListView.view.width
            height: 46
            radius: 12
            color: sel ? Theme.cardHi : "transparent"

            // barrita de acento a la izquierda
            Rectangle {
                visible: row.sel
                width: 3; height: 20; radius: 1.5
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.accent
            }

            Image {
                id: icon
                x: 14
                anchors.verticalCenter: parent.verticalCenter
                width: 28; height: 28
                sourceSize: Qt.size(56, 56)
                source: Quickshell.iconPath(row.modelData.icon, "application-x-executable")
                asynchronous: true
            }
            Column {
                anchors.left: icon.right
                anchors.leftMargin: 12
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1

                Text {
                    width: parent.width
                    text: row.modelData.name
                    elide: Text.ElideRight
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }
                Text {
                    width: parent.width
                    visible: text !== ""
                    text: row.modelData.comment || row.modelData.genericName || ""
                    elide: Text.ElideRight
                    color: Theme.subtext
                    font.family: Theme.font
                    font.pixelSize: 10
                }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: list.currentIndex = row.index
                onClicked: root.launch(row.modelData)
            }
        }
    }
}
