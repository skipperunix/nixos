import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../../core"
import ".."

// El notch: una ventana layer-shell transparente anclada arriba-centro y,
// dentro, una "píldora" negra que cambia de tamaño según el panel activo.
PanelWindow {
    id: win

    // ───────────────────────── estado ─────────────────────────
    // ¿Este es el monitor con foco? (con 1 monitor siempre es true)
    readonly property bool isFocusedScreen: Quickshell.screens.length < 2
        || !!(screen && Hyprland.focusedMonitor && Hyprland.focusedMonitor.name === screen.name)

    // hover con retardo (evita expandir al pasar el mouse de largo)
    property bool hoverOpen: false

    // Panel visible: el pedido por ShellState (solo en el monitor activo),
    // o "media" si el mouse está encima, o "idle".
    readonly property string mode: {
        if (isFocusedScreen && ShellState.mode !== "idle")
            return ShellState.mode
        return (hoverOpen && !ShellState.pill) ? "media" : "idle"
    }

    // Píldora flotante: reposo + modo píldora activo. Se despega del borde y se redondea por completo.
    readonly property bool floating: ShellState.pill && mode === "idle"
    readonly property real pillW: pillLoader.item ? pillLoader.item.implicitWidth : 260

    // Tamaño de la píldora por panel (ancho × alto en px)
    readonly property var sizes: ({
        "idle":     { w: 150, h: 32  },
        "media":    { w: 460, h: 104 },
        "control":  { w: 420, h: 680 },
        "themes":   { w: 400, h: 440 },
        "walls":    { w: 880, h: 260 },
        "power":    { w: 460, h: 112 },
        "launcher": { w: 440, h: 400 },
        "clipboard": { w: 460, h: 400 },
        "fonts":    { w: 440, h: 440 },
        "notifs":   { w: 420, h: 420 }
    })
    readonly property var dims: floating
        ? ({ w: pillW, h: Settings.pillHeight })
        : (sizes[mode] || sizes.idle)

    // curvas animadas
    property real cornerR: floating ? dims.h / 2 : (mode === "idle" ? 16 : 28)
    property real topR: floating ? dims.h / 2 : 0
    property real earSize: mode === "idle" ? 0 : 14
    Behavior on cornerR { NumberAnimation { duration: 380; easing.type: Easing.OutQuint } }
    Behavior on topR { NumberAnimation { duration: 380; easing.type: Easing.OutQuint } }
    Behavior on earSize { NumberAnimation { duration: 380; easing.type: Easing.OutQuint } }

    // ───────────────────────── ventana ─────────────────────────
    anchors.top: true

    // La ventana mide lo justo que ocupa la píldora (+ margen para las "orejas"), NO un
    // rectángulo fijo de 960×500: así, en reposo apenas tapa ~190×52 px y NO le roba el
    // puntero/foco a las ventanas de debajo. Crece al instante al abrir un panel y se
    // encoge cuando termina la animación de cierre.
    readonly property real wantW: dims.w + 40
    readonly property real floatY: floating ? Settings.pillTop : 0
    readonly property real wantH: floatY + dims.h + 28   // +28: sitio para la sombra
    property real winW: wantW
    property real winH: wantH
    onWantWChanged: { if (wantW >= winW) winW = wantW; else shrinkTimer.restart() }
    onWantHChanged: { if (wantH >= winH) winH = wantH; else shrinkTimer.restart() }
    Timer {
        id: shrinkTimer
        interval: 480                       // > duración de la animación (380 ms)
        onTriggered: { win.winW = win.wantW; win.winH = win.wantH }
    }
    implicitWidth: winW
    implicitHeight: winH
    color: "transparent"
    // Reserva un borde superior fijo para que las ventanas no se peguen al notch.
    // Hyprland suma además `general.gaps_out`, por eso se resta (ver core/Settings.qml).
    // Separación real entre el notch y la ventana = Settings.notchGap (slider del centro de control).
    exclusionMode: ExclusionMode.Normal
    // (con la píldora flotante, el borde inferior está más abajo: margen superior + alto de la píldora)
    exclusiveZone: Math.max(0, (ShellState.pill ? Settings.pillTop + Settings.pillHeight : Settings.notchHeight)
                               + Settings.notchGap - Settings.gapsOut)
    mask: Region { item: pill }                  // el resto de la ventana deja pasar los clics

    WlrLayershell.namespace: "quickshell:notch"
    // Interruptores SOLO para diagnóstico (scripts/diag-notch.sh): sin variables, todo queda por defecto.
    readonly property bool dbgTop:    Quickshell.env("NOTCH_LAYER") === "top"
    readonly property bool dbgNoKb:   Quickshell.env("NOTCH_KB") === "none"
    readonly property bool dbgNoGrab: Quickshell.env("NOTCH_NOGRAB") === "1"

    readonly property bool takesInput: ShellState.mode !== "idle" && isFocusedScreen

    WlrLayershell.layer: dbgTop ? WlrLayer.Top : WlrLayer.Overlay
    WlrLayershell.keyboardFocus: (!dbgNoKb && takesInput)
        ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // Instante en que se pidió el último panel. El HyprlandFocusGrab puede avisar de "cleared"
    // a los pocos ms de abrirse (aún no tiene el foco) y eso cerraba el panel al instante;
    // por eso solo hacemos caso si el panel lleva abierto un rato.
    property real openedAt: 0
    Connections {
        target: ShellState
        function onModeChanged() {
            console.log("[notch] ShellState.mode ->", ShellState.mode)
            if (ShellState.mode !== "idle") win.openedAt = Date.now()
        }
    }

    // Clic fuera del notch → cerrar
    HyprlandFocusGrab {
        windows: [win]
        active: !win.dbgNoGrab && win.takesInput
        onCleared: {
            const age = Date.now() - win.openedAt
            console.log("[notch] focus grab cleared; panel abierto hace", age, "ms")
            if (age > 700) ShellState.close()
        }
    }

    Timer {
        id: hoverTimer
        interval: hover.hovered ? 140 : 260
        onTriggered: win.hoverOpen = hover.hovered
    }

    // ───────────────────────── "orejas" cóncavas ─────────────────────────
    Shape {
        visible: win.earSize > 0.5
        x: pill.x - win.earSize
        y: 0
        width: win.earSize
        height: win.earSize
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: Theme.notch
            strokeWidth: -1
            startX: 0; startY: 0
            PathLine { x: win.earSize; y: 0 }
            PathLine { x: win.earSize; y: win.earSize }
            PathArc {
                x: 0; y: 0
                radiusX: win.earSize; radiusY: win.earSize
                direction: PathArc.Counterclockwise
            }
        }
    }
    Shape {
        visible: win.earSize > 0.5
        x: pill.x + pill.width
        y: 0
        width: win.earSize
        height: win.earSize
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: Theme.notch
            strokeWidth: -1
            startX: win.earSize; startY: 0
            PathLine { x: 0; y: 0 }
            PathLine { x: 0; y: win.earSize }
            PathArc {
                x: win.earSize; y: 0
                radiusX: win.earSize; radiusY: win.earSize
                direction: PathArc.Clockwise
            }
        }
    }

    // ───────────────────────── sombra ─────────────────────────
    // Sombra ligera sin shaders: dos capas negras semitransparentes detrás de la
    // píldora. La píldora las tapa casi por completo y solo asoma un borde suave,
    // mucho más barato que MultiEffect en llvmpipe.
    Rectangle {
        x: pill.x - 2; y: pill.y + 3
        width: pill.width + 4; height: pill.height + 4
        color: "black"; opacity: 0.18
        topLeftRadius: pill.topLeftRadius + 2
        topRightRadius: pill.topRightRadius + 2
        bottomLeftRadius: pill.bottomLeftRadius + 2
        bottomRightRadius: pill.bottomRightRadius + 2
    }
    Rectangle {
        x: pill.x - 5; y: pill.y + 7
        width: pill.width + 10; height: pill.height + 10
        color: "black"; opacity: 0.08
        topLeftRadius: pill.topLeftRadius + 5
        topRightRadius: pill.topRightRadius + 5
        bottomLeftRadius: pill.bottomLeftRadius + 5
        bottomRightRadius: pill.bottomRightRadius + 5
    }

    // ───────────────────────── la píldora ─────────────────────────
    Rectangle {
        id: pill
        anchors.horizontalCenter: parent.horizontalCenter
        y: win.floatY
        width: win.dims.w
        height: win.dims.h
        color: Theme.notch
        radius: 0
        topLeftRadius: win.topR
        topRightRadius: win.topR
        bottomLeftRadius: win.cornerR
        bottomRightRadius: win.cornerR
        // borde finísimo solo cuando flota (sobre fondos claros la píldora no se pierde)
        border.width: win.floating ? 1 : 0
        border.color: Qt.rgba(Theme.border.r, Theme.border.g, Theme.border.b, 0.55)
        clip: true

        Behavior on y { NumberAnimation { duration: 380; easing.type: Easing.OutQuint } }
        Behavior on width  { NumberAnimation { duration: 380; easing.type: Easing.OutQuint } }
        Behavior on height { NumberAnimation { duration: 380; easing.type: Easing.OutQuint } }

        HoverHandler {
            id: hover
            onHoveredChanged: hoverTimer.restart()
        }

        FocusScope {
            id: scope
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: ShellState.close()

            // Fondo clicable: clic izq → centro de control, clic der → launcher
            // (los botones de cada panel están encima y capturan sus propios clics)
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: m => {
                    if (win.mode === "idle" || win.mode === "media")
                        ShellState.open(m.button === Qt.RightButton ? "launcher" : "control")
                }
            }

            // Un Slot por función (cada uno es un archivo de widgets/)
            // en modo píldora el reposo lo dibuja PillBar (más abajo), no el reloj del notch
            Slot { name: "idle";     current: win.floating ? "pill" : win.mode; sizes: win.sizes; sourceComponent: Component { Clock {} } }
            Slot { name: "media";    current: win.mode; sizes: win.sizes; sourceComponent: Component { Media {} } }
            Slot { name: "control";  current: win.mode; sizes: win.sizes; sourceComponent: Component { ControlCenter {} } }
            Slot { name: "themes";   current: win.mode; sizes: win.sizes; sourceComponent: Component { ThemeMenu {} } }
            Slot { name: "walls";    current: win.mode; sizes: win.sizes; sourceComponent: Component { WallMenu {} } }
            Slot { name: "power";    current: win.mode; sizes: win.sizes; sourceComponent: Component { PowerMenu {} } }
            Slot { name: "launcher"; current: win.mode; sizes: win.sizes; sourceComponent: Component { Launcher {} } }
            Slot { name: "clipboard"; current: win.mode; sizes: win.sizes; sourceComponent: Component { ClipboardMenu {} } }
            Slot { name: "fonts";    current: win.mode; sizes: win.sizes; sourceComponent: Component { FontMenu {} } }
            Slot { name: "notifs";   current: win.mode; sizes: win.sizes; sourceComponent: Component { NotifMenu {} } }

            // Píldora flotante: solo existe mientras el modo píldora está activo
            Loader {
                id: pillLoader
                active: ShellState.pill
                anchors.horizontalCenter: parent.horizontalCenter
                y: 0
                width: item ? item.implicitWidth : 0
                height: Settings.pillHeight
                opacity: win.floating ? 1 : 0
                visible: opacity > 0.01
                Behavior on opacity {
                    SequentialAnimation {
                        PauseAnimation { duration: win.floating ? 120 : 0 }
                        NumberAnimation { duration: win.floating ? 260 : 120; easing.type: Easing.OutCubic }
                    }
                }
                sourceComponent: Component { PillBar {} }
            }        }
    }
}
