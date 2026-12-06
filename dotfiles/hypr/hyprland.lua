-- ~/.config/hypr/hyprland.lua  (punto de entrada de Hyprland con config Lua)
--
-- Cada módulo se carga por separado: si uno falla, los demás siguen y el error queda en
--   ~/.cache/hypr-lua-errors.log
-- (antes un error en layout.lua cancelaba TODO lo demás, incluido el arranque del shell).

local HOME = os.getenv("HOME") or ""
local DIR  = (os.getenv("XDG_CONFIG_HOME") or (HOME .. "/.config")) .. "/hypr/"

-- que `require("modules.x")` busque siempre en ~/.config/hypr/modules/x.lua
package.path = DIR .. "?.lua;" .. DIR .. "?/init.lua;" .. package.path

local U = require("modules.util")

-- orden: primero lo imprescindible (arranque y atajos), luego lo estético
for _, name in ipairs({
    "env",            -- variables de entorno
    "env",            -- variables de entorno
    "env",            -- variables de entorno
    "autostart",      -- arranca el shell, awww-daemon, portapapeles, LocalSend
    "binds",          -- atajos: terminal, ventanas, workspaces, shell, capturas
    "windowrules",    -- reglas de capa/ventana
    "layout",         -- layout "scrolling"
    -- opcionales tuyos (si no existen, se ignoran):
    "animations", "decorations", "input", "monitors",
}) do
    local ok, err = pcall(require, "modules." .. name)
    if not ok and not tostring(err):find("module 'modules." .. name .. "' not found", 1, true) then
        U.log("modules." .. name .. ": " .. tostring(err))
    end
end
