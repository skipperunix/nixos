import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import "../../core"

// Estado "idle": solo la hora (y un puntito si hay música sonando).
Item {
    id: root

    readonly property bool playing: {
        const ps = Mpris.players.values
        for (let i = 0; i < ps.length; i++)
            if (ps[i].isPlaying) return true
        return false
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Row {
        anchors.centerIn: parent
        spacing: 8

        Rectangle {
            visible: root.playing
            width: 6; height: 6; radius: 3
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.accent
        }

        Text {
            text: Qt.formatDateTime(clock.date, "HH:mm")
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }
    }
}
