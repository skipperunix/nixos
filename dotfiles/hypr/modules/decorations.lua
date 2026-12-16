local U = require("modules.util")
U.try("decorations", function()
    hl.config({
        decoration = { rounding = 12 },
    })
end)

-- Sombra de las ventanas (bloque aparte: si tu versión no reconoce algo, solo se registra el error
-- y el redondeo de arriba no se ve afectado).
U.try("decorations shadow", function()
    hl.config({
        decoration = {
            shadow = {
                enabled      = true,
                range        = 18,
                render_power = 3,
                color        = "rgba(00000070)",
            },
        },
    })
end)
