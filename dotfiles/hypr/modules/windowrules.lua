-- Reglas de capa/ventana. Si la sintaxis no coincide con tu versión, solo se registra el error.
local U = require("modules.util")

-- el notch ya se anima solo: que Hyprland no le añada su propia animación de capa
U.try("layer_rule notch", function()
    hl.layer_rule({
        name    = "notch-no-anim",
        match   = { namespace = "quickshell:notch" },
        no_anim = true,
    })
end)
