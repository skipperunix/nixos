# 1. Configuración del historial (Obligatorio para que las sugerencias funcionen)
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt appendhistory

# 2. Cargar los plugins de autocompletado
source ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh
fpath=(~/.zsh/zsh-completions/src $fpath)

# 3. Inicializar el menú de completado nativo (tecla Tab)
autoload -Uz compinit
compinit

# 4. Colores personalizados (Adaptado a tu tema oscuro/verde)
# El color de la sugerencia automática será un gris oscuro para contrastar
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#4a555b"

# 5. Prompt minimalista verde (Estilo Omarchy)
# %n = usuario, %m = host, %~ = directorio actual
# Arch
# PROMPT='%F{#62e2a4}󰣇 %n@%m %F{#7fbbb3}%~ %F{#62e2a4}❯ %f'
# Void
PROMPT='%F{#62e2a4} %n@%m %F{#7fbbb3}%~ %F{#62e2a4}❯ %f'
#Terminal
# PROMPT='%F{#62e2a4}󰆍 %n@%m %F{#7fbbb3}%~ %F{#62e2a4}❯ %f'
