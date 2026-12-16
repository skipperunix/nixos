import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import "../core"
import "../services"

// Centro de control: Wi-Fi, Bluetooth, silencio, batería, brillo, volumen
// y accesos rápidos a los otros paneles del notch.
Item {
    id: root
    focus: true

    // ── datos ──────────────────────────────────────────────────────────────
    // Audio (PipeWire)
    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: root.sink ? [root.sink] : [] }
    readonly property real volume: root.sink ? Math.min(1, root.sink.audio.volume) : 0
    readonly property bool muted: root.sink ? root.sink.audio.muted : false

    // Bluetooth
    readonly property var bt: Bluetooth.defaultAdapter
    readonly property bool btOn: !!root.bt && root.bt.enabled
    readonly property string btSub: {
        if (!btOn) return "Apagado"
        const d = Bluetooth.devices.values.filter(x => x.connected)
        return d.length > 0 ? d[0].name : "Encendido"
    }

    // Brillo (brightnessctl). Si no hay backlight, el slider se oculta.
    property real brightness: 0
    property bool hasBrightness: false
    property real pendingBrightness: -1
    Process {
        running: true
        command: ["brightnessctl", "-m"]       // ej: intel_backlight,backlight,9600,40%,24000
        stdout: StdioCollector {
            onStreamFinished: {
                const p = text.trim().split(",")
                if (p.length >= 4) {
                    root.hasBrightness = true
                    root.brightness = parseInt(p[3]) / 100
                }
            }
        }
    }
    Timer {
        id: brThrottle
        interval: 70
        onTriggered: Quickshell.execDetached(
            ["brightnessctl", "set", Math.max(1, Math.round(root.pendingBrightness * 100)) + "%"])
    }
    function setBrightness(v) {
        brightness = v
        pendingBrightness = v
        if (!brThrottle.running) brThrottle.start()
    }

    // ── interfaz ───────────────────────────────────────────────────────────
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Tile {
                Layout.fillWidth: true; Layout.preferredWidth: 1
                icon: ""
                title: "Wi-Fi"
                subtitle: Net.wifiOn ? (Net.ssid !== "" ? Net.ssid : "Sin conexión") : "Apagado"
                active: Net.wifiOn
                onClicked: Net.toggleWifi()
            }
            Tile {
                Layout.fillWidth: true; Layout.preferredWidth: 1
                icon: ""
                title: "Bluetooth"
                subtitle: root.btSub
                active: root.btOn
                onClicked: { if (root.bt) root.bt.enabled = !root.bt.enabled }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Tile {
                Layout.fillWidth: true; Layout.preferredWidth: 1
                icon: root.muted ? "" : ""
                title: "Silencio"
                subtitle: root.muted ? "Silenciado" : Math.round(root.volume * 100) + "%"
                active: root.muted
                onClicked: { if (root.sink) root.sink.audio.muted = !root.sink.audio.muted }
            }
            Tile {
                visible: UPower.displayDevice.isPresent
                Layout.fillWidth: true; Layout.preferredWidth: 1
                icon: ""
                title: "Batería " + Math.round(UPower.displayDevice.percentage * 100) + "%"
                subtitle: UPower.displayDevice.state === UPowerDeviceState.Charging ? "Cargando"
                        : UPower.displayDevice.state === UPowerDeviceState.FullyCharged ? "Completa"
                        : "En batería"
                active: UPower.displayDevice.state === UPowerDeviceState.Charging
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Tile {
                Layout.fillWidth: true; Layout.preferredWidth: 1
                icon: Settings.dnd ? "\uf1f6" : "\uf0f3"
                title: "No molestar"
                subtitle: Settings.dnd ? "Activado" : (Notifs.count > 0 ? Notifs.count + " avisos" : "Desactivado")
                active: Settings.dnd
                onClicked: Notifs.toggleDnd()
            }
            Tile {
                Layout.fillWidth: true; Layout.preferredWidth: 1
                icon: "\uf186"
                title: "Luz nocturna"
                subtitle: Settings.nightLight ? Settings.nightTemp + " K" : "Desactivada"
                active: Settings.nightLight
                onClicked: NightLight.toggle()
            }
        }

        Tile {
            Layout.fillWidth: true
            icon: "\uf0e7"
            title: "Modo rendimiento"
            subtitle: Performance.enabled ? "Blur, sombras y animaciones off" : "Efectos activos"
            active: Performance.enabled
            onClicked: Performance.toggle()
        }

        Text {
            visible: root.hasBrightness
            text: "Pantalla"
            color: Theme.subtext
            font.family: Theme.font
            font.pixelSize: 11
            font.weight: Font.DemiBold
        }
        SliderBar {
            visible: root.hasBrightness
            Layout.fillWidth: true
            icon: ""
            value: root.brightness
            onMoved: v => root.setBrightness(v)
        }

        Text {
            text: "Sonido"
            color: Theme.subtext
            font.family: Theme.font
            font.pixelSize: 11
            font.weight: Font.DemiBold
        }
        SliderBar {
            Layout.fillWidth: true
            icon: root.muted ? "" : ""
            value: root.volume
            onMoved: v => {
                if (root.sink) {
                    root.sink.audio.muted = false
                    root.sink.audio.volume = v
                }
            }
        }

        Text {
            text: "Separación del notch  ·  " + Settings.notchGap + " px"
            color: Theme.subtext
            font.family: Theme.font
            font.pixelSize: 11
            font.weight: Font.DemiBold
        }
        SliderBar {
            Layout.fillWidth: true
            icon: "\uf0b2"
            value: Settings.notchGap / 40
            onMoved: v => Settings.notchGap = Math.round(v * 40)
        }

        // bandeja del sistema (solo si hay iconos)
        Text {
            visible: tray.count > 0
            text: "Bandeja"
            color: Theme.subtext
            font.family: Theme.font
            font.pixelSize: 11
            font.weight: Font.DemiBold
        }
        Tray {
            id: tray
            visible: count > 0
            Layout.fillWidth: true
        }

        Item { Layout.fillHeight: true }

        // accesos rápidos a los demás paneles del notch
        GridLayout {
            Layout.fillWidth: true
            columns: 4
            columnSpacing: 8
            rowSpacing: 8

            Repeater {
                model: [
                    { icon: "", label: "Apps",    mode: "launcher" },
                    { icon: "", label: "Temas",   mode: "themes" },
                    { icon: "", label: "Fondos",  mode: "walls" },
                    { icon: "\uf0ea", label: "Clip",    mode: "clipboard" },
                    { icon: "\uf031", label: "Fuentes", mode: "fonts" },
                    { icon: "\uf0f3", label: "Avisos",  mode: "notifs" },
                    { icon: "", label: "Energía", mode: "power" }
                ]
                delegate: Rectangle {
                    id: chip
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: 40
                    radius: 14
                    color: chipMouse.containsMouse ? Theme.cardHi : Theme.card
                    Behavior on color { ColorAnimation { duration: 120 } }

                    Row {
                        anchors.centerIn: parent
                        spacing: 6
                        Text {
                            text: chip.modelData.icon
                            color: Theme.accent
                            font.family: Theme.iconFont
                            font.pixelSize: 13
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: chip.modelData.label
                            color: Theme.text
                            font.family: Theme.font
                            font.pixelSize: 11
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                    MouseArea {
                        id: chipMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ShellState.mode = chip.modelData.mode
                    }
                }
            }
        }
    }
}
