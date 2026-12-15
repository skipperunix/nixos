import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Bluetooth
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import "../../core"
import "../../services"

// Contenido de la píldora flotante (modo SUPER + TAB):
//   hora · canción · espacios de trabajo · volumen · bluetooth · wifi · batería
// El Notch mide esta píldora con `implicitWidth`, así se ajusta sola al contenido.
// Clic en el fondo = centro de control, clic derecho = lanzador (lo gestiona Notch.qml).
Item {
    id: root

    implicitWidth: row.implicitWidth + 40
    implicitHeight: Settings.pillHeight

    // ── datos ──────────────────────────────────────────────────────────────
    SystemClock { id: clock; precision: SystemClock.Minutes }

    // reproductor: prefiere el que esté sonando
    readonly property var player: {
        const ps = Mpris.players.values
        for (let i = 0; i < ps.length; i++)
            if (ps[i].isPlaying) return ps[i]
        return ps.length > 0 ? ps[0] : null
    }
    readonly property string trackText: {
        if (!player) return ""
        const t = player.trackTitle || ""
        const a = player.trackArtist || ""
        return (a && t) ? a + " – " + t : (t || a)
    }

    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property real vol: (sink && sink.audio) ? sink.audio.volume : 0
    readonly property bool muted: !!sink && !!sink.audio && sink.audio.muted

    readonly property var btAdapter: Bluetooth.defaultAdapter
    readonly property bool btOn: !!btAdapter && btAdapter.enabled

    readonly property var bat: UPower.displayDevice
    readonly property bool hasBat: !!bat && bat.isPresent
    readonly property real pct: bat ? bat.percentage : 0
    readonly property bool charging: !!bat && bat.state === UPowerDeviceState.Charging

    function gotoWorkspace(i) {
        // Hyprland con config Lua: el despachador se escribe como en tus binds
        Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.focus({ workspace = " + i + " })"])
    }

    // ── interfaz ───────────────────────────────────────────────────────────
    Row {
        id: row
        anchors.centerIn: parent
        spacing: 18

        // hora
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "HH:mm")
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }

        // canción (solo si hay reproductor con título)
        Row {
            visible: root.trackText !== ""
            anchors.verticalCenter: parent.verticalCenter
            spacing: 7

            Rectangle {
                width: 7; height: 7; radius: 3.5
                anchors.verticalCenter: parent.verticalCenter
                color: (root.player && root.player.isPlaying) ? Theme.accent : Theme.subtext
                Behavior on color { ColorAnimation { duration: 200 } }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.trackText
                width: Math.min(implicitWidth, 190)
                elide: Text.ElideRight
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 12

                // clic en el título = pausa / reanudar
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (root.player && root.player.canTogglePlaying) root.player.togglePlaying()
                }
            }
        }

        // espacios de trabajo 1..5 (el activo en píldora de acento, los ocupados más claros)
        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Repeater {
                model: 5
                delegate: Item {
                    id: ws
                    required property int index
                    readonly property int wsId: index + 1
                    readonly property bool isActive: !!Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id === wsId
                    readonly property bool occupied: Hyprland.workspaces.values.some(w => w.id === wsId)

                    width: isActive ? 30 : 18
                    height: 22
                    Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

                    Rectangle {
                        anchors.fill: parent
                        radius: height / 2
                        color: Theme.accent
                        opacity: ws.isActive ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 200 } }
                    }
                    Text {
                        anchors.centerIn: parent
                        text: ws.wsId
                        color: ws.isActive ? Theme.accentText : (ws.occupied ? Theme.text : Theme.subtext)
                        font.family: Theme.font
                        font.pixelSize: 12
                        font.weight: ws.isActive ? Font.DemiBold : Font.Normal
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.gotoWorkspace(ws.wsId)
                    }
                }
            }
        }

        // volumen (clic = silenciar · rueda = subir/bajar)
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.muted ? "" : (root.vol > 0.5 ? "" : "")
            color: root.muted ? Theme.subtext : Theme.text
            font.family: Theme.iconFont
            font.pixelSize: 14
            width: 18
            horizontalAlignment: Text.AlignHCenter

            MouseArea {
                anchors.fill: parent
                anchors.margins: -4
                cursorShape: Qt.PointingHandCursor
                onClicked: if (root.sink && root.sink.audio) root.sink.audio.muted = !root.sink.audio.muted
                onWheel: w => {
                    if (!root.sink || !root.sink.audio) return
                    root.sink.audio.muted = false
                    const step = w.angleDelta.y > 0 ? 0.05 : -0.05
                    root.sink.audio.volume = Math.max(0, Math.min(1, root.sink.audio.volume + step))
                }
            }
        }

        // bluetooth (solo si está encendido)
        Text {
            visible: root.btOn
            anchors.verticalCenter: parent.verticalCenter
            text: ""
            color: Theme.text
            font.family: Theme.iconFont
            font.pixelSize: 14
        }

        // wifi
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: ""
            color: Net.connected ? Theme.text : Theme.subtext
            opacity: Net.wifiOn ? 1 : 0.5
            font.family: Theme.iconFont
            font.pixelSize: 14
        }

        // batería (solo si hay)
        Text {
            visible: root.hasBat
            anchors.verticalCenter: parent.verticalCenter
            text: root.charging ? ""
                : (root.pct > 0.85 ? "" : root.pct > 0.6 ? "" : root.pct > 0.35 ? "" : root.pct > 0.12 ? "" : "")
            color: (!root.charging && root.pct < 0.15) ? Theme.red : Theme.text
            font.family: Theme.iconFont
            font.pixelSize: 14
        }
    }
}
