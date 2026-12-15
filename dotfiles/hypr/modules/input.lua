-- Entrada. Cargado como módulo opcional por hyprland.lua.
-- Con el layout "scrolling", SUPER+←/→ desplaza la vista; la ventana que queda bajo el cursor
-- (quieto) volvía a tomar el foco y parecía que el atajo "no hacía nada".
-- mouse_refocus=false: no se re-enfoca una ventana solo porque se movió bajo el cursor;
-- el foco sigue al ratón únicamente cuando el ratón se mueve de verdad.
hl.config({
    input = {
        follow_mouse  = 1,
        mouse_refocus = false,
    },
})
