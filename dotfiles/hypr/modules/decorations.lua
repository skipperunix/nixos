local U = require("modules.util")
U.try("decorations", function()
    hl.config({
        decoration = { rounding = 12 },
    })
end)
