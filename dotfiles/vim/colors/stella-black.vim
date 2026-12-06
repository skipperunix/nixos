" Name:    stella-black
" Desc:    Recreación del esquema "Stella" (vim-stella-maris) a partir de su paleta de 16 colores.
" Nota:    Requiere colores GUI (`set termguicolors` en terminal).

hi clear
if exists('syntax_on')
  syntax reset
endif
set background=dark
let g:colors_name = 'stella-black'

if has('termguicolors') && !has('gui_running')
  set termguicolors
endif

" ── Paleta (los 16 colores) ──────────────────────────────────────────────────
let s:black    = '#0D1A16'
let s:bblack   = '#2F3C39'
let s:white    = '#95B1AE'
let s:bwhite   = '#E7FFFF'
let s:red      = '#8C4151'
let s:yellow   = '#736439'
let s:green    = '#5C7D3E'
let s:cyan     = '#38665B'
let s:blue     = '#3E4A7D'
let s:magenta  = '#794180'
let s:bred     = '#FF758F'
let s:byellow  = '#F2D479'
let s:bgreen   = '#B9FC7E'
let s:bcyan    = '#7EE6CC'
let s:bblue    = '#7E95FC'
let s:bmagenta = '#F382FF'

" ── Superficies (única parte que cambia en la variante negra) ────────────────
let s:bg       = '#000000'   "BG
let s:bg_alt   = '#0E1412'   "BGALT   (cursorline, popup)

" Colores ANSI para :terminal
let g:terminal_ansi_colors = [
      \ s:black,  s:red,  s:green,  s:yellow,  s:blue,  s:magenta,  s:cyan,  s:white,
      \ s:bblack, s:bred, s:bgreen, s:byellow, s:bblue, s:bmagenta, s:bcyan, s:bwhite]

function! s:h(group, fg, bg, attr) abort
  execute 'hi' a:group 'guifg=' . a:fg 'guibg=' . a:bg 'gui=' . a:attr 'cterm=' . a:attr
endfunction

" ── Interfaz ─────────────────────────────────────────────────────────────────
call s:h('Normal',       s:bwhite,  s:bg,      'NONE')
call s:h('Terminal',     s:bwhite,  s:bg,      'NONE')
call s:h('NormalFloat',  s:bwhite,  s:bg_alt,  'NONE')
call s:h('Cursor',       s:green,   s:bwhite,  'NONE')
call s:h('lCursor',      s:bblue,   'NONE',    'bold')
call s:h('CursorIM',     s:green,   s:bwhite,  'NONE')
call s:h('CursorLine',   'NONE',    s:bg_alt,  'NONE')
call s:h('CursorColumn', 'NONE',    s:bblack,  'NONE')
call s:h('ColorColumn',  'NONE',    s:bblack,  'NONE')
call s:h('LineNr',       s:white,   'NONE',    'NONE')
call s:h('LineNrAbove',  s:white,   'NONE',    'NONE')
call s:h('LineNrBelow',  s:white,   'NONE',    'NONE')
call s:h('CursorLineNr', s:byellow, s:bg_alt,  'bold')
call s:h('SignColumn',   s:bcyan,   'NONE',    'NONE')
call s:h('FoldColumn',   s:white,   'NONE',    'NONE')
call s:h('Folded',       s:white,   s:bblack,  'NONE')
call s:h('VertSplit',    s:bblack,  s:bblack,  'NONE')
call s:h('EndOfBuffer',  s:bblack,  'NONE',    'NONE')
call s:h('NonText',      s:bblack,  'NONE',    'NONE')
call s:h('SpecialKey',   s:cyan,    'NONE',    'NONE')
call s:h('Conceal',      s:white,   'NONE',    'NONE')

call s:h('StatusLine',     s:black,   s:green,   'bold')
call s:h('StatusLineNC',   s:white,   s:bblack,  'NONE')
call s:h('StatusLineTerm',   s:black, s:green,   'bold')
call s:h('StatusLineTermNC', s:white, s:bblack,  'NONE')
call s:h('TabLine',      s:white,   s:bblack,  'NONE')
call s:h('TabLineSel',   s:black,   s:green,   'bold')
call s:h('TabLineFill',  s:white,   s:bblack,  'NONE')
call s:h('WildMenu',     s:black,   s:byellow, 'bold')

call s:h('Visual',       'NONE',    s:bblack,  'NONE')
call s:h('VisualNOS',    'NONE',    s:bblack,  'NONE')
call s:h('Search',       s:black,   s:byellow, 'NONE')
call s:h('IncSearch',    s:black,   s:bgreen,  'NONE')
call s:h('MatchParen',   s:bwhite,  s:red,     'bold')

call s:h('Pmenu',        s:bwhite,  s:bg_alt,  'NONE')
call s:h('PmenuSel',     s:black,   s:green,   'NONE')
call s:h('PmenuSbar',    'NONE',    s:bblack,  'NONE')
call s:h('PmenuThumb',   'NONE',    s:white,   'NONE')

call s:h('Directory',    s:bblue,   'NONE',    'NONE')
call s:h('Title',        s:bmagenta,'NONE',    'bold')
call s:h('ErrorMsg',     s:bwhite,  s:red,     'bold')
call s:h('WarningMsg',   s:byellow, 'NONE',    'bold')
call s:h('MoreMsg',      s:bgreen,  'NONE',    'bold')
call s:h('ModeMsg',      s:bgreen,  'NONE',    'bold')
call s:h('Question',     s:bgreen,  'NONE',    'bold')

call s:h('DiffAdd',      s:bwhite,  s:green,   'NONE')
call s:h('DiffChange',   s:bwhite,  s:blue,    'NONE')
call s:h('DiffDelete',   s:bwhite,  s:red,     'NONE')
call s:h('DiffText',     s:black,   s:byellow, 'bold')

call s:h('SpellBad',     s:bred,    'NONE',    'undercurl')
call s:h('SpellCap',     s:byellow, 'NONE',    'undercurl')
call s:h('SpellLocal',   s:bcyan,   'NONE',    'undercurl')
call s:h('SpellRare',    s:bmagenta,'NONE',    'undercurl')
execute 'hi SpellBad   guisp=' . s:bred
execute 'hi SpellCap   guisp=' . s:byellow
execute 'hi SpellLocal guisp=' . s:bcyan
execute 'hi SpellRare  guisp=' . s:bmagenta

" ── Sintaxis ─────────────────────────────────────────────────────────────────
call s:h('Comment',        s:white,    'NONE', 'italic')
call s:h('SpecialComment', s:bcyan,    'NONE', 'italic')
call s:h('Todo',           s:black,    s:byellow, 'bold')

call s:h('Constant',       s:bcyan,    'NONE', 'NONE')
call s:h('String',         s:bgreen,   'NONE', 'NONE')
call s:h('Character',      s:bgreen,   'NONE', 'NONE')
call s:h('Number',         s:bmagenta, 'NONE', 'NONE')
call s:h('Boolean',        s:bmagenta, 'NONE', 'NONE')
call s:h('Float',          s:bmagenta, 'NONE', 'NONE')

call s:h('Identifier',     s:bblue,    'NONE', 'NONE')
call s:h('Function',       s:bblue,    'NONE', 'bold')

call s:h('Statement',      s:bred,     'NONE', 'NONE')
call s:h('Conditional',    s:bred,     'NONE', 'NONE')
call s:h('Repeat',         s:bred,     'NONE', 'NONE')
call s:h('Label',          s:bred,     'NONE', 'NONE')
call s:h('Operator',       s:bwhite,   'NONE', 'NONE')
call s:h('Keyword',        s:bred,     'NONE', 'NONE')
call s:h('Exception',      s:bred,     'NONE', 'NONE')

call s:h('PreProc',        s:byellow,  'NONE', 'NONE')
call s:h('Include',        s:byellow,  'NONE', 'NONE')
call s:h('Define',         s:byellow,  'NONE', 'NONE')
call s:h('Macro',          s:byellow,  'NONE', 'NONE')
call s:h('PreCondit',      s:byellow,  'NONE', 'NONE')

call s:h('Type',           s:bcyan,    'NONE', 'bold')
call s:h('StorageClass',   s:bcyan,    'NONE', 'NONE')
call s:h('Structure',      s:bcyan,    'NONE', 'NONE')
call s:h('Typedef',        s:bcyan,    'NONE', 'NONE')

call s:h('Special',        s:bmagenta, 'NONE', 'NONE')
call s:h('SpecialChar',    s:bmagenta, 'NONE', 'NONE')
call s:h('Tag',            s:bblue,    'NONE', 'NONE')
call s:h('Delimiter',      s:white,    'NONE', 'NONE')
call s:h('Debug',          s:bred,     'NONE', 'NONE')

call s:h('Underlined',     s:bblue,    'NONE', 'underline')
call s:h('Ignore',         s:bblack,   'NONE', 'NONE')
call s:h('Error',          s:bwhite,   s:red,  'NONE')

" Grupos modernos (Neovim / LSP) enlazados a los clásicos
if has('nvim')
  hi! link DiagnosticError Error
  hi! link DiagnosticWarn  WarningMsg
  hi! link DiagnosticInfo  Identifier
  hi! link DiagnosticHint  Special
endif
