pragma Singleton
import QtQuick
import Quickshell

// Estado global del shell (un solo lugar para "qué panel está abierto" y rutas).
Singleton {
    id: root

    // Panel activo del notch:
    //   idle | control | themes | walls | power | launcher | clipboard | fonts | notifs
    // ("media" no vive aquí: lo decide el hover dentro de cada Notch)
    property string mode: "idle"

    // Abre un panel; si ya estaba abierto, lo cierra (toggle).
    function open(m)  { mode = (mode === m) ? "idle" : m }
    function close()  { mode = "idle" }

    // Píldora flotante fija: SUPER + TAB la activa y, con las mismas teclas, vuelve al notch.
    // Se recuerda entre sesiones (Settings.pillMode).
    readonly property bool pill: Settings.pillMode
    function togglePill() { mode = "idle"; Settings.pillMode = !Settings.pillMode }

    // ── rutas ──────────────────────────────────────────────────────────────
    readonly property string home:      Quickshell.env("HOME")
    readonly property string configDir: home + "/.config/quickshell"
    readonly property string themesDir: configDir + "/themes"       // themes/<tema>/{palette.json,wallpapers/}
    readonly property string script:    configDir + "/scripts/apply_theme.sh"

    // ── acciones que disparan el script que sincroniza todo el sistema ──────
    function applyTheme(name) {
        Quickshell.execDetached(["bash", script, "theme", name])
    }

    // Cambia la fuente: "ui" = texto del shell + GTK, "mono" = terminal (kitty).
    function applyFont(kind, family) {
        if (kind === "ui") Settings.uiFont = family
        else Settings.monoFont = family
        Quickshell.execDetached(["bash", configDir + "/scripts/apply_font.sh", kind, family])
    }

    // Cambia el fondo. Con un tema de paleta fija solo cambia la imagen;
    // con el tema dinámico (material-you) además re-extrae los colores.
    function applyWall(path) {
        Quickshell.execDetached(["bash", script, "wall", path])
    }
}
