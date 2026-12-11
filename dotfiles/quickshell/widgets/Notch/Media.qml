import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Mpris
import "../../core"
import ".."

// Estado "hover": reproductor (izquierda) + hora y semana (derecha).
Item {
    id: root

    // Prefiere el reproductor que esté sonando
    readonly property var player: {
        const ps = Mpris.players.values
        for (let i = 0; i < ps.length; i++)
            if (ps[i].isPlaying) return ps[i]
        return ps.length > 0 ? ps[0] : null
    }
    readonly property bool hasPlayer: player !== null
    readonly property real progress:
        (hasPlayer && player.length > 0) ? Math.min(1, player.position / player.length) : 0

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // MPRIS no notifica la posición: hay que pedirla mientras suena
    Timer {
        running: root.hasPlayer && root.player.isPlaying
        interval: 1000
        repeat: true
        onTriggered: root.player.positionChanged()
    }

    // ── carátula ───────────────────────────────────────────────────────────
    ClippingRectangle {
        id: art
        x: 16
        y: (root.height - height) / 2
        width: 72; height: 72
        radius: 14
        color: Theme.cardHi

        Image {
            anchors.fill: parent
            source: root.hasPlayer ? root.player.trackArtUrl : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            visible: status === Image.Ready
        }
        Text {
            anchors.centerIn: parent
            text: ""
            color: Theme.subtext
            font.family: Theme.iconFont
            font.pixelSize: 26
            visible: !root.hasPlayer || !root.player.trackArtUrl
        }
    }

    // ── título / artista / controles ───────────────────────────────────────
    Column {
        x: art.x + art.width + 12
        y: art.y
        width: 190
        spacing: 2

        Text {
            width: parent.width
            text: root.hasPlayer && root.player.trackTitle ? root.player.trackTitle : "Nada reproduciéndose"
            elide: Text.ElideRight
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }
        Text {
            width: parent.width
            text: root.hasPlayer ? root.player.trackArtist : ""
            elide: Text.ElideRight
            color: Theme.subtext
            font.family: Theme.font
            font.pixelSize: 11
        }

        Row {
            spacing: 6
            IconButton {
                icon: ""
                enabled: root.hasPlayer && root.player.canGoPrevious
                onClicked: root.player.previous()
            }
            IconButton {
                icon: root.hasPlayer && root.player.isPlaying ? "" : ""
                enabled: root.hasPlayer && root.player.canTogglePlaying
                onClicked: root.player.togglePlaying()
            }
            IconButton {
                icon: ""
                enabled: root.hasPlayer && root.player.canGoNext
                onClicked: root.player.next()
            }
        }

        Rectangle {
            width: parent.width
            height: 3
            radius: 1.5
            color: Theme.cardHi
            Rectangle {
                width: parent.width * root.progress
                height: parent.height
                radius: parent.radius
                color: Theme.accent
            }
        }
    }

    // ── hora + semana ──────────────────────────────────────────────────────
    Item {
        x: root.width - 16 - width
        y: art.y
        width: 140
        height: 72

        Text {
            anchors.right: parent.right
            text: Qt.formatDateTime(clock.date, "HH:mm")
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: 26
            font.weight: Font.DemiBold
        }

        Row {
            anchors.right: parent.right
            anchors.bottom: parent.bottom

            Repeater {
                model: 7
                delegate: Column {
                    id: d
                    required property int index
                    readonly property var base: clock.date
                    // lunes de esta semana + index
                    readonly property var day: new Date(base.getFullYear(), base.getMonth(),
                                                        base.getDate() - ((base.getDay() + 6) % 7) + index)
                    readonly property bool today: day.getDate() === base.getDate()
                                                  && day.getMonth() === base.getMonth()
                    width: 20
                    spacing: 1

                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: Qt.locale().dayName(d.day.getDay(), Locale.NarrowFormat)
                        color: Theme.subtext
                        opacity: 0.7
                        font.family: Theme.font
                        font.pixelSize: 9
                    }
                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: d.day.getDate()
                        color: d.today ? Theme.accent : Theme.subtext
                        font.family: Theme.font
                        font.pixelSize: 11
                        font.weight: d.today ? Font.Bold : Font.Normal
                    }
                }
            }
        }
    }
}
