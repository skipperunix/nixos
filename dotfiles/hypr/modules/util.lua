-- Utilidades compartidas por los módulos.
local M = {}

M.HOME = os.getenv("HOME") or ""
local logpath = M.HOME .. "/.cache/hypr-lua-errors.log"

-- Apunta un error en ~/.cache/hypr-lua-errors.log (nunca falla).
function M.log(msg)
    pcall(function()
        local f = io.open(logpath, "a")
        if f then
            f:write(os.date("%F %T"), "  ", tostring(msg), "\n")
            f:close()
        end
    end)
end

-- Ejecuta fn(); si lanza un error, lo registra y sigue con lo demás.
function M.try(label, fn)
    local ok, err = pcall(fn)
    if not ok then M.log(label .. ": " .. tostring(err)) end
    return ok
end

-- Registra un atajo. `mk` es una función que devuelve la acción (así un error al
-- construirla también queda capturado). opts es opcional: { locked=true, repeating=true, mouse=true }
function M.bind(keys, mk, opts)
    M.try("bind " .. keys, function()
        if opts then hl.bind(keys, mk(), opts) else hl.bind(keys, mk()) end
    end)
end

-- Atajo para "ejecutar un comando"
function M.exec(cmd)
    return function() return hl.dsp.exec_cmd(cmd) end
end

return M
