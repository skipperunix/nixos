import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Widgets
import "../core"

// Selector de fondos DEL TEMA ACTUAL: lee themes/<tema>/wallpapers/.
// Con un tema de paleta fija solo cambia la imagen (los colores no se tocan);
// con el tema dinámico (material-you) también re-extrae los colores del fondo.
Item {
    id: root
    focus: true

    property string query: ""
    readonly property string dir: ShellState.themesDir + "/" + Theme.themeName + "/wallpapers"

    function syncIndex() {
        for (let i = 0; i < folder.count; i++) {
            if (folder.get(i, "filePath") === Theme.wallpaper) { list.currentIndex = i; return }
        }
        list.currentIndex = 0
    }

    function apply() {
        if (list.count === 0 || list.currentIndex < 0) return
        ShellState.applyWall(folder.get(list.currentIndex, "filePath"))
    }

    function handleKey(e) {
        if (e.key === Qt.Key_Right || e.key === Qt.Key_Tab) {
            list.incrementCurrentIndex(); e.accepted = true
        } else if (e.key === Qt.Key_Left || e.key === Qt.Key_Backtab) {
            list.decrementCurrentIndex(); e.accepted = true
        } else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
            apply(); e.accepted = true
        }
    }

    FolderListModel {
        id: folder
        folder: "file://" + root.dir
        // el filtro de búsqueda se aplica al nombre del archivo
        nameFilters: ["jpg", "jpeg", "png", "webp"].map(e => "*" + root.query + "*." + e)
        caseSensitive: false
        showDirs: false
        sortField: FolderListModel.Name
        onStatusChanged: if (status === FolderListModel.Ready) root.syncIndex()
    }
    Component.onCompleted: search.focusInput()

    SearchBar {
        id: search
        x: 16; y: 16
        width: parent.width - 32
        label: "Seleccionar fondo"
        placeholder: "Buscar fondos…"
        onTextChanged: root.query = text
        onKey: e => root.handleKey(e)
    }

    ListView {
        id: list
        x: 16; y: 64
        width: parent.width - 32
        height: 148
        orientation: ListView.Horizontal
        spacing: 12
        clip: true
        model: folder
        highlightRangeMode: ListView.ApplyRange
        preferredHighlightBegin: 0
        preferredHighlightEnd: width
        highlightMoveDuration: 200

        delegate: Rectangle {
            id: card
            required property string filePath
            required property string fileName
            required property url fileUrl
            required property int index
            readonly property bool isCurrent: ListView.isCurrentItem
            readonly property bool isActive: filePath === Theme.wallpaper

            width: 196; height: 148
            radius: 14
            color: Theme.card
            border.width: isCurrent ? 2 : 0
            border.color: Theme.accent

            ClippingRectangle {
                x: 8; y: 8
                width: parent.width - 16; height: 102
                radius: 9
                color: Theme.cardHi
                Image {
                    anchors.fill: parent
                    source: card.fileUrl
                    sourceSize: Qt.size(360, 210)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }

            Text {
                x: 10; y: 116
                width: parent.width - 20
                horizontalAlignment: Text.AlignHCenter
                text: (card.isActive ? "● " : "") + card.fileName
                elide: Text.ElideMiddle
                color: card.isCurrent ? Theme.accent : Theme.subtext
                font.family: Theme.font
                font.pixelSize: 11
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: { list.currentIndex = card.index; root.apply() }
            }
        }
    }

    // estado vacío
    Text {
        visible: list.count === 0
        anchors.centerIn: list
        horizontalAlignment: Text.AlignHCenter
        text: (root.query === "" ? "Este tema aún no tiene fondos.\nPon imágenes en:\n" : "Sin resultados en:\n") + root.dir
        color: Theme.subtext
        font.family: Theme.font
        font.pixelSize: 11
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 18
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12
        text: Theme.themeName + (Theme.dynamic ? "  ✦ los colores salen del fondo" : "  ·  paleta fija")
        color: Theme.subtext
        opacity: 0.7
        font.family: Theme.font
        font.pixelSize: 10
    }
    Text {
        anchors.right: parent.right
        anchors.rightMargin: 18
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12
        text: (list.count > 0 ? (list.currentIndex + 1) + "/" + list.count + "   ·   " : "") + "← → navegar  ·  Enter aplicar"
        color: Theme.subtext
        opacity: 0.7
        font.family: Theme.font
        font.pixelSize: 10
    }
}
