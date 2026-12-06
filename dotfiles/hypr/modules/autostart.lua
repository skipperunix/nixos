-- Arranque de sesión. Todo lo hace scripts/start.sh y deja su registro en
--   ~/.cache/shell/startup.log   (ahí verás los errores de `qs`/QML si el notch no sale)
local U = require("modules.util")

U.try("autostart", function()
    hl.on("hyprland.start", function()
        U.try("start.sh", function()
            hl.exec_cmd("bash " .. U.HOME .. "/.config/quickshell/scripts/start.sh")
        end)
    end)
end)
