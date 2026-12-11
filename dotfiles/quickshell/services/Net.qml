pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Estado de Wi-Fi (NetworkManager vía nmcli), compartido por el centro de control y la isla.
// Un solo sondeo cada 5 s para todo el shell.
Singleton {
    id: root

    property bool wifiOn: false
    property bool connected: false
    property string ssid: ""

    function init() {}   // llamar una vez desde shell.qml: los singletons se crean al primer uso

    function toggleWifi() {
        Quickshell.execDetached(["nmcli", "radio", "wifi", root.wifiOn ? "off" : "on"])
        soon.restart()
    }

    Process {
        id: poll
        command: ["sh", "-c",
            "echo RADIO:$(nmcli radio wifi); nmcli -t -f ACTIVE,SSID dev wifi 2>/dev/null | grep '^yes' | head -1"]
        stdout: StdioCollector {
            onStreamFinished: {
                let on = false, ssid = ""
                for (const line of text.split("\n")) {
                    if (line.startsWith("RADIO:")) {
                        on = line.substring(6).trim() === "enabled"
                    } else if (line.startsWith("yes:")) {
                        // formato -t: yes:SSID  (los ':' del nombre vienen escapados como '\:')
                        ssid = line.substring(4).replace(/\\:/g, ":")
                    }
                }
                root.wifiOn = on
                root.ssid = ssid
                root.connected = on && ssid !== ""
            }
        }
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: poll.running = true
    }
    Timer { id: soon; interval: 800; onTriggered: poll.running = true }
}
