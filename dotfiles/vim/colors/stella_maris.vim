" Recreación de Stella Maris basada en los códigos HEX originales
set background=dark
highlight clear
if exists("syntax_on")
  syntax reset
endif
let g:colors_name = "stella_maris"

" --- Lógica de transparencia extraída de la imagen ---
if get(g:, 'stella_transp_bg', 0) && has('termguicolors')
    hi Normal guifg=#E7FFFF guibg=NONE gui=NONE
else
    hi Normal guifg=#E7FFFF guibg=#0D1A16 gui=NONE
endif

" --- Paleta de Sintaxis ---
" Comentarios y texto oscuro
hi Comment      guifg=#95B1AE gui=italic
hi NonText      guifg=#2F3C39 guibg=NONE gui=NONE

" Constantes y Cadenas (Verdes)
hi Constant     guifg=#B9FC7E gui=NONE
hi String       guifg=#B9FC7E gui=NONE

" Identificadores y Funciones (Cian)
hi Identifier   guifg=#7EE6CC gui=NONE
hi Function     guifg=#7EE6CC gui=NONE

" Declaraciones (Amarillo y Verde)
hi Statement    guifg=#F2D479 gui=bold
hi Type         guifg=#5C7D3E gui=NONE

" Preprocesadores (Azul/Cian)
hi PreProc      guifg=#7E95FC gui=NONE
hi Underlined   guifg=#7EE6CC gui=underline

" Interfaz del editor
hi LineNr       guifg=#5C7D3E guibg=NONE gui=NONE
hi CursorLineNr guifg=#B9FC7E guibg=#2F3C39 gui=bold
hi CursorLine   guifg=NONE    guibg=#2F3C39 gui=NONE
hi MatchParen   guifg=#E7FFFF guibg=#5C7D3E gui=bold
hi Visual       guifg=NONE    guibg=#38665B gui=NONE
hi Special      guifg=#FF758F gui=NONE
