-- Atajos. El formato oficial lleva espacios alrededor del "+": "SUPER + Q".
local U = require("modules.util")
local bind, exec = U.bind, U.exec

local mod      = "SUPER"
local terminal = "kitty --start-as=normal"
local qsdir    = U.HOME .. "/.config/quickshell/scripts/"

-- ── aplicaciones ───────────────────────────────────────────────────────────
bind(mod .. " + RETURN", exec("sh -c '" .. terminal .. " >>" .. U.HOME .. "/.cache/shell/kitty.log 2>&1'"))  -- terminal (con log)
bind(mod .. " + E",      exec("thunar"))        -- archivos
bind(mod .. " + B",      exec("librewolf"))     -- navegador

-- ── ventanas ───────────────────────────────────────────────────────────────
bind(mod .. " + Q",           function() return hl.dsp.window.close() end)   -- cerrar ventana
bind(mod .. " + SHIFT + E",   function() return hl.dsp.exit() end)           -- salir de Hyprland

for _, d in ipairs({ "left", "right", "up", "down" }) do
    bind(mod .. " + " .. d, function() return hl.dsp.focus({ direction = d }) end)
end

-- ── workspaces 1..9 ────────────────────────────────────────────────────────
for i = 1, 9 do
    local key = tostring(i)
    bind(mod .. " + " .. key,             function() return hl.dsp.focus({ workspace = i }) end)
    bind(mod .. " + SHIFT + " .. key,     function() return hl.dsp.window.move({ workspace = i }) end)
end

-- ── ratón: SUPER + clic izq. mueve, SUPER + clic der. redimensiona ─────────
bind(mod .. " + mouse:272", function() return hl.dsp.window.drag() end,   { mouse = true })
bind(mod .. " + mouse:273", function() return hl.dsp.window.resize() end, { mouse = true })

-- ── shell (notch): `qs ipc call notch toggle <panel>` ──────────────────────
local function notch(panel) return exec("qs ipc call notch toggle " .. panel) end

bind(mod .. " + SPACE",  notch("launcher"))     -- lanzador de apps
bind(mod .. " + T",      notch("themes"))       -- temas
bind(mod .. " + W",      notch("walls"))        -- fondos del tema actual
bind(mod .. " + C",      notch("control"))      -- centro de control + bandeja
bind(mod .. " + V",      notch("clipboard"))    -- portapapeles
bind(mod .. " + ESCAPE", notch("power"))        -- energía
bind(mod .. " + TAB",    exec("qs ipc call notch togglePill"))   -- píldora flotante fija ⇄ notch (mismo atajo para volver)
bind(mod .. " + F",      notch("fonts"))        -- selector de fuentes
bind(mod .. " + N",      notch("notifs"))       -- historial de notificaciones

-- No molestar y luz nocturna (sin abrir ningún panel)
bind(mod .. " + SHIFT + N", exec("qs ipc call notifs toggleDnd"))
bind(mod .. " + ALT + N",   exec("qs ipc call night toggle"))

-- Modo rendimiento: apaga blur, sombras y animaciones (toggle)
bind(mod .. " + SHIFT + P", exec("qs ipc call performance toggle"))

-- ── capturas (scripts/screenshot.sh) ───────────────────────────────────────
local function shot(kind) return exec("bash " .. qsdir .. "screenshot.sh " .. kind) end

bind("Print",                  shot("region"))
bind(mod .. " + SHIFT + S",    shot("region"))
bind("CTRL + Print",           shot("screen"))
bind("SHIFT + Print",          shot("edit"))
bind("ALT + Print",            shot("window"))                 -- una ventana
bind(mod .. " + ALT + S",      shot("edit-window"))            -- una ventana → satty

-- ── volumen (teclas multimedia) ────────────────────────────────────────────
bind("XF86AudioRaiseVolume", exec("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
bind("XF86AudioLowerVolume", exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
bind("XF86AudioMute",        exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })

-- ── diagnóstico de OpenGL (escribe ~/.cache/shell/diag-gl.log) ─────────────
bind(mod .. " + SHIFT + D", exec("bash " .. qsdir .. "diag-gl.sh"))
bind(mod .. " + SHIFT + I", exec("bash " .. qsdir .. "diag-input.sh"))      -- diagnóstico de teclado/foco
bind(mod .. " + SHIFT + K", exec("bash " .. qsdir .. "diag-notch.sh"))      -- diagnóstico: qué parte del notch roba el foco
