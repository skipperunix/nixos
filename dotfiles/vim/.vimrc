" =================================================================
" Configuración Básica de Vim para stella_maris
" =================================================================

" Desactivar compatibilidad con Vi antiguo para usar características modernas
set nocompatible

" Activar la detección de tipos de archivos, plugins y sangría
filetype plugin indent on

" Activar resaltado de sintaxis
syntax on

" Habilitar colores verdaderos (24-bit RGB) en la terminal
if has('termguicolors')
  set termguicolors
endif

" Cargar tu tema personalizado stella_maris
colorscheme stella_maris

" Numeración de líneas
set number
set relativenumber

" Configuración de indentación
set tabstop=4
set shiftwidth=4
set expandtab
set smartindent

" Búsqueda inteligente
set incsearch
set hlsearch
set ignorecase
set smartcase

" Configuración visual y del cursor
set cursorline
set scrolloff=5
set wildmenu
set wildmode=longest,list,full

" Codificación por defecto
set encoding=utf-8
