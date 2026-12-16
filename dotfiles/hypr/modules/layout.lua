-- Configuración de ventanas (layout "scrolling"), igual que tu captura.
hl.config({
    general = {
        layout = "scrolling",
        gaps_out = 8,    -- debe coincidir con Settings.gapsOut (core/Settings.qml): la separación del notch lo usa
    },
})

hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
    },
})

hl.config({
    master = {
        new_status = "master",
    },
})

hl.config({
    scrolling = {
        column_width           = 0.5,
        direction              = "right",
        fullscreen_on_one_column = false,
        focus_fit_method       = 1,
        explicit_column_widths = "0.333, 0.5, 0.667, 1.0",
        follow_focus           = true,
    },
})
