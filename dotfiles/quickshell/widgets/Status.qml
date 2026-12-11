import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Hyprland
import Quickshell.Services.UPower
import "../core"
import "../services"

// Panel "status" (isla expandida): espacios de trabajo, Wi-Fi, Bluetooth, batería y hora.
// Atajo:  qs ipc call notch toggle status      (SUPER + TAB)
// Es solo informativo: no roba el teclado y se cierra solo a los 6 s (si el mouse no está encima).
Item {
    id: root

    readonly property var bat: UPower.displayDevice
    readonly property bool hasBat: !!bat && bat.isPresent
    readonly property real pct: bat ? bat.percentage : 0
    readonly property bool charging: !!bat && bat.state === UPowerDeviceState.Charging
    readonly property var btAdapter: Bluetooth.defaultAdapter
    readonly property bool btOn: !!btAdapter && btAdapter.enabled
    readonly property int btCount: Bluetooth.devices.values.filter(d => d.connected).length

    SystemClock { id: clock; precision: SystemClock.Minutes }

    HoverHandler { id: hover }
    Timer {
        interval: 6000
        running: !hover.hovered
        onTriggered: ShellState.close()
    }

    function gotoWorkspace(i) {
        // Hyprland con config Lua: el despachador se escribe como en tus binds
        Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.focus({ workspace = " + i + " })"])
    }

    Row {
        anchors.centerIn: parent
        spacing: 16

        // ── espacios de trabajo (1..5, los ocupados se marcan) ──
        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6
            Repeater {
                model: 5
                delegate: Rectangle {
                    id: dot
                    required property int index
                    readonly property int wsId: index + 1
                    readonly property bool isActive: !!Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id === wsId
                    readonly property bool occupied: Hyprland.workspaces.values.some(w => w.id === wsId)

                    width: isActive ? 30 : 20
                    height: 20
                    radius: 10
                    color: isActive ? Theme.accent : (occupied ? Theme.cardHi : "transparent")
                    border.width: isActive || occupied ? 0 : 1
                    border.color: Theme.border
                    Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                    Behavior on color { ColorAnimation { duration: 180 } }

                    Text {
                        anchors.centerIn: parent
                        text: dot.wsId
                        color: dot.isActive ? Theme.accentText : (dot.occupied ? Theme.text : Theme.subtext)
                        font.family: Theme.font
                        font.pixelSize: 10
                        font.weight: Font.DemiBold
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.gotoWorkspace(dot.wsId)
                    }
                }
            }
        }

        Rectangle { width: 1; height: 20; color: Theme.border; anchors.verticalCenter: parent.verticalCenter }

        // ── Wi-Fi ──
        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "\uf1eb"
                color: Net.connected ? Theme.accent : Theme.subtext
                font.family: Theme.iconFont
                font.pixelSize: 14
            }
            Text {
                visible: Net.connected
                anchors.verticalCenter: parent.verticalCenter
                text: Net.ssid
                width: Math.min(implicitWidth, 100)
                elide: Text.ElideRight
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 12
            }
        }

        // ── Bluetooth ──
        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "\uf293"
                color: root.btOn ? Theme.accent : Theme.subtext
                font.family: Theme.iconFont
                font.pixelSize: 14
            }
            Text {
                visible: root.btCount > 0
                anchors.verticalCenter: parent.verticalCenter
                text: root.btCount
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 12
            }
        }

        // ── batería (solo si hay) ──
        Row {
            visible: root.hasBat
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.charging ? "\uf0e7" : (root.pct > 0.85 ? "\uf240" : root.pct > 0.6 ? "\uf241" : root.pct > 0.35 ? "\uf242" : root.pct > 0.12 ? "\uf243" : "\uf244")
                color: (!root.charging && root.pct < 0.15) ? Theme.red : Theme.accent
                font.family: Theme.iconFont
                font.pixelSize: 14
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Math.round(root.pct * 100) + "%"
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 12
            }
        }

        Rectangle { width: 1; height: 20; color: Theme.border; anchors.verticalCenter: parent.verticalCenter }

        // ── hora ──
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "HH:mm")
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: 15
            font.weight: Font.DemiBold
        }
    }
}
