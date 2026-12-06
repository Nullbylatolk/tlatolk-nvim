#!/usr/bin/env bash
# tlatolk-nvim · instalador
#
# Deja listo un entorno completo en Ubuntu (también WSL) o Fedora:
# Neovim, Node, pnpm, zsh, Claude Code, la terminal con tu tema y tu second brain.
#
#   curl -fsSL https://raw.githubusercontent.com/Nullbylatolk/tlatolk-nvim/main/instalar.sh | bash
#   bash ~/.config/nvim/instalar.sh            # volver a correrlo (salta lo que ya está)
#   bash ~/.config/nvim/instalar.sh --perfil   # cambiar nombre, tema o second brain
#
# Pide la contraseña de sudo para los paquetes del sistema.

set -e

# Con "curl | bash" el script llega por la entrada estándar, y cualquier programa que la
# lea (cmd.exe en WSL, por ejemplo) se comería el resto. Se baja a un archivo y se vuelve
# a correr desde ahí, con el teclado como entrada.
if [ ! -t 0 ] && [ -z "${TLATOLK_ARCHIVO:-}" ]; then
  tmp=$(mktemp /tmp/tlatolk-instalar.XXXXXX)
  curl -fsSL https://raw.githubusercontent.com/Nullbylatolk/tlatolk-nvim/main/instalar.sh -o "$tmp"
  TLATOLK_ARCHIVO=1 exec bash "$tmp" "$@" </dev/tty
fi

REPO_URL="https://github.com/Nullbylatolk/tlatolk-nvim"
CONF="$HOME/.config/nvim"
DATOS="$HOME/.config/tlatolk"          # tus respuestas y colores generados
PERFIL_ENV="$DATOS/perfil.env"

paso()  { printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }
ok()    { printf '    \033[32m✓\033[0m %s\n' "$*"; }
aviso() { printf '    \033[33m!\033[0m %s\n' "$*"; PENDIENTES+=("$*"); }
tiene() { command -v "$1" >/dev/null 2>&1; }
# Lee del teclado aunque el script venga por "curl | bash"
preguntar() { local r; read -r -p "$1" r </dev/tty || true; printf '%s' "$r"; }
PENDIENTES=()
CAMBIAR_PERFIL=false
[ "${1:-}" = "--perfil" ] && CAMBIAR_PERFIL=true

if tiene apt-get; then DISTRO=ubuntu
elif tiene dnf; then DISTRO=fedora
else echo "Este instalador es para Ubuntu/WSL o Fedora."; exit 1; fi
ES_WSL=false
grep -qi microsoft /proc/version 2>/dev/null && ES_WSL=true
WIN_HOME=""   # tu carpeta de usuario de Windows vista desde WSL (/mnt/c/Users/...)
if [ "$ES_WSL" = true ]; then
  WIN_HOME=$(cd /mnt/c && wslpath "$(/mnt/c/Windows/System32/cmd.exe /c 'echo %USERPROFILE%' </dev/null 2>/dev/null | tr -d '\r')" 2>/dev/null) || WIN_HOME=""
fi

ARCH=$(uname -m)                      # x86_64 o aarch64
NVIM_ARCH=$([ "$ARCH" = aarch64 ] && echo arm64 || echo x86_64)
mkdir -p "$HOME/.local/bin" "$DATOS"
export PATH="$HOME/.local/bin:$PATH"

printf '\n\033[1;36mtlatolk-nvim\033[0m · %s %s %s\n' "$DISTRO" "$([ "$ES_WSL" = true ] && echo '(WSL)')" "$ARCH"

# ── 1. Paquetes base ─────────────────────────────────────────
paso "Paquetes base (compilador, git, ripgrep, fd, figlet…)"
if [ "$DISTRO" = ubuntu ]; then
  sudo apt-get update -y
  sudo apt-get install -y build-essential git curl wget unzip tar ripgrep fd-find figlet python3
  # En Ubuntu el comando se llama fdfind; el buscador lo prefiere como "fd"
  tiene fd || ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"
else
  sudo dnf install -y git curl wget unzip tar gcc gcc-c++ make ripgrep fd-find figlet python3
fi
ok "listo"

# ── 2. Esta configuración ────────────────────────────────────
paso "tlatolk-nvim en ~/.config/nvim"
if [ ! -f "$CONF/temas.json" ]; then
  if [ -d "$CONF" ]; then
    mv "$CONF" "$CONF.bak.$(date +%s)"
    ok "tu config anterior quedó en $CONF.bak.*"
  fi
  git clone --depth 1 "$REPO_URL" "$CONF"
fi
ok "en $CONF"

# ── 3. Tu perfil: nombre, tema y second brain ────────────────
paso "Tu perfil"
[ -f "$PERFIL_ENV" ] && . "$PERFIL_ENV"
if [ -z "${NOMBRE:-}" ] || [ "$CAMBIAR_PERFIL" = true ]; then
  echo
  def_nombre=$(echo "${NOMBRE:-$USER}" | tr '[:lower:]' '[:upper:]')
  r=$(preguntar "    ¿Cómo te llamas? (sale en grande al abrir Neovim) [$def_nombre]: ")
  NOMBRE="${r:-$def_nombre}"

  echo
  echo "    Elige tu tema (Neovim, terminal y prompt):"
  python3 - "$CONF/temas.json" <<'PY'
import json, sys
t = json.load(open(sys.argv[1]))
for i, k in enumerate([k for k in t if k != "base"], 1):
    h = t[k]["acento"].lstrip("#"); r, g, b = (int(h[j:j+2], 16) for j in (0, 2, 4))
    f = t[k]["bg"].lstrip("#"); fr, fg, fb = (int(f[j:j+2], 16) for j in (0, 2, 4))
    print(f"      {i}) \033[48;2;{fr};{fg};{fb}m\033[38;2;{r};{g};{b}m ███ {t[k]['nombre']:<14}\033[0m  ({k})")
PY
  TEMAS=($(python3 -c 'import json,sys; print(" ".join(k for k in json.load(open(sys.argv[1])) if k!="base"))' "$CONF/temas.json"))
  r=$(preguntar "    Número [1]: ")
  [[ "$r" =~ ^[0-9]+$ ]] && [ "$r" -ge 1 ] && [ "$r" -le ${#TEMAS[@]} ] || r=1
  TEMA="${TEMAS[$((r - 1))]}"

  echo
  echo "    Fondo animado de la pantalla de inicio:"
  echo "      1) Lluvia      2) Montañas de noche      3) Ciudad de noche      4) Jardín zen"
  r=$(preguntar "    Número [1]: ")
  case "$r" in 2) FONDO=montanas;; 3) FONDO=ciudad;; 4) FONDO=zen;; *) FONDO=lluvia;; esac

  echo
  echo "    Second brain (notas en markdown que Claude lee y escribe, y que abres en Obsidian):"
  echo "      1) Crear uno nuevo"
  echo "      2) Ya tengo uno en un repo de git"
  echo "      3) No usar"
  r=$(preguntar "    Número [1]: ")
  case "$r" in
    2) SB_MODO=repo; SB_URL=$(preguntar "    URL del repo (https://github.com/usuario/second-brain): ");;
    3) SB_MODO=no; SB_URL="";;
    *) SB_MODO=nuevo; SB_URL="";;
  esac

  cat > "$PERFIL_ENV" <<EOF
NOMBRE=$(printf '%q' "$NOMBRE")
TEMA=$TEMA
FONDO=$FONDO
SB_MODO=$SB_MODO
SB_URL=$(printf '%q' "$SB_URL")
EOF
fi
FONDO="${FONDO:-lluvia}"
ok "$NOMBRE · tema $TEMA · fondo $FONDO · second brain: $SB_MODO"

# Zona horaria (para el second brain)
ZONA=$(timedatectl show -p Timezone --value 2>/dev/null || cat /etc/timezone 2>/dev/null || echo UTC)

# perfil.lua para Neovim, con el logo de tu nombre hecho con figlet
LOGO=$(figlet -f slant -w 300 "$NOMBRE" 2>/dev/null || echo "$NOMBRE")
python3 - "$CONF/perfil.lua" "$NOMBRE" "$TEMA" "$LOGO" "$FONDO" <<'PY'
import sys
destino, nombre, tema, logo, fondo = sys.argv[1:6]
lineas = [l.rstrip() for l in logo.split("\n")]
while lineas and not lineas[-1].strip(): lineas.pop()
while lineas and not lineas[0].strip(): lineas.pop(0)
def lua(s): return "[==[" + s + "]==]"
with open(destino, "w", encoding="utf-8") as f:
    f.write("-- Generado por instalar.sh (para cambiarlo: bash ~/.config/nvim/instalar.sh --perfil)\n")
    f.write("return {\n")
    f.write(f"  nombre = {lua(nombre)},\n  tema = {lua(tema)},\n  fondo = {lua(fondo)},\n")
    f.write('  second_brain = "~/second-brain",\n  logo = {\n')
    for l in lineas: f.write(f"    {lua(l)},\n")
    f.write("  },\n}\n")
PY
ok "Neovim: logo de $NOMBRE, tema $TEMA y fondo $FONDO"

# Colores del tema para la terminal y el prompt
eval "$(python3 - "$CONF/temas.json" "$TEMA" <<'PY'
import json, sys
t = json.load(open(sys.argv[1]))
c = {**t["base"], **t["cyan"], **t.get(sys.argv[2], {})}
for k, v in c.items(): print(f"C_{k}='{v}'")
PY
)"
PALETA=("$C_bg_alt" "$C_red" "$C_green" "$C_contraste" "$C_blue" "$C_indigo" "$C_acento" "$C_fg"
        "$C_muted" "#fca5a5" "#86efac" "#fcd34d" "#7dd3fc" "#a5b4fc" "$C_acento3" "#ffffff")

# ── 4. Neovim 0.12+ ──────────────────────────────────────────
paso "Neovim"
nvim_ok() {
  tiene nvim || return 1
  local v; v=$(nvim --version | head -1 | grep -oE '[0-9]+\.[0-9]+' | head -1)
  [ "${v%%.*}" -gt 0 ] || [ "${v#*.}" -ge 12 ]
}
if ! nvim_ok && [ "$DISTRO" = fedora ]; then
  sudo dnf install -y neovim || true  # Fedora suele traerlo reciente
fi
if ! nvim_ok; then
  # Binario oficial (el de los repos de Ubuntu está atrasado)
  tmp=$(mktemp -d)
  curl -fL -o "$tmp/nvim.tar.gz" \
    "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-$NVIM_ARCH.tar.gz"
  sudo rm -rf "/opt/nvim-linux-$NVIM_ARCH"
  sudo tar -C /opt -xzf "$tmp/nvim.tar.gz"
  sudo ln -sf "/opt/nvim-linux-$NVIM_ARCH/bin/nvim" /usr/local/bin/nvim
  rm -rf "$tmp"
  hash -r
fi
ok "$(nvim --version | head -1)"

# ── 5. Node con nvm ──────────────────────────────────────────
paso "Node (nvm, última LTS)"
export NVM_DIR="$HOME/.nvm"
if [ ! -s "$NVM_DIR/nvm.sh" ]; then
  curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
fi
set +e                                # nvm no se lleva bien con set -e
. "$NVM_DIR/nvm.sh"
nvm install --lts >/dev/null
nvm alias default 'lts/*' >/dev/null
nvm use default >/dev/null
set -e
case "$(command -v node)" in
  "$NVM_DIR"*) ok "node $(node --version) (de Linux)";;
  *) aviso "node apunta a $(command -v node); debería estar en ~/.nvm (¿Node de Windows?)";;
esac

# ── 6. pnpm con corepack ─────────────────────────────────────
paso "pnpm (corepack)"
npm install -g corepack >/dev/null    # desde Node 25 ya no viene incluido
hash -r
corepack enable pnpm
ok "pnpm $(COREPACK_ENABLE_DOWNLOAD_PROMPT=0 pnpm --version)"

# ── 7. tree-sitter (compila los lenguajes del resaltado) ─────
paso "tree-sitter-cli"
npm install -g --allow-scripts=tree-sitter-cli tree-sitter-cli >/dev/null  # npm 11+ pide permiso
hash -r
ok "$(tree-sitter --version)"

# ── 8. GitHub CLI ────────────────────────────────────────────
paso "GitHub CLI (gh)"
if ! tiene gh; then
  if [ "$DISTRO" = ubuntu ]; then
    sudo mkdir -p -m 755 /etc/apt/keyrings
    curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
      | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg >/dev/null
    sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
      | sudo tee /etc/apt/sources.list.d/github-cli.list >/dev/null
    sudo apt-get update -y && sudo apt-get install -y gh
  else
    sudo dnf install -y dnf5-plugins
    sudo dnf config-manager addrepo --from-repofile=https://cli.github.com/packages/rpm/gh-cli.repo || true
    sudo dnf install -y gh
  fi
fi
ok "$(gh --version | head -1)"
GH_OK=false
gh auth status >/dev/null 2>&1 && GH_OK=true
[ "$GH_OK" = true ] || aviso "Inicia sesión en GitHub:  gh auth login  y luego  gh auth setup-git"

# ── 9. lazygit ───────────────────────────────────────────────
paso "lazygit"
if ! tiene lazygit; then
  if [ "$DISTRO" = fedora ]; then
    sudo dnf install -y lazygit
  elif ! sudo apt-get install -y lazygit 2>/dev/null; then
    # Ubuntu 24.04 no lo trae: se baja de GitHub
    v=$(curl -fsSL https://api.github.com/repos/jesseduffield/lazygit/releases/latest | grep -oE '"tag_name": *"v[^"]+"' | grep -oE '[0-9][^"]+')
    la=$([ "$ARCH" = aarch64 ] && echo arm64 || echo x86_64)
    tmp=$(mktemp -d)
    curl -fL -o "$tmp/lg.tar.gz" "https://github.com/jesseduffield/lazygit/releases/download/v$v/lazygit_${v}_Linux_${la}.tar.gz"
    tar -C "$tmp" -xzf "$tmp/lg.tar.gz" lazygit
    install "$tmp/lazygit" "$HOME/.local/bin/lazygit"
    rm -rf "$tmp"
  fi
fi
ok "$(lazygit --version | grep -oE 'version=[^,]+' | head -1)"

# ── 10. Claude Code ──────────────────────────────────────────
paso "Claude Code"
if ! tiene claude; then
  curl -fsSL https://claude.ai/install.sh | bash || npm install -g @anthropic-ai/claude-code
fi
tiene claude && ok "claude instalado" || aviso "Claude Code no se pudo instalar; prueba: npm install -g @anthropic-ai/claude-code"

# ── 11. Git ──────────────────────────────────────────────────
paso "Git"
git config --global init.defaultBranch main
git config --global core.autocrlf input    # sin los ^M de Windows
# Sin nombre y correo, git no deja hacer commits (y el second brain hace el primero)
if ! git config --global user.name >/dev/null; then
  r=$(preguntar "    Tu nombre para los commits de git [$NOMBRE]: ")
  git config --global user.name "${r:-$NOMBRE}"
fi
if ! git config --global user.email >/dev/null; then
  r=$(preguntar "    Tu correo para git (el de tu cuenta de GitHub; Enter para después): ")
  if [ -n "$r" ]; then git config --global user.email "$r"
  else aviso "Configura tu correo: git config --global user.email tu@correo"; fi
fi
ok "git como $(git config --global user.name)"

# ── 12. zsh + oh-my-zsh + prompt ─────────────────────────────
paso "zsh, oh-my-zsh y el prompt"
if ! tiene zsh; then
  if [ "$DISTRO" = ubuntu ]; then sudo apt-get install -y zsh; else sudo dnf install -y zsh; fi
fi
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi
mkdir -p "$HOME/.oh-my-zsh/custom/themes"
ln -sf "$CONF/zsh/tlatolk.zsh-theme" "$HOME/.oh-my-zsh/custom/themes/tlatolk.zsh-theme"
cat > "$DATOS/colores.zsh" <<EOF
# Generado por instalar.sh (tema $TEMA)
TL[linea]='$C_muted'; TL[acento]='$C_acento'; TL[acento2]='$C_acento2'; TL[acento3]='$C_acento3'
TL[muted]='$C_muted'; TL[contraste]='$C_contraste'; TL[green]='$C_green'; TL[red]='$C_red'
EOF
if grep -q '^ZSH_THEME="robbyrussell"' "$HOME/.zshrc" 2>/dev/null; then
  sed -i 's/^ZSH_THEME="robbyrussell"/ZSH_THEME="tlatolk"/' "$HOME/.zshrc"
fi
grep -q '^ZSH_THEME="tlatolk"' "$HOME/.zshrc" 2>/dev/null \
  && ok "prompt tlatolk con tu tema" \
  || aviso "Para el prompt: en ~/.zshrc pon ZSH_THEME=\"tlatolk\""
if ! grep -qE '^[^#]*NVM_DIR' "$HOME/.zshrc" 2>/dev/null; then
  printf '\nexport NVM_DIR="$HOME/.nvm"\n[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"\n' >> "$HOME/.zshrc"
fi
if [ "$(basename "${SHELL:-}")" != zsh ]; then
  sudo chsh -s "$(command -v zsh)" "$USER"
  aviso "zsh queda como shell por defecto: abre una terminal nueva"
fi
ok "$(zsh --version)"

# ── 13. Terminal: fuente y colores ───────────────────────────
paso "Terminal"
if tiene ghostty; then
  mkdir -p "$HOME/.config/ghostty"
  dest="$HOME/.config/ghostty/config.ghostty"
  if [ -e "$dest" ] && ! grep -q 'generado por tlatolk-nvim' "$dest"; then
    mv "$dest" "$dest.bak"; ok "tu config de Ghostty anterior quedó en $dest.bak"
  fi
  {
    echo "# Ghostty · generado por tlatolk-nvim (tema $TEMA). Recargar: Ctrl+Shift+,"
    echo
    cat "$CONF/ghostty/base.ghostty"
    echo
    echo "# ── Colores ($TEMA) ──"
    echo "background = $C_bg"; echo "foreground = $C_fg"
    echo "cursor-color = $C_acento"; echo "cursor-text = $C_bg"
    echo "selection-background = $C_bg_sel"; echo "selection-foreground = $C_fg"
    for i in "${!PALETA[@]}"; do echo "palette = $i=${PALETA[$i]}"; done
  } > "$dest"
  ok "Ghostty con tu tema (Ctrl+Shift+, para recargar)"
fi

# Nerd Font (íconos). En WSL va en Windows, no en Linux.
if [ "$ES_WSL" = true ]; then
  aviso "Fuente: en PowerShell  winget install DEVCOM.JetBrainsMonoNerdFont  y reabre Windows Terminal"
elif ! fc-list 2>/dev/null | grep -qi 'JetBrainsMono Nerd'; then
  mkdir -p "$HOME/.local/share/fonts"
  tmp=$(mktemp -d)
  curl -fL -o "$tmp/jb.zip" https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip
  unzip -oq "$tmp/jb.zip" -d "$HOME/.local/share/fonts"
  rm -rf "$tmp"
  fc-cache -f >/dev/null
  ok "JetBrainsMono Nerd Font instalada"
fi

# ── 14. Ajustes de WSL ───────────────────────────────────────
if [ "$ES_WSL" = true ]; then
  paso "WSL"
  # Que Ubuntu no use el node/npm/corepack de Windows
  if ! grep -q 'appendWindowsPath' /etc/wsl.conf 2>/dev/null; then
    printf '\n[interop]\nappendWindowsPath=false\n' | sudo tee -a /etc/wsl.conf >/dev/null
    aviso "Reinicia WSL para aplicar: en PowerShell  wsl --shutdown"
  fi
  # Sin las rutas de Windows, Neovim no encuentra el portapapeles: se enlazan a mano
  ln -sf /mnt/c/Windows/System32/clip.exe "$HOME/.local/bin/clip.exe"
  ln -sf /mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe "$HOME/.local/bin/powershell.exe"
  ln -sf /mnt/c/Windows/explorer.exe "$HOME/.local/bin/explorer.exe"
  ok "portapapeles de Windows enlazado"

  # Windows Terminal: tu tema y un perfil ya configurado (fragmento: no toca settings.json)
  if [ -n "$WIN_HOME" ] && [ -d "$WIN_HOME/AppData/Local" ]; then
    FRAG="$WIN_HOME/AppData/Local/Microsoft/Windows Terminal/Fragments/tlatolk"
    mkdir -p "$FRAG"
    # Un archivo por distro: así instalarlo en otra distro no borra el perfil de esta
    rm -f "$FRAG/tlatolk.json"   # nombre viejo, compartido por todas las distros
    python3 - "$FRAG/${WSL_DISTRO_NAME:-Ubuntu}.json" "${WSL_DISTRO_NAME:-Ubuntu}" "$TEMA" "${PALETA[@]}" <<PY
import json, sys
destino, distro, tema, *p = sys.argv[1:]
nombres = ["black", "red", "green", "yellow", "blue", "purple", "cyan", "white",
           "brightBlack", "brightRed", "brightGreen", "brightYellow", "brightBlue",
           "brightPurple", "brightCyan", "brightWhite"]
esquema = {"name": f"Tlatolk {tema}", "background": "$C_bg", "foreground": "$C_fg",
           "cursorColor": "$C_acento", "selectionBackground": "$C_bg_sel",
           **dict(zip(nombres, p))}
json.dump({
  "schemes": [esquema],
  "profiles": [{
    "name": f"{distro} · Tlatolk",
    "commandline": f"wsl.exe -d {distro} --cd ~",
    "colorScheme": f"Tlatolk {tema}",
    "font": {"face": "JetBrainsMono Nerd Font", "size": 12},
    "padding": "8, 6",
  }],
}, open(destino, "w", encoding="utf-8"), indent=2, ensure_ascii=False)
PY
    ok "Windows Terminal: perfil \"${WSL_DISTRO_NAME:-Ubuntu} · Tlatolk\" (reabre la terminal y elígelo)"
  fi
fi

# ── 15. Second brain ─────────────────────────────────────────
SB_DIR="$HOME/second-brain"
if [ "$SB_MODO" != no ]; then
  paso "Second brain"
  # En WSL la bóveda vive del lado de Windows (Obsidian de Windows no puede vigilar
  # carpetas de WSL) y ~/second-brain es un enlace a ella.
  SB_REAL="$SB_DIR"
  if [ "$ES_WSL" = true ] && [ -n "$WIN_HOME" ] && [ -d "$WIN_HOME" ]; then
    SB_REAL="$WIN_HOME/second-brain"
    if [ -d "$SB_DIR" ] && [ ! -L "$SB_DIR" ] && [ ! -e "$SB_REAL" ]; then
      mv "$SB_DIR" "$SB_REAL"; ok "bóveda movida a $SB_REAL"
    fi
  fi

  if [ ! -d "$SB_REAL/.git" ]; then
    if [ "$SB_MODO" = repo ]; then
      if [ "$GH_OK" = true ] && [[ "$SB_URL" == *github.com* ]]; then
        gh repo clone "$SB_URL" "$SB_REAL"
      else
        git clone "$SB_URL" "$SB_REAL"
      fi
    else
      # Bóveda nueva desde la plantilla, con tu nombre y zona horaria (sin pisar nada que ya exista)
      mkdir -p "$SB_REAL"
      cp -r --update=none "$CONF/plantillas/second-brain/." "$SB_REAL/" 2>/dev/null \
        || cp -rn "$CONF/plantillas/second-brain/." "$SB_REAL/" 2>/dev/null
      for f in "$SB_REAL/CLAUDE.md" "$SB_REAL/01-YOU/identity.md"; do
        NOMBRE="$NOMBRE" ZONA="$ZONA" FECHA="$(date +%Y-%m-%d)" python3 - "$f" <<'PY'
import os, sys
p = sys.argv[1]; s = open(p, encoding="utf-8").read()
for k in ("NOMBRE", "ZONA", "FECHA"): s = s.replace("{{" + k + "}}", os.environ[k])
open(p, "w", encoding="utf-8").write(s)
PY
      done
      git -C "$SB_REAL" init -q -b main
    fi
  fi

  # Primer commit de una bóveda nueva (también si una corrida anterior se quedó a medias)
  if [ "$SB_MODO" = nuevo ] && [ -d "$SB_REAL/.git" ] && ! git -C "$SB_REAL" rev-parse -q --verify HEAD >/dev/null; then
    git -C "$SB_REAL" add -A
    git -C "$SB_REAL" -c user.name="$(git config user.name || echo "$NOMBRE")" \
      -c user.email="$(git config user.email || echo "$USER@localhost")" \
      commit -qm "Bóveda inicial (tlatolk-nvim)"
    ok "bóveda nueva en $SB_REAL"
    if [ "$GH_OK" = true ]; then
      r=$(preguntar "    ¿Subirla a un repo PRIVADO de tu GitHub para tenerla en todas tus máquinas? [S/n]: ")
      if [[ ! "$r" =~ ^[nN] ]]; then
        (cd "$SB_REAL" && gh repo create second-brain --private --source=. --remote=origin --push) \
          && ok "subida a GitHub como second-brain (privado)" \
          || aviso "No se pudo crear el repo; luego: cd ~/second-brain && gh repo create second-brain --private --source=. --remote=origin --push"
      fi
    else
      aviso "Para tenerla en otras máquinas: gh auth login y luego  cd ~/second-brain && gh repo create second-brain --private --source=. --remote=origin --push"
    fi
  fi
  if [ "$SB_REAL" != "$SB_DIR" ] && [ -d "$SB_REAL/.git" ]; then
    [ -e "$SB_DIR" ] || ln -s "$SB_REAL" "$SB_DIR"
    git -C "$SB_REAL" config core.fileMode false   # NTFS no guarda permisos
    ok "~/second-brain → $SB_REAL"
  fi

  ln -sf "$CONF/bin/sb" "$HOME/.local/bin/sb"
  ok "comando sb (sb, sb hoy, sb sync, sb claude)"

  # Sincronizar sola cada 15 min, si la bóveda tiene remoto
  if git -C "$SB_DIR" remote get-url origin >/dev/null 2>&1 && systemctl --user show-environment >/dev/null 2>&1; then
    mkdir -p "$HOME/.config/systemd/user"
    cat > "$HOME/.config/systemd/user/sb-sync.service" <<UNIT
[Unit]
Description=Sincronizar el second brain

[Service]
Type=oneshot
Environment=SECOND_BRAIN=$SB_DIR
ExecStart=$HOME/.local/bin/sb sync
UNIT
    cat > "$HOME/.config/systemd/user/sb-sync.timer" <<UNIT
[Unit]
Description=Sincronizar el second brain cada 15 minutos

[Timer]
OnBootSec=2min
OnUnitActiveSec=15min

[Install]
WantedBy=timers.target
UNIT
    systemctl --user daemon-reload
    systemctl --user enable --now sb-sync.timer >/dev/null 2>&1
    ok "se sincroniza sola cada 15 min"
  fi

  # Claude Code y el second brain
  mkdir -p "$HOME/.claude/skills"
  if ! grep -q "second-brain:start" "$HOME/.claude/CLAUDE.md" 2>/dev/null; then
    cat "$CONF/claude/CLAUDE-second-brain.md" >> "$HOME/.claude/CLAUDE.md"
  fi
  if [ -e "$HOME/.claude/skills/sync" ] && [ ! -L "$HOME/.claude/skills/sync" ]; then
    mv "$HOME/.claude/skills/sync" "$HOME/.claude/skills/sync.bak"
  fi
  ln -sfn "$CONF/claude/skills/sync" "$HOME/.claude/skills/sync"
  python3 - "$HOME/.claude/settings.json" "$SB_DIR" <<'PY'
import json, os, sys
path, vault = sys.argv[1], sys.argv[2]
data = {}
if os.path.exists(path):
    txt = open(path).read().strip()
    data = json.loads(txt) if txt else {}
dirs = data.setdefault("permissions", {}).setdefault("additionalDirectories", [])
if vault not in dirs:
    dirs.append(vault)
    with open(path, "w") as f:
        json.dump(data, f, indent=2); f.write("\n")
PY
  ok "Claude lee tu second brain desde cualquier proyecto (/sync incluido)"

  # Obsidian
  if [ "$ES_WSL" = true ]; then
    aviso "Obsidian: en PowerShell  winget install Obsidian.Obsidian  y abre como bóveda  $(wslpath -w "$SB_REAL" 2>/dev/null || echo "$SB_REAL")"
  elif tiene flatpak; then
    flatpak info md.obsidian.Obsidian >/dev/null 2>&1 \
      || flatpak install -y flathub md.obsidian.Obsidian \
      || aviso "No se pudo instalar Obsidian: flatpak install flathub md.obsidian.Obsidian"
    ok "Obsidian (abre la carpeta $SB_DIR como bóveda)"
  else
    aviso "Instala Obsidian desde https://obsidian.md y abre $SB_DIR como bóveda"
  fi
fi

# ~/.local/bin en el PATH (fd, lazygit, sb, claude…)
for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
  [ -f "$rc" ] || continue
  # Solo cuenta una línea activa (el .zshrc de oh-my-zsh trae una comentada con .local/bin)
  grep -qE '^[^#]*\.local/bin' "$rc" || printf '\nexport PATH="$HOME/.local/bin:$PATH"\n' >> "$rc"
done

# ── Listo ────────────────────────────────────────────────────
hex() { local h=${1#\#}; printf '%d;%d;%d' 0x${h:0:2} 0x${h:2:2} 0x${h:4:2}; }
A="\033[1;38;2;$(hex "$C_acento")m"; B="\033[38;2;$(hex "$C_acento3")m"; R="\033[0m"
echo
printf "$A"; figlet -f slant -w 200 "tlatolk" 2>/dev/null || echo "  tlatolk"; printf "$R"
printf "$B   ╭─────────────────────────────────────────╮$R\n"
printf "$B   │   De tu buen amigo tlatolk para ti :D   │$R\n"
printf "$B   ╰─────────────────────────────────────────╯$R\n"
echo
echo "   Abre una terminal nueva y escribe:  nvim"
echo "   (la primera vez acepta instalar los plugins; luego :qa y vuelve a abrir)"
if [ ${#PENDIENTES[@]} -gt 0 ]; then
  printf '\n\033[1;33m   Te falta hacer a mano:\033[0m\n'
  for p in "${PENDIENTES[@]}"; do echo "     - $p"; done
fi
echo
