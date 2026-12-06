# tlatolk.zsh-theme: prompt de líneas con la paleta de Neovim (sin bloques de color)
#
#  ╭─  ~/workspace/mi-proyecto ──  main ● ── 3.2s                 12:41
#  ╰─❯
#
# Con oh-my-zsh:  ln -sf ~/.config/nvim/zsh/tlatolk.zsh-theme ~/.oh-my-zsh/custom/themes/
#                 y en ~/.zshrc:  ZSH_THEME="tlatolk"
# Sin oh-my-zsh:  en ~/.zshrc:   source ~/.config/nvim/zsh/tlatolk.zsh-theme
#
# Necesita una Nerd Font (JetBrainsMono Nerd Font) y zsh 5.7+ (colores #hex).

setopt prompt_subst
autoload -Uz add-zsh-hook vcs_info
zmodload zsh/datetime 2>/dev/null

# Colores (tema cyan por defecto). instalar.sh escribe los del tema que elegiste
# en ~/.config/tlatolk/colores.zsh, que se carga encima de estos.
typeset -gA TL=(
  linea     '#3b6b73'   # las líneas ╭─ ╰─ y los separadores
  acento    '#00e5ff'   # carpeta
  acento2   '#14b8a6'   # ícono de rama
  acento3   '#5eead4'   # nombre de la rama
  muted     '#3b6b73'   # hora
  contraste '#f5c26b'   # cambios sin preparar, duración
  green     '#4ade80'   # cambios preparados
  red       '#f87171'   # error
)
[[ -r ~/.config/tlatolk/colores.zsh ]] && source ~/.config/tlatolk/colores.zsh
typeset -g TL_RAMA=$''    # ícono de rama
typeset -g TL_CARPETA=$'' # ícono de carpeta abierta

# Git: rama, ● ámbar si hay cambios sin preparar, + verde si hay cambios preparados
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' unstagedstr " %F{${TL[contraste]}}●"
zstyle ':vcs_info:git:*' stagedstr " %F{${TL[green]}}+"
zstyle ':vcs_info:git:*' formats '%b%u%c'
zstyle ':vcs_info:git:*' actionformats '%b (%a)%u%c'

# Medir cuánto tardó el último comando
_tl_preexec() { typeset -g _tl_inicio=$EPOCHREALTIME }

_tl_precmd() {
  vcs_info
  local L="%F{${TL[linea]}}"   # color de las líneas
  local sep=" ${L}──%f "        # separador entre partes

  # Duración (solo si tardó 3 s o más)
  local dur=""
  if [[ -n $_tl_inicio ]]; then
    local s=$(( EPOCHREALTIME - _tl_inicio ))
    (( s >= 3 )) && dur=$(LC_NUMERIC=C printf '%.1fs' $s)
    unset _tl_inicio
  fi

  # ╭─ carpeta (usuario@máquina solo si entras por SSH)
  local p="${L}╭─%f "
  [[ -n $SSH_CONNECTION ]] && p+="%F{${TL[muted]}}%n@%m%f${sep}"
  p+="%F{${TL[acento]}}${TL_CARPETA} %B%3~%b%f"

  # ── rama de git
  [[ -n $vcs_info_msg_0_ ]] && p+="${sep}%F{${TL[acento2]}}${TL_RAMA} %F{${TL[acento3]}}${vcs_info_msg_0_}%f"

  # ── duración
  [[ -n $dur ]] && p+="${sep}%F{${TL[contraste]}}${dur}%f"

  # Una línea de aire entre comandos (menos en el primero)
  local aire=""
  [[ -n $_tl_ya_hubo ]] && aire=$'\n'
  typeset -g _tl_ya_hubo=1

  # ╰─❯  (❯ cyan, o roja si el último comando falló)
  PROMPT="${aire}${p}
${L}╰─%(?.%F{${TL[acento]}}.%F{${TL[red]}})❯%f "
  # A la derecha: código de error (si hubo) y la hora
  RPROMPT="%(?..%F{${TL[red]}}✘ %? )%F{${TL[muted]}}%D{%H:%M}%f"
}

add-zsh-hook preexec _tl_preexec
add-zsh-hook precmd _tl_precmd

# Al escribir comandos largos, que el RPROMPT no estorbe
setopt transient_rprompt
