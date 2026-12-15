local U = require("modules.util")
U.try("env", function()
    hl.env("LIBGL_ALWAYS_SOFTWARE", "1")   -- tu Ivy Bridge no da EGL acelerado en Wayland
    -- cursor: Bibata Modern Ice (el paquete lo instala home.nix con home.pointerCursor)
    hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
    hl.env("XCURSOR_SIZE", "24")
    hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Ice")   -- Bibata no trae formato hyprcursor: Hyprland usa el XCursor del mismo nombre
    hl.env("HYPRCURSOR_SIZE", "24")
end)
