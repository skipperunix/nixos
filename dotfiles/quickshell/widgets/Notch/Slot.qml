import QtQuick

// Contenedor de un panel dentro del notch.
// - Tiene tamaño FIJO (el del panel), centrado arriba: la "píldora" se anima
//   alrededor y recorta, así el contenido no se reacomoda durante la animación.
// - Solo se carga mientras es visible (ahorra CPU/RAM y detiene sus timers).
// - Hace fade-in después de que la píldora ya empezó a crecer.
Loader {
    id: slot

    required property string name      // clave del panel (idle, control, ...)
    required property string current   // panel activo del notch
    required property var sizes        // { idle: {w,h}, ... }

    readonly property bool shown: current === name

    width: sizes[name].w
    height: sizes[name].h
    anchors.horizontalCenter: parent.horizontalCenter
    y: 0

    active: shown || opacity > 0.01
    visible: opacity > 0.01
    opacity: shown ? 1 : 0
    focus: shown

    Behavior on opacity {
        SequentialAnimation {
            PauseAnimation { duration: slot.shown ? 120 : 0 }
            NumberAnimation { duration: slot.shown ? 260 : 120; easing.type: Easing.OutCubic }
        }
    }
}
