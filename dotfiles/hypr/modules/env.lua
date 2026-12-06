local U = require("modules.util")
U.try("env", function()
    hl.env("LIBGL_ALWAYS_SOFTWARE", "1")   -- tu Ivy Bridge no da EGL acelerado en Wayland
    hl.env("XCURSOR_SIZE", "24")
end)
