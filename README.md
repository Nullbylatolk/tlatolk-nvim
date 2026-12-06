<p align="center"><img src="assets/rayos.svg" alt="tlatolk-nvim" width="100%"></p>

# tlatolk-nvim

Un entorno de desarrollo completo con **Neovim 0.12+**, listo con un solo comando: editor, terminal, prompt, Node, Claude Code y un *second brain* de notas, todo con el mismo tema. Sin LazyVim ni lazy.nvim: usa el gestor de plugins integrado (`vim.pack`) y una sola configuración en `init.lua` que se puede leer de principio a fin.

Al instalarlo te pregunta:

1. **Tu nombre**, que sale en grande (con `figlet`) al abrir Neovim, sobre una lluvia animada.
2. **Tu tema**, que se aplica a Neovim, a la terminal (Ghostty o Windows Terminal) y al prompt de zsh.
3. **El fondo animado** de la pantalla de inicio: lluvia, montañas, ciudad o jardín zen.
4. **Tu second brain**: crear uno nuevo, usar uno que ya tengas en git, o ninguno.

## Contenido

- [Instalación](#instalación)
- [Temas](#temas)
- [Fondos del inicio](#fondos-del-inicio)
- [Qué incluye](#qué-incluye)
- [Second brain](#second-brain)
- [Atajos](#atajos)
- [Cambiar tu perfil y actualizar](#cambiar-tu-perfil-y-actualizar)
- [Windows desde cero (WSL)](#windows-desde-cero-wsl)
- [Solución de problemas](#solución-de-problemas)

---

## Instalación

Funciona en **Ubuntu** (24.04 o más nueva, también dentro de WSL) y **Fedora**.

```bash
curl -fsSL https://raw.githubusercontent.com/Nullbylatolk/tlatolk-nvim/main/instalar.sh | bash
```

Pide tu contraseña de `sudo` para los paquetes del sistema y hace cuatro preguntas. Se puede correr las veces que quieras: lo que ya está instalado se salta. Al final te dice qué falta hacer a mano (por ejemplo `gh auth login`).

Después abre una terminal nueva y escribe `nvim`. La primera vez acepta instalar los plugins, espera a que terminen, sal con `:qa` y vuelve a abrir.

> Si ya tenías una config en `~/.config/nvim`, se guarda como `~/.config/nvim.bak.<fecha>`. Si tenías una config de Ghostty, queda como `config.ghostty.bak`.

**Qué instala:** paquetes base (compilador, ripgrep, fd, figlet) · Neovim 0.12+ · Node LTS con nvm · pnpm con corepack · tree-sitter-cli · GitHub CLI · lazygit · Claude Code · zsh con oh-my-zsh y el prompt `tlatolk` · JetBrainsMono Nerd Font · tu second brain con Obsidian.

En **Windows** todo corre dentro de Ubuntu en WSL; si nunca has configurado WSL, empieza en [Windows desde cero](#windows-desde-cero-wsl).

---

## Temas

| Tema | Acento |
|---|---|
| `cyan` | Cyan neón sobre azul petróleo |
| `violeta` | Violeta sobre morado oscuro |
| `verde` | Verde menta neón |
| `ambar` | Ámbar sobre café oscuro |
| `rosa` | Rosa sobre vino oscuro |
| `bosque` | Verde bosque, tonos tierra |
| `carmesi` | Rojo carmesí sobre negro rojizo |

Todos están en `temas.json`. Cada tema define el fondo, tres tonos de acento, el texto y un color de contraste para los textos entre comillas; Neovim, la terminal y el prompt leen el mismo archivo. Para cambiar de tema: `bash ~/.config/nvim/instalar.sh --perfil`.

Para crear el tuyo, copia un tema dentro de `temas.json`, cámbiale el nombre y los colores, y elígelo con `--perfil`.

---

## Fondos del inicio

Al abrir `nvim` sin archivo, tu nombre aparece sobre un fondo animado con los colores de tu tema:

| Fondo | Qué se ve |
|---|---|
| `lluvia` | Gotas que caen a distintas velocidades |
| `montanas` | Dos cordilleras con nieve en las cimas, estrellas que titilan, luna y estrellas fugaces |
| `ciudad` | Edificios de noche con ventanas que se prenden y apagan, y una antena que parpadea |
| `zen` | Arena rastrillada que ondula, piedras con círculos alrededor y pétalos que caen |

En la pantalla de inicio, `c` cambia de fondo para probarlos. El que sale siempre se elige con `bash ~/.config/nvim/instalar.sh --perfil`.

---

## Qué incluye

| Parte | Plugin / herramienta | Para qué |
|---|---|---|
| Tema | `solarized-osaka.nvim` + **7 temas propios** (`temas.json`) | Fondo oscuro, bordes y acentos del color que elijas; el código también usa la paleta |
| Íconos | `mini.icons` | Ícono y color por tipo de archivo (necesita Nerd Font) |
| Barra de estado | `lualine.nvim` | Modo, rama, cambios de git, errores, LSP activo; con los mismos lados inclinados que las pestañas (propias, en `init.lua`) |
| Ruta arriba | `dropbar.nvim` | `src › app › app.ts › App › constructor` arriba de cada archivo |
| Comandos y avisos | `noice.nvim` + notifier de snacks | La línea de comandos sale en una card flotante; avisos en la esquina |
| Buscador, árbol, terminal | `snacks.nvim` | Buscadores, árbol de carpetas, terminal flotante, lazygit, guías de sangría, desplazamiento suave |
| Autocompletado | `blink.cmp` + `friendly-snippets` | Menú con documentación al lado, snippets y firma de funciones |
| Atajos | `which-key.nvim` | Al presionar Espacio aparece un menú con lo que sigue |
| Saltar | `flash.nvim` | `s` + 2 letras para saltar a cualquier parte visible |
| Edición | `mini.pairs`, `mini.surround`, `ts-comments.nvim` | Cierra paréntesis, cambia comillas/etiquetas, comenta bien en plantillas |
| Colores y TODO | `mini.hipatterns` | `#00e5ff` se pinta de su color; `TODO`/`FIXME` resaltados |
| Reemplazar | `grug-far.nvim` | Buscar y reemplazar en todo el proyecto |
| Sesiones | `persistence.nvim` | Reabre las pestañas que tenías en cada carpeta |
| Esquemas | `SchemaStore.nvim` | Valida `package.json`, `tsconfig`, `angular.json`, k8s, compose… |
| Git | `gitsigns.nvim`, `codediff.nvim` | Cambios en el margen; vista de diferencias para revisar lo que hizo el agente |
| Resaltado | `nvim-treesitter` (rama `main`) | Resaltado preciso para tsx, typescript, css, json, lua, markdown, etc. |
| LSP | `nvim-lspconfig` + `mason.nvim` | Errores, autocompletado, ir a definición |
| Formateo | `conform.nvim` | Formatea al guardar **solo si el proyecto lo pide**: Biome si hay `biome.json`, Prettier si hay config de Prettier; si no, no toca el archivo |
| Inicio | propio (en `init.lua`) | **Tu nombre** en grande con lluvia animada, cards de menú, atajos y archivos recientes |

**Servidores y formateadores** (Mason los instala solos la primera vez):

| Herramienta | Lenguaje |
|---|---|
| `vtsls` | JavaScript / TypeScript |
| `tailwindcss-language-server` | Clases de Tailwind |
| `eslint-lsp` | Reglas de ESLint del proyecto |
| `css-lsp` | CSS / SCSS |
| `angular-language-server` | Plantillas de Angular (`@if`, `@for`, inputs) |
| `html-lsp` | HTML |
| `emmet-language-server` | Emmet: `div.card>ul>li*3` |
| `json-lsp` | JSON con esquemas |
| `yaml-language-server` | YAML con esquemas (k8s en la carpeta `k8s/`) |
| `dockerfile-language-server` | Dockerfile / Containerfile |
| `lua-language-server` | Lua (para editar esta config) |
| `prettierd` | Formato de JS, TS, CSS, JSON, HTML, Markdown, YAML (si el proyecto usa Prettier) |
| `stylua` | Formato de Lua |

**Archivos del repo:**

- `init.lua`: toda la configuración de Neovim.
- `temas.json`: los 7 temas.
- `instalar.sh`: instala todo y pregunta tu perfil.
- `perfil.lua`: tu nombre, tema y logo. Lo genera el instalador y **no se sube** al repo (está en `.gitignore`).
- `zsh/tlatolk.zsh-theme`: prompt de líneas para zsh (`╭─` / `╰─❯`).
- `ghostty/base.ghostty`: fuente y márgenes de Ghostty (los colores los agrega el instalador según tu tema).
- `bin/sb`: comando del second brain.
- `claude/`: lo de Claude Code para el second brain (bloque global, skill `/sync`, plantilla de `CLAUDE.md` de proyecto).
- `plantillas/second-brain/`: la bóveda inicial que se crea si eliges "crear uno nuevo".

Los plugins, Mason y los parsers de Treesitter se descargan solos en `~/.local/share/nvim`.

---

## Second brain

Una bóveda de notas en markdown en `~/second-brain` que editas en **Obsidian** o en **Neovim**, que **Claude Code lee y escribe** desde cualquier proyecto, y que git sincroniza entre tus máquinas.

Si eliges **crear uno nuevo**, el instalador arma la estructura (`01-YOU`, `02-PROJECTS`, `06-LOG/Daily`, `INBOX`) con tu nombre y zona horaria, y si tienes sesión en GitHub (`gh auth login`), te ofrece subirla a un repo **privado**.

| Desde | Qué |
|---|---|
| `sb` | Abre Neovim en la bóveda |
| `sb hoy` | Nota del día (`06-LOG/Daily/AAAA-MM-DD.md`, con la plantilla) |
| `sb sync` | Guarda, trae y sube los cambios |
| `sb claude` | Claude Code en la bóveda (lee su `CLAUDE.md`) |
| `Espacio n n` | Nota del día |
| `Espacio n i` | Capturar algo al `INBOX/` |
| `Espacio n f` / `Espacio n g` | Buscar nota / buscar texto en las notas |
| `Espacio n s` | Sincronizar ahora |
| `Espacio n c` | Claude en la bóveda, en el panel derecho |
| `gf` sobre `[[nota]]` | Abre la nota enlazada |
| `b` en el inicio | Nota del día |

**Claude Code:**

- En cualquier proyecto, Claude busca su nota en `~/second-brain/02-PROJECTS/` y ofrece actualizarla cuando decidan algo.
- `/sync` dentro de Claude trae, **procesa el INBOX** (manda cada captura a su carpeta), crea el daily y sube.
- Para que un proyecto cargue su nota siempre, copia `claude/proyecto-CLAUDE.md` como `CLAUDE.md` (o `CLAUDE.local.md` si el repo es compartido) en la raíz del proyecto.

**Sincronización:** si la bóveda tiene repo remoto, se sincroniza sola cada 15 minutos (timer de systemd) y al salir de Neovim si editaste notas.

**En WSL** la bóveda vive del lado de Windows (`C:\Users\<usuario>\second-brain`) y `~/second-brain` es un enlace a ella, porque Obsidian de Windows no puede vigilar carpetas de WSL.

---

## Atajos

La tecla líder es **Espacio**. En la pantalla de inicio verás una card con los principales; `Espacio ?` muestra **todos** en un buscador.

### Archivos y navegación

| Tecla | Acción |
|---|---|
| `Espacio f f` | Buscar archivo |
| `Espacio f g` | Buscar texto en el proyecto |
| `Espacio f r` / `Espacio f b` | Recientes / pestañas abiertas |
| `Espacio f s` / `Espacio f S` | Funciones y clases del archivo / del proyecto |
| `Espacio f d` | Errores de todo el proyecto |
| `Espacio f t` | `TODO` / `FIXME` del proyecto |
| `Espacio /` | Buscar la palabra bajo el cursor |
| `Espacio r` | Buscar y reemplazar en el proyecto |
| `s` + 2 letras | Saltar a cualquier parte (luego la letra que aparece) |
| `S` | Seleccionar un bloque de código |
| `Espacio e` | Abrir / cerrar árbol de carpetas (a la derecha) |
| `Espacio h` | Volver a la pantalla de inicio |
| `Espacio w` / `Espacio q` | Guardar / salir |
| `ZR` | Reiniciar Neovim |

En la pantalla de inicio: `1`–`5` abren los últimos archivos y `s` restaura la sesión de la carpeta.

### Sesiones

| Tecla | Acción |
|---|---|
| `Espacio s r` | Restaurar la sesión de esta carpeta |
| `Espacio s l` | Restaurar la última sesión |
| `Espacio s d` | No guardar esta sesión al salir |

### Árbol de carpetas

| Tecla | Acción |
|---|---|
| `l` / `Enter` | Abrir archivo o desplegar carpeta |
| `h` | Plegar carpeta |
| `Backspace` | Subir a la carpeta superior |
| `Z` | Plegar todo |
| `H` | Mostrar / ocultar archivos ocultos |
| `I` | Mostrar / ocultar archivos ignorados por git (ya se muestran en gris, menos `node_modules`, `.git`, `dist`…) |
| `a` | Crear archivo (termina en `/` para carpeta) |
| `r` / `d` / `c` / `m` | Renombrar / borrar / copiar / mover |
| `/` o `i` | Buscar dentro del árbol (`Esc` regresa a la lista) |
| `q` | Cerrar |
| `?` | Ver todos los atajos del árbol |

### Pestañas

| Tecla | Acción |
|---|---|
| `Shift l` / `Shift h` | Pestaña siguiente / anterior |
| `Espacio x` | Cerrar pestaña |

### Código (LSP)

| Tecla | Acción |
|---|---|
| `K` | Info de lo que está bajo el cursor |
| `gd` / `gy` / `gD` | Ir a la definición / al tipo / a la declaración |
| `grn` | Renombrar en todo el proyecto |
| `grr` | Ver dónde se usa |
| `gra` | Arreglos rápidos |
| `]d` / `[d` | Siguiente / anterior error |
| `gri` | Ir a la implementación |
| `Espacio c d` | Ver el error completo |
| `Espacio c a` | Arreglos rápidos (igual que `gra`) |
| `Espacio c f` | Formatear (también se formatea al guardar) |
| `Ctrl n` / `Ctrl p` / `Ctrl y` | Moverse en sugerencias / aceptar |
| `Ctrl espacio` / `Ctrl e` | Abrir / cerrar sugerencias |
| `Tab` / `Shift Tab` | Siguiente / anterior campo de un snippet |

### Edición

| Tecla | Acción |
|---|---|
| `gcc` / `gc` | Comentar línea / selección |
| `gsaiw"` | Rodear la palabra con comillas |
| `gsd"` | Quitar las comillas |
| `gsr"'` | Cambiar `"` por `'` (también etiquetas: `gsrtt`) |

### Interfaz

| Tecla | Acción |
|---|---|
| `Espacio u i` | Prender / apagar los tipos en gris |
| `Espacio u w` | Partir líneas largas |
| `Espacio u d` | Prender / apagar los errores |
| `Espacio u n` | Ver avisos anteriores |

### Terminal, Claude y git

| Tecla | Acción |
|---|---|
| `Ctrl t` | Abrir / esconder terminal flotante |
| `Alt c` | Abrir / esconder Claude Code en panel derecho (sigue corriendo al esconderlo) |
| `Alt h` / `Alt l` | Ir al código / al panel de Claude |
| `Espacio g d` | Ver cambios de git (CodeDiff); `q` para salir |
| `Espacio g g` | Lazygit |
| `]h` / `[h` | Siguiente / anterior parte cambiada |
| `Espacio g p` | Ver el cambio de esta parte |
| `Espacio g r` | Deshacer el cambio de esta parte |
| `Espacio g s` | Preparar esta parte (stage) |
| `Espacio g b` | Quién cambió esta línea |
| `Espacio g l` | Historial del archivo |

Los archivos que Claude modifica se recargan solos al volver al editor.

### Básicos de Neovim

| Tecla | Acción |
|---|---|
| `i` / `Esc` | Entrar a modo Insertar / volver a Normal |
| `u` / `Ctrl r` | Deshacer / rehacer |
| `dd` | Borrar línea (cuidado en modo Normal) |
| `Esc` (o `:noh`) | Quitar el resaltado de búsqueda |
| `:q!` / `:qa!` | Salir sin guardar |
| `fg` | (en la terminal) regresar a un Neovim suspendido con `Ctrl z` |
| `:Tutor` | Tutorial de 30 minutos |

---

## Cambiar tu perfil y actualizar

**Cambiar nombre, tema, fondo o second brain:**

```bash
bash ~/.config/nvim/instalar.sh --perfil
```

Luego reinicia Neovim con `ZR` y abre una terminal nueva (en Ghostty, `Ctrl Shift ,` recarga los colores).

**Traer las mejoras del repo:**

```bash
cd ~/.config/nvim && git pull
```

**Actualizar los plugins:** `:lua vim.pack.update()` dentro de Neovim; revisa los cambios y confírmalos con `:w`.

---

## Windows desde cero (WSL)

Todo se usa **dentro de Ubuntu en WSL2**. Windows solo pone la terminal, la fuente y Obsidian.

### 1. Requisitos

- Windows 11, o Windows 10 versión 22H2 o más nueva (`winver` para revisar).
- **Virtualización activada.** En el Administrador de tareas → Rendimiento → CPU debe decir *Virtualización: Habilitado*. Si dice *Deshabilitado*, actívala en el BIOS/UEFI (se llama *Intel VT-x*, *Intel Virtualization Technology* o *AMD SVM*).

### 2. Activa WSL e instala Ubuntu

En **PowerShell como administrador** (clic derecho en Inicio → *Terminal (Administrador)*):

```powershell
wsl --install --no-distribution
```

**Reinicia Windows.** Después, en PowerShell (ya no hace falta administrador):

```powershell
wsl --update
wsl --list --online             # ver las distros disponibles
wsl --install -d Ubuntu-26.04   # la LTS más nueva
wsl --set-default Ubuntu-26.04
```

Se abre Ubuntu y pide **crear un usuario y contraseña de Linux** (no tienen que ser los de Windows; la contraseña es la que pide `sudo`).

**Errores comunes:**

| Error | Qué hacer |
|---|---|
| `0x80370102` | La virtualización está apagada: actívala en el BIOS (paso 1) |
| `0x8007019e` o *WSL no está habilitado* | Falta el paso de administrador o el reinicio |
| `0x800701bc` | Kernel viejo: `wsl --update` y vuelve a intentar |
| Se queda en *Installing* | `wsl --shutdown` y repite el `wsl --install -d …` |

**Opcional: Ubuntu en el disco D:** (por defecto vive en C: y crece con el uso).

Instalarla directo en D: (en lugar del `wsl --install -d Ubuntu-26.04` de arriba):

```powershell
wsl --install -d Ubuntu-26.04 --location D:\WSL\Ubuntu-26.04
```

O moverla después, con todas las pestañas de Ubuntu cerradas:

```powershell
wsl --shutdown
wsl --manage Ubuntu-26.04 --move D:\WSL\Ubuntu-26.04
```

Tu usuario, tus archivos, el perfil Tlatolk y el second brain no cambian. Para ver dónde está y cuánto pesa cada distro:

```powershell
Get-ChildItem HKCU:\Software\Microsoft\Windows\CurrentVersion\Lxss |
  ForEach-Object { Get-ItemProperty $_.PSPath } |
  Select-Object DistributionName, BasePath
```

> No borres `docker-desktop` con `wsl --unregister`: es el motor de Docker Desktop.

### 3. Apps de Windows

En PowerShell (normal, **no** administrador):

```powershell
winget install DEVCOM.JetBrainsMonoNerdFont
winget install Obsidian.Obsidian
```

Windows Terminal ya viene en Windows 11; en Windows 10: `winget install Microsoft.WindowsTerminal`. Cierra y vuelve a abrir Windows Terminal para que vea la fuente nueva.

### 4. Dentro de Ubuntu: el instalador

```bash
curl -fsSL https://raw.githubusercontent.com/Nullbylatolk/tlatolk-nvim/main/instalar.sh | bash
```

En WSL, además de lo normal, el instalador:

- Quita las rutas de Windows del `PATH` de Ubuntu (para que no use el `node`/`npm` de Windows) y enlaza el portapapeles de Windows para Neovim.
- Crea en Windows Terminal un perfil **«Ubuntu-26.04 · Tlatolk»** con tu tema, la fuente y el margen (un *fragmento*: no toca tu `settings.json`). Elígelo en el `⌄` de las pestañas, o ponlo como predeterminado en Configuración → Inicio → *Perfil predeterminado*.
- Pone la bóveda del second brain en `C:\Users\<usuario>\second-brain` y la enlaza a `~/second-brain` (Obsidian de Windows no puede abrir carpetas de WSL).

### 5. Al terminar

En PowerShell, reinicia WSL para que aplique el cambio del `PATH`:

```powershell
wsl --shutdown
```

Abre de nuevo Ubuntu y revisa la hora (si sale en UTC, ajústala):

```bash
date
sudo timedatectl set-timezone America/Mexico_City   # cambia por tu zona
```

En Obsidian: **Abrir carpeta como bóveda** → `C:\Users\<usuario>\second-brain`.

**Importante en WSL:**

- Trabaja tus proyectos dentro de Linux (`~/workspace`), **no en `/mnt/c` o `/mnt/d`**: desde ahí todo es mucho más lento y git marca archivos como modificados. (La bóveda del second brain es la excepción, por Obsidian.)
- Si te falla el internet dentro de WSL, ve a [Solución de problemas](#solución-de-problemas).

---

## Solución de problemas

### WSL: el perfil «… · Tlatolk» no aparece en Windows Terminal

Pasa si antes **borraste** ese perfil (por ejemplo, al desinstalar la distro) y luego la volviste a instalar: Windows Terminal recuerda que lo borraste y no lo vuelve a crear, aunque el instalador sí escribió su archivo (`%LOCALAPPDATA%\Microsoft\Windows Terminal\Fragments\tlatolk\<distro>.json`).

1. Cierra **todas** las ventanas de Windows Terminal.
2. Desde otra app (por ejemplo *Windows PowerShell* del menú Inicio):
   ```powershell
   notepad "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\state.json"
   ```
3. En la lista `"generatedProfiles"` borra la línea del perfil. Para saber cuál es, dentro de Ubuntu:
   ```bash
   python3 -c 'import uuid,hashlib,os
def u5(ns,n):
  b=bytearray(hashlib.sha1(ns.bytes+n.encode("utf-16-le")).digest()[:16]); b[6]=b[6]&15|80; b[8]=b[8]&63|128; return uuid.UUID(bytes=bytes(b))
print(u5(u5(uuid.UUID("f65ddb7e-706b-4499-8a50-40313caf510a"),"tlatolk"), os.environ["WSL_DISTRO_NAME"]+" · Tlatolk"))'
   ```
4. Guarda y abre Windows Terminal.

### `module 'snacks' not found` (u otro plugin) al primer arranque

El plugin no terminó de descargarse. Sal con `:qa!` y vuelve a abrir. Si sigue:

```bash
rm -rf ~/.local/share/nvim/site/pack/core/opt/snacks.nvim
nvim
```

### `W325: Ignoring swapfile from Nvim process ...`

Hay otro Neovim abierto con el mismo archivo (a veces suspendido con `Ctrl z`). En la terminal usa `jobs` y `fg` para regresar a él, o ciérralo en la otra pestaña.

### WSL: `Temporary failure resolving ...` (sin DNS)

Prueba primero `wsl --shutdown` en PowerShell. Si no se arregla, fija los DNS:

```bash
sudo tee /etc/wsl.conf > /dev/null <<'EOF'
[boot]
systemd=true

[user]
default=TU_USUARIO

[network]
generateResolvConf=false
EOF

sudo chattr -i /etc/resolv.conf 2>/dev/null
sudo rm -f /etc/resolv.conf
echo -e "nameserver 1.1.1.1\nnameserver 8.8.8.8" | sudo tee /etc/resolv.conf
sudo chattr +i /etc/resolv.conf
```

Cambia `TU_USUARIO`, luego `wsl --shutdown` y comprueba con `getent hosts github.com`.

> Si usas una VPN de trabajo con DNS propios, esto puede impedir llegar a sitios internos de la VPN.

### WSL: descargas que se quedan en `0% [Working]`, `Connection reset` o `HTTP/2 stream ... INTERNAL_ERROR`

Suele ser IPv6 o la conexión inestable. Fuerza IPv4 y HTTP/1.1:

```bash
echo 'Acquire::ForceIPv4 "true";' | sudo tee /etc/apt/apt.conf.d/99force-ipv4
printf -- "--ipv4\n--http1.1\n" >> ~/.curlrc
```

Si sigue fallando, baja el MTU (se pierde al reiniciar WSL):

```bash
sudo ip link set dev eth0 mtu 1400
```

### Git marca muchos archivos como modificados sin cambios reales

Pasa al abrir desde WSL un proyecto que vive en Windows (`/mnt/c`, `/mnt/d`): git ve cambios de permisos o saltos de línea (`^M`).

```bash
git config core.fileMode false
git config --global core.autocrlf input
```

La solución de fondo es clonar el proyecto dentro de Linux (`~/proyectos/...`).

### Rutas de Windows en la terminal de Linux

`D:\workspace\proyecto` se escribe `/mnt/d/workspace/proyecto`. Nombres con espacios o paréntesis van entre comillas: `cp "/mnt/c/Users/tu/Downloads/init (1).lua" ~/.config/nvim/init.lua`. Usa `Tab` para autocompletar rutas.

### WSL: `/mnt/c/.../corepack: /bin/sh^M: bad interpreter`

Ubuntu está encontrando el `corepack` (o `node`/`npm`) **de Windows**, porque WSL agrega las rutas de Windows al `PATH`. Desde Node 25 corepack ya no viene incluido, así que se cae al de Windows. Instálalo en Linux:

```bash
npm install -g corepack
hash -r
corepack enable pnpm
```

Para que no vuelva a pasar con otros comandos, quita las rutas de Windows y reinicia WSL (`wsl --shutdown` en PowerShell):

```bash
printf '\n[interop]\nappendWindowsPath=false\n' | sudo tee -a /etc/wsl.conf
```

### `tree-sitter --version` no funciona después de instalarlo

npm 11+ no corre los scripts de instalación sin permiso (`install-scripts ... not yet covered by allowScripts`). Reinstala permitiéndolo:

```bash
npm install -g --allow-scripts=tree-sitter-cli tree-sitter-cli
```

### `corepack enable` → `EACCES: permission denied`

Estás usando el Node del sistema. Usa `sudo corepack enable`, o instala Node con nvm.

### No aparecen errores en archivos `.js`

Es normal: agrega `// @ts-check` al inicio del archivo o un `jsconfig.json` con `"checkJs": true`.

### El formateo no se aplica al guardar

Es a propósito si el proyecto no tiene `biome.json` ni config de Prettier (`.prettierrc`, `prettier.config.*` o `"prettier"` en `package.json`): así no se reacomoda código de proyectos que no usan formateador. Para formatear igual, usa `Espacio c f`.


Abre `:ConformInfo`. Si no encuentra `prettierd`, revisa `:Mason`. Si el proyecto tiene su propio prettier, necesita `node_modules` instalado (`pnpm install`).


---

Hecho con cariño por [tlatolk](https://github.com/Nullbylatolk). Licencia MIT.
