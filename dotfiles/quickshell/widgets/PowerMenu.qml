import QtQuick
import Quickshell
import "../core"

// Menú de energía: ← → para elegir, Enter para ejecutar.
Item {
    id: root
    focus: true

    property int selected: 0

    readonly property var actions: [
        { icon: "", label: "Bloquear",  cmd: ["hyprlock"] },
        { icon: "", label: "Suspender", cmd: ["systemctl", "suspend"] },
        { icon: "", label: "Salir",     cmd: ["loginctl", "terminate-user", Quickshell.env("USER")] },
        { icon: "", label: "Reiniciar", cmd: ["systemctl", "reboot"] },
        { icon: "", label: "Apagar",    cmd: ["systemctl", "poweroff"] }
    ]

    function run(i) {
        const cmd = actions[i].cmd
        ShellState.close()
        Quickshell.execDetached(cmd)
    }

    Keys.onPressed: e => {
        let handled = true
        if (e.key === Qt.Key_Left)       selected = (selected + actions.length - 1) % actions.length
        else if (e.key === Qt.Key_Right) selected = (selected + 1) % actions.length
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) run(selected)
        else handled = false
        e.accepted = handled
    }

    Row {
        anchors.centerIn: parent
        spacing: 8

        Repeater {
            model: root.actions
            delegate: Rectangle {
                id: btn
                required property var modelData
                required property int index
                readonly property bool sel: root.selected === index

                width: 76; height: 76
                radius: 22
                color: sel ? Theme.accent : Theme.card
                Behavior on color { ColorAnimation { duration: 150 } }

                Column {
                    anchors.centerIn: parent
                    spacing: 6
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: btn.modelData.icon
                        color: btn.sel ? Theme.accentText : Theme.text
                        font.family: Theme.iconFont
                        font.pixelSize: 20
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: btn.modelData.label
                        color: btn.sel ? Theme.accentText : Theme.subtext
                        font.family: Theme.font
                        font.pixelSize: 10
                        font.weight: btn.sel ? Font.DemiBold : Font.Normal
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: root.selected = btn.index
                    onClicked: root.run(btn.index)
                }
            }
        }
    }
}
