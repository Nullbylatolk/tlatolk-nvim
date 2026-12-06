-- ~/.config/nvim/init.lua · tlatolk-nvim
-- Neovim 0.12+ con el gestor integrado vim.pack (sin LazyVim, sin lazy.nvim).
-- Tu nombre, tema y second brain viven en perfil.lua (lo crea instalar.sh).

-- ── Opciones básicas ─────────────────────────────────────────
vim.g.mapleader = " "            -- tecla líder = espacio
vim.opt.number = true            -- números de línea
vim.opt.relativenumber = true    -- números relativos (para saltar con 5j, 10k…)
vim.opt.mouse = "a"
vim.opt.clipboard = "unnamedplus" -- usar el portapapeles del sistema
vim.opt.expandtab = true          -- espacios en vez de tabs
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.termguicolors = true
vim.opt.signcolumn = "yes"
vim.opt.undofile = true           -- deshacer persistente entre sesiones
vim.opt.timeoutlen = 400          -- espera la 2ª tecla de un atajo 0.4 s (antes 1 s)
vim.opt.scrolloff = 8             -- deja 8 líneas de aire arriba y abajo del cursor
vim.opt.sidescrolloff = 8
vim.opt.linebreak = true          -- si una línea larga se parte, que sea entre palabras
vim.opt.breakindent = true        -- y que la parte de abajo respete la sangría
vim.opt.splitright = true         -- las divisiones nuevas se abren a la derecha…
vim.opt.splitbelow = true         -- …y abajo
vim.opt.cmdheight = 0             -- sin la línea vacía de abajo: los comandos salen en una card flotante
vim.opt.pumheight = 12            -- máximo 12 sugerencias a la vez
vim.opt.updatetime = 250          -- resaltar referencias y guardar más rápido
vim.opt.sessionoptions = { "buffers", "curdir", "tabpages", "winsize", "help", "globals", "skiprtp", "folds" }

-- Resaltar un momento lo que copias (y)
vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function() vim.hl.on_yank({ higroup = "IncSearch", timeout = 180 }) end,
})

-- ── Plugins (gestor integrado vim.pack) ──────────────────────
vim.pack.add({
  "https://github.com/craftzdog/solarized-osaka.nvim", -- tema
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" }, -- resaltado de sintaxis
  "https://github.com/neovim/nvim-lspconfig",           -- configs de LSP
  "https://github.com/mason-org/mason.nvim",            -- instala servidores LSP
  "https://github.com/folke/snacks.nvim",               -- buscador de archivos, etc.
  "https://github.com/lewis6991/gitsigns.nvim",         -- cambios de git en el margen
  "https://github.com/nvim-mini/mini.icons",            -- íconos por tipo de archivo
  "https://github.com/nvim-lualine/lualine.nvim",       -- barra de estado
  "https://github.com/esmuellert/codediff.nvim",        -- vista de cambios de git (como en el video)
  "https://github.com/stevearc/conform.nvim",           -- formateo al guardar (prettier, stylua)
  -- Autocompletado
  { src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1.*") }, -- menú de sugerencias
  "https://github.com/rafamadriz/friendly-snippets",     -- snippets listos (Angular, TS, HTML…)
  "https://github.com/b0o/SchemaStore.nvim",             -- esquemas para package.json, tsconfig, k8s…
  -- Edición
  "https://github.com/nvim-mini/mini.pairs",             -- cierra (), {}, "" solos
  "https://github.com/nvim-mini/mini.surround",          -- rodear / cambiar comillas y etiquetas
  "https://github.com/nvim-mini/mini.hipatterns",        -- pinta los #colores y los TODO/FIXME
  "https://github.com/folke/ts-comments.nvim",           -- gc comenta bien en plantillas de Angular/TSX
  "https://github.com/MagicDuck/grug-far.nvim",          -- buscar y reemplazar en todo el proyecto
  -- Navegación
  "https://github.com/folke/which-key.nvim",             -- menú de atajos al presionar Espacio
  "https://github.com/folke/flash.nvim",                 -- saltar a cualquier parte con s + 2 letras
  "https://github.com/folke/persistence.nvim",           -- sesiones: reabre las pestañas que tenías
  "https://github.com/Bekaboo/dropbar.nvim",             -- ruta src › app › app.ts › App arriba del archivo
  -- Interfaz
  "https://github.com/MunifTanjim/nui.nvim",             -- (lo necesita noice)
  "https://github.com/folke/noice.nvim",                 -- línea de comandos en una card flotante
})

-- ── Perfil y tema ────────────────────────────────────────────
-- perfil.lua (lo genera instalar.sh, no se sube al repo):
--   return { nombre = "TU NOMBRE", tema = "cyan", fondo = "lluvia", logo = { ... }, second_brain = "~/second-brain" }
-- Los temas están en temas.json: cyan, violeta, verde, ambar, rosa, bosque, carmesi.
local CONFIG = vim.fn.stdpath("config")
local ok_perfil, perfil = pcall(dofile, CONFIG .. "/perfil.lua")
if not ok_perfil or type(perfil) ~= "table" then perfil = {} end

local temas = {}
pcall(function() temas = vim.json.decode(table.concat(vim.fn.readfile(CONFIG .. "/temas.json"), "\n")) end)
local c = vim.tbl_extend("force",
  temas.base or {}, temas.cyan or {}, temas[perfil.tema or "cyan"] or {})

-- Íconos de Nerd Font (por número, para que no se pierdan al copiar el archivo)
local function nf(n) return vim.fn.nr2char(n) end
local I = {
  error = nf(0xF057), warn = nf(0xF071), info = nf(0xF05A), hint = nf(0xF0EB),
  add = nf(0xF0FE), mod = nf(0xF14B), del = nf(0xF146), lsp = nf(0xF013),
  inc_der = nf(0xE0B8), inc_izq = nf(0xE0BA), -- lados inclinados, los mismos de las pestañas
}

-- Colores de la terminal integrada (Claude, Ctrl+t, lazygit) con la misma paleta
for i, color in ipairs({ c.bg_alt, c.red, c.green, c.contraste, c.blue, c.indigo, c.acento, c.fg,
  c.muted, "#fca5a5", "#86efac", "#fcd34d", "#7dd3fc", "#a5b4fc", c.acento3, "#ffffff" }) do
  vim.g["terminal_color_" .. (i - 1)] = color
end

vim.opt.cursorline = true
vim.opt.fillchars = { vert = "│", eob = " " } -- separador delgado, sin "~" al final
vim.o.winborder = "rounded"                  -- bordes delgados con esquinas redondeadas

-- Se aplica cada vez que se carga el tema, encima de solarized-osaka
vim.api.nvim_create_autocmd("ColorScheme", {
  callback = function()
    local hl = function(group, opts) vim.api.nvim_set_hl(0, group, opts) end
    -- Editor
    hl("Normal",       { fg = c.fg, bg = c.bg })
    hl("NormalNC",     { fg = c.fg, bg = c.bg_dim }) -- la ventana sin foco se ve más oscura
    hl("NormalFloat",  { fg = c.fg, bg = c.bg_alt })
    hl("FloatBorder",  { fg = c.acento, bg = c.bg_alt })
    hl("FloatTitle",   { fg = c.bg, bg = c.acento, bold = true })
    hl("WinSeparator", { fg = c.acento })           -- línea neón entre ventanas
    hl("CursorLine",   { bg = c.bg_alt })
    hl("CursorLineNr", { fg = c.acento, bold = true })
    hl("LineNr",       { fg = c.muted })
    hl("Visual",       { bg = c.bg_sel })
    hl("Search",       { fg = c.bg, bg = c.acento2 })
    hl("IncSearch",    { fg = c.bg, bg = c.acento })
    hl("Pmenu",        { fg = c.fg, bg = c.bg_alt })
    hl("PmenuSel",     { fg = c.bg, bg = c.acento2, bold = true })
    hl("PmenuThumb",   { bg = c.acento })
    hl("MatchParen",   { fg = c.acento, bg = c.bg_sel, bold = true }) -- la llave pareja (antes en rojo)
    hl("WinBar",       { fg = c.muted, bg = c.bg })
    hl("WinBarNC",     { fg = c.muted, bg = c.bg_dim })
    hl("LspInlayHint", { fg = c.muted, italic = true })              -- tipos en gris dentro del código
    hl("LspReferenceText",  { bg = c.bg_sel })                       -- otras apariciones de la palabra
    hl("LspReferenceRead",  { bg = c.bg_sel })
    hl("LspReferenceWrite", { bg = c.bg_sel, underline = true, sp = c.acento })

    -- Código: todo con la paleta, un solo tono cálido (amber) para los textos
    local codigo = {
      keyword  = { fg = c.indigo, italic = true },
      string   = { fg = c.contraste },
      func     = { fg = c.acento },
      type     = { fg = c.acento3 },
      prop     = { fg = c.blue },
      const    = { fg = c.acento2 },
      deco     = { fg = c.acento2, bold = true },
      punct    = { fg = c.punct },
      variable = { fg = c.fg },
      param    = { fg = c.fg, italic = true },
      comment  = { fg = c.comment, italic = true },
    }
    local grupos = {
      keyword = { "Keyword", "Statement", "Include", "Conditional", "Repeat", "Exception", "StorageClass",
        "@keyword", "@keyword.import", "@keyword.export", "@keyword.return", "@keyword.function",
        "@keyword.type", "@keyword.modifier", "@keyword.conditional", "@keyword.repeat",
        "@keyword.exception", "@keyword.operator", "@keyword.coroutine", "@keyword.directive",
        "@keyword.storage", "@lsp.type.keyword", "@lsp.type.modifier" },
      string  = { "String", "@string", "@string.special", "@string.special.url", "@string.special.path",
        "@string.regexp", "@string.escape", "@character", "@lsp.type.string" },
      func    = { "Function", "@function", "@function.call", "@function.method", "@function.method.call",
        "@function.builtin", "@constructor", "@lsp.type.function", "@lsp.type.method",
        "@lsp.typemod.function.defaultLibrary" },
      type    = { "Type", "@type", "@type.builtin", "@type.definition", "@module", "@lsp.type.class",
        "@lsp.type.interface", "@lsp.type.type", "@lsp.type.enum", "@lsp.type.namespace",
        "@lsp.type.typeParameter", "@lsp.typemod.variable.defaultLibrary" },
      prop    = { "@property", "@variable.member", "@field", "@lsp.type.property", "@lsp.type.enumMember",
        "@tag.attribute" },
      const   = { "Constant", "Number", "Boolean", "Float", "@constant", "@constant.builtin", "@number",
        "@number.float", "@boolean", "@lsp.typemod.variable.readonly" },
      deco    = { "@attribute", "@lsp.type.decorator", "PreProc" },
      punct   = { "Delimiter", "Operator", "@operator", "@punctuation", "@punctuation.bracket",
        "@punctuation.delimiter", "@punctuation.special", "@tag.delimiter" },
      variable = { "Identifier", "@variable", "@lsp.type.variable" },
      param   = { "@variable.parameter", "@lsp.type.parameter" },
      comment = { "Comment", "@comment", "@lsp.type.comment" },
    }
    for tipo, lista in pairs(grupos) do
      for _, g in ipairs(lista) do hl(g, codigo[tipo]) end
    end
    hl("@tag",         { fg = c.acento })          -- etiquetas HTML <div>
    hl("@tag.builtin", { fg = c.acento })
    hl("@variable.builtin", { fg = c.indigo })   -- this, super

    -- Errores y advertencias
    hl("DiagnosticError", { fg = c.red })
    hl("DiagnosticWarn",  { fg = c.contraste })
    hl("DiagnosticInfo",  { fg = c.blue })
    hl("DiagnosticHint",  { fg = c.acento3 })
    hl("DiagnosticVirtualTextError", { fg = c.red, bg = c.bg_alt })
    hl("DiagnosticVirtualTextWarn",  { fg = c.contraste, bg = c.bg_alt })
    hl("DiagnosticVirtualTextInfo",  { fg = c.blue, bg = c.bg_alt })
    hl("DiagnosticVirtualTextHint",  { fg = c.acento3, bg = c.bg_alt })

    -- Git en el margen
    hl("GitSignsAdd",    { fg = c.green })
    hl("GitSignsChange", { fg = c.blue })
    hl("GitSignsDelete", { fg = c.red })

    -- Autocompletado (blink)
    hl("BlinkCmpMenu",            { fg = c.fg, bg = c.bg_alt })
    hl("BlinkCmpMenuBorder",      { fg = c.acento, bg = c.bg_alt })
    hl("BlinkCmpMenuSelection",   { bg = c.bg_sel, bold = true })
    hl("BlinkCmpLabelMatch",      { fg = c.acento, bold = true })
    hl("BlinkCmpDoc",             { fg = c.fg, bg = c.bg_alt })
    hl("BlinkCmpDocBorder",       { fg = c.acento2, bg = c.bg_alt })
    hl("BlinkCmpSignatureHelp",   { fg = c.fg, bg = c.bg_alt })
    hl("BlinkCmpSignatureHelpBorder", { fg = c.acento2, bg = c.bg_alt })
    hl("BlinkCmpGhostText",       { fg = c.muted, italic = true })
    hl("BlinkCmpKind",            { fg = c.acento2 })

    -- Guías de sangría, avisos, which-key, flash, noice
    hl("SnacksIndent",        { fg = c.bg_sel })            -- guías tenues
    hl("SnacksIndentScope",   { fg = c.acento })               -- la del bloque donde estás
    hl("SnacksNotifierBorderInfo",  { fg = c.acento })
    hl("SnacksNotifierTitleInfo",   { fg = c.acento, bold = true })
    hl("SnacksNotifierIconInfo",    { fg = c.acento })
    hl("SnacksNotifierBorderWarn",  { fg = c.contraste })
    hl("SnacksNotifierBorderError", { fg = c.red })
    hl("WhichKey",          { fg = c.acento3 })
    hl("WhichKeyGroup",     { fg = c.acento })
    hl("WhichKeyDesc",      { fg = c.fg })
    hl("WhichKeySeparator", { fg = c.muted })
    hl("WhichKeyBorder",    { fg = c.acento, bg = c.bg_alt })
    hl("WhichKeyNormal",    { bg = c.bg_alt })
    hl("WhichKeyTitle",     { fg = c.bg, bg = c.acento, bold = true })
    hl("FlashLabel",        { fg = c.bg, bg = c.contraste, bold = true }) -- letra para saltar
    hl("FlashMatch",        { fg = c.acento, bg = c.bg_sel })
    hl("FlashCurrent",      { fg = c.bg, bg = c.acento })
    hl("FlashBackdrop",     { fg = c.muted })
    hl("NoiceCmdlinePopupBorder",       { fg = c.acento })
    hl("NoiceCmdlinePopupTitle",        { fg = c.bg, bg = c.acento, bold = true })
    hl("NoiceCmdlineIcon",              { fg = c.acento })
    hl("NoiceCmdlinePopupBorderSearch", { fg = c.contraste })
    hl("NoiceCmdlineIconSearch",        { fg = c.contraste })
    -- TODO / FIXME / colores en el código (mini.hipatterns)
    hl("MiniHipatternsTodo",  { fg = c.bg, bg = c.acento, bold = true })
    hl("MiniHipatternsFixme", { fg = c.bg, bg = c.red, bold = true })
    hl("MiniHipatternsHack",  { fg = c.bg, bg = c.contraste, bold = true })
    hl("MiniHipatternsNote",  { fg = c.bg, bg = c.acento2, bold = true })
    -- Ruta de arriba (dropbar)
    hl("DropBarIconUISeparator", { fg = c.muted })
    hl("DropBarMenuHoverEntry",  { bg = c.bg_sel })
    -- Árbol de archivos y buscador (snacks)
    hl("SnacksPickerBorder",         { fg = c.acento })
    hl("SnacksPickerTitle",          { fg = c.bg, bg = c.acento, bold = true })
    hl("SnacksPickerTree",           { fg = c.acento2 })      -- líneas del árbol
    hl("SnacksPickerDirectory",      { fg = c.acento })      -- sin negrita: se ve más delgado
    hl("SnacksPickerDir",            { fg = c.muted })
    hl("SnacksPickerFile",           { fg = c.fg })
    hl("SnacksPickerListCursorLine", { bg = c.bg_sel })
    hl("SnacksPickerMatch",          { fg = c.acento, bold = true })
    hl("SnacksPickerPrompt",         { fg = c.acento })
    -- Estado de git en el árbol: modificado ámbar, nuevo verde, borrado rojo
    hl("SnacksPickerGitStatusModified",  { fg = c.contraste })
    hl("SnacksPickerGitStatusAdded",     { fg = c.green })
    hl("SnacksPickerGitStatusUntracked", { fg = c.green })
    hl("SnacksPickerGitStatusDeleted",   { fg = c.red })
    hl("SnacksPickerGitStatusRenamed",   { fg = c.blue })
    hl("SnacksPickerGitStatusStaged",    { fg = c.acento2 })
    hl("SnacksPickerGitStatusIgnored",   { fg = c.muted })
    -- Pantalla de inicio
    hl("InicioLogo",   { fg = c.acento })
    hl("InicioTecla",  { fg = c.acento3 })
    hl("InicioBorde",  { fg = c.acento })
    hl("InicioTitulo", { fg = c.acento })
    hl("InicioSeccion", { fg = c.acento2, italic = true })
    hl("InicioTexto",  { fg = c.fg })
    hl("LluviaCabeza", { fg = c.acento })
    hl("LluviaCola",   { fg = c.acento2 })
    hl("LluviaFin",    { fg = c.muted })
    -- Fondos del inicio (montañas, ciudad, zen)
    hl("FondoBrillo",  { fg = c.acento })
    hl("FondoMedio",   { fg = c.acento2 })
    hl("FondoTenue",   { fg = c.muted })
    hl("FondoTexto",   { fg = c.fg })
    hl("FondoCalido",  { fg = c.contraste })
    hl("FondoSombra",  { fg = c.bg_sel })
    hl("FondoCalidoSombra", { fg = c.contraste, bg = c.bg_sel })
    hl("FondoTenueSombra",  { fg = c.muted, bg = c.bg_sel })
    hl("FondoPiedra",  { fg = c.punct })
    hl("FondoAlerta",  { fg = c.red })
    hl("InicioPie",    { fg = c.muted, italic = true })
  end,
})

require("solarized-osaka").setup({ transparent = false })
vim.cmd.colorscheme("solarized-osaka")

-- Íconos (necesita una Nerd Font en la terminal)
require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons() -- para que lualine y otros plugins usen estos íconos

require("mason").setup()

-- Herramientas que Mason instala solo si faltan (LSPs y formateadores)
local herramientas = {
  "lua-language-server",
  "vtsls",                       -- JavaScript / TypeScript
  "tailwindcss-language-server", -- clases de Tailwind
  "eslint-lsp",                  -- reglas de ESLint del proyecto
  "css-lsp",                     -- CSS / SCSS
  "angular-language-server",     -- plantillas de Angular (@if, @for, inputs de componentes)
  "html-lsp",                    -- HTML
  "emmet-language-server",       -- div.card>ul>li*3 + Enter
  "json-lsp",                    -- JSON con esquemas (package.json, tsconfig, angular.json)
  "yaml-language-server",        -- YAML con esquemas (k8s, docker compose, GitHub Actions)
  "dockerfile-language-server",  -- Dockerfile / Containerfile
  "prettierd",                   -- formateador para JS/TS/CSS/JSON/Markdown
  "stylua",                      -- formateador para Lua
}
local ok_registro, registro = pcall(require, "mason-registry")
if ok_registro then
  registro.refresh(function()
    for _, nombre in ipairs(herramientas) do
      local ok, paquete = pcall(registro.get_package, nombre)
      if ok and not paquete:is_installed() then paquete:install() end
    end
  end)
end

-- ── Treesitter: resaltado preciso por lenguaje ───────────────
local lenguajes = { "tsx", "typescript", "javascript", "css", "scss", "json", "html", "angular",
  "lua", "markdown", "markdown_inline", "bash", "yaml", "dockerfile", "java", "jsdoc",
  "regex", "vim", "vimdoc", "gitcommit", "diff", "sql", "xml", "toml" }
-- Las plantillas de Angular (filetype htmlangular) usan el parser "angular"
vim.treesitter.language.register("angular", "htmlangular")
-- Containerfile es un Dockerfile con otro nombre
vim.filetype.add({ filename = { Containerfile = "dockerfile" }, pattern = { ["Containerfile%..*"] = "dockerfile" } })
local ok_ts, ts = pcall(require, "nvim-treesitter")
if ok_ts and ts.install then
  -- Solo los lenguajes que falten; si ya están todos, no hace nada al arrancar
  local instalados = {}
  for _, l in ipairs(ts.get_installed and ts.get_installed() or {}) do instalados[l] = true end
  local faltan = vim.tbl_filter(function(l) return not instalados[l] end, lenguajes)
  if #faltan > 0 then
    vim.notify("Treesitter: instalando " .. #faltan .. " lenguajes. Deja Neovim abierto hasta que termine.")
    ts.install(faltan, { summary = true }) -- necesita el comando tree-sitter y un compilador de C
  end
end
vim.api.nvim_create_autocmd("FileType", {
  callback = function(ev)
    if pcall(vim.treesitter.start, ev.buf) then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

-- ── Formateo al guardar ──────────────────────────────────────
-- Solo formatea si el PROYECTO lo pide: usa Biome si tiene biome.json, Prettier si
-- tiene su config (.prettierrc, prettier en package.json…). Si no tiene ninguno,
-- no toca el archivo (así no se reacomoda código ajeno al guardar).
local web = { "biome", "prettierd", "prettier", stop_after_first = true }
local tipos_web = {
  "javascript", "javascriptreact", "typescript", "typescriptreact", "css", "scss",
  "json", "jsonc", "html", "htmlangular", "markdown", "yaml",
}
local por_tipo = { lua = { "stylua" } }
for _, ft in ipairs(tipos_web) do por_tipo[ft] = web end
local es_web = {}
for _, ft in ipairs(tipos_web) do es_web[ft] = true end

require("conform").setup({
  formatters_by_ft = por_tipo,
  formatters = {
    biome     = { require_cwd = true },  -- solo con biome.json / biome.jsonc
    prettierd = { require_cwd = true },  -- solo con config de Prettier
    prettier  = { require_cwd = true },
  },
  format_on_save = function(buf)
    -- En archivos web nunca formatea el LSP por su cuenta (vtsls también reacomoda)
    return { timeout_ms = 1000, lsp_format = es_web[vim.bo[buf].filetype] and "never" or "fallback" }
  end,
})
require("gitsigns").setup({
  on_attach = function(buf)
    local gs = require("gitsigns")
    local function m(lhs, rhs, desc) vim.keymap.set("n", lhs, rhs, { buffer = buf, desc = desc }) end
    m("]h", function() gs.nav_hunk("next") end, "Siguiente cambio de git")
    m("[h", function() gs.nav_hunk("prev") end, "Cambio de git anterior")
    m("<leader>gp", gs.preview_hunk_inline, "Ver el cambio de esta parte")
    m("<leader>gr", gs.reset_hunk, "Deshacer el cambio de esta parte")
    m("<leader>gs", gs.stage_hunk, "Preparar esta parte (stage)")
    m("<leader>gb", function() gs.blame_line({ full = true }) end, "Quién cambió esta línea")
  end,
})
require("snacks").setup({
  explorer = { enabled = true },  -- árbol de carpetas
  indent = {                      -- guías de sangría; la del bloque actual en cyan
    enabled = true,
    animate = { duration = { step = 15, total = 250 } },
  },
  scroll = { enabled = true },    -- Ctrl+d / Ctrl+u se deslizan en vez de saltar
  words = { enabled = true },     -- resalta las otras apariciones de la palabra bajo el cursor
  notifier = { enabled = true, style = "compact", timeout = 2500 }, -- avisos en card en la esquina
  lazygit = { enabled = true },
  picker = {
    enabled = true,
    sources = {
      explorer = {
        title = "Archivos",
        hidden = true,                              -- mostrar archivos que empiezan con punto
        ignored = true,                             -- y los que ignora git (.env.local), en gris
        exclude = { "node_modules", ".git", ".next", ".turbo", "dist", ".angular" }, -- menos estos
        layout = { layout = { position = "right", border = "rounded" } }, -- árbol a la derecha, dentro de una card
      },
    },
  },
})

-- Barra de estado: mismos lados inclinados que las pestañas de arriba
local function lsp_activos()
  local nombres = {}
  for _, cl in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do table.insert(nombres, cl.name) end
  return #nombres > 0 and (I.lsp .. " " .. table.concat(nombres, " · ")) or ""
end

require("lualine").setup({
  options = {
    theme = {                     -- barra con la paleta cyan/teal
      normal   = { a = { fg = c.bg, bg = c.acento, gui = "bold" }, b = { fg = c.acento, bg = c.bg_sel }, c = { fg = c.fg, bg = c.bg_alt } },
      insert   = { a = { fg = c.bg, bg = c.acento2, gui = "bold" } },
      visual   = { a = { fg = c.bg, bg = c.blue, gui = "bold" } },
      command  = { a = { fg = c.bg, bg = c.acento3, gui = "bold" } },
      inactive = { c = { fg = c.muted, bg = c.bg } },
    },
    globalstatus = true,          -- una sola barra abajo, aunque dividas la pantalla
    section_separators = { left = I.inc_der, right = I.inc_izq },
    component_separators = { left = "", right = "" },
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = {
      "branch",
      {
        "diff",                   -- líneas agregadas / cambiadas / borradas (de gitsigns)
        source = function()
          local g = vim.b.gitsigns_status_dict
          if g then return { added = g.added, modified = g.changed, removed = g.removed } end
        end,
        symbols = { added = I.add .. " ", modified = I.mod .. " ", removed = I.del .. " " },
        diff_color = { added = { fg = c.green }, modified = { fg = c.blue }, removed = { fg = c.red } },
      },
    },
    lualine_c = {
      {
        "diagnostics",            -- cuántos errores y advertencias hay en el archivo
        symbols = { error = I.error .. " ", warn = I.warn .. " ", info = I.info .. " ", hint = I.hint .. " " },
        diagnostics_color = { error = { fg = c.red }, warn = { fg = c.contraste }, info = { fg = c.blue }, hint = { fg = c.acento3 } },
      },
      { "filename", path = 1, symbols = { modified = " ●", readonly = " [solo lectura]", unnamed = "[Sin nombre]" } },
    },
    lualine_x = {
      {                           -- "recording @q" cuando grabas una macro (ya no hay línea de abajo)
        function() return require("noice").api.status.mode.get() end,
        cond = function() return package.loaded["noice"] and require("noice").api.status.mode.has() end,
        color = { fg = c.contraste },
      },
      { lsp_activos, color = { fg = c.muted } },
      "filetype",
    },
    lualine_y = { "progress" },
    lualine_z = { "location" },
  },
})
vim.opt.showmode = false          -- lualine ya muestra el modo (NORMAL/INSERT)

-- ── Edición ──────────────────────────────────────────────────
require("mini.pairs").setup()     -- al escribir ( pone ), igual con { [ " ' `
require("mini.surround").setup({  -- con prefijo gs para no chocar con flash (s)
  mappings = {
    add = "gsa",            -- gsaiw" → rodea la palabra con comillas
    delete = "gsd",         -- gsd"   → quita las comillas
    replace = "gsr",        -- gsr"'  → cambia " por '
    find = "gsf", find_left = "gsF", highlight = "gsh", update_n_lines = "gsn",
  },
})
require("ts-comments").setup()    -- gc / gcc comentan bien también dentro de plantillas
require("grug-far").setup({ headerMaxWidth = 80 })

local hipatterns = require("mini.hipatterns")
hipatterns.setup({
  highlighters = {
    fixme = { pattern = "%f[%w]()FIXME()%f[%W]", group = "MiniHipatternsFixme" },
    hack  = { pattern = "%f[%w]()HACK()%f[%W]",  group = "MiniHipatternsHack" },
    todo  = { pattern = "%f[%w]()TODO()%f[%W]",  group = "MiniHipatternsTodo" },
    note  = { pattern = "%f[%w]()NOTE()%f[%W]",  group = "MiniHipatternsNote" },
    hex_color = hipatterns.gen_highlighter.hex_color(), -- #00e5ff se pinta de ese color
  },
})

-- ── Navegación ───────────────────────────────────────────────
require("flash").setup()
require("persistence").setup()    -- guarda la sesión de cada carpeta al salir
-- No guardar el árbol de carpetas dentro de la sesión (se restauraría vacío)
vim.api.nvim_create_autocmd("User", {
  pattern = "PersistenceSavePre",
  callback = function()
    for _, p in ipairs(Snacks.picker.get({ source = "explorer" })) do p:close() end
  end,
})

require("dropbar").setup()        -- ruta y símbolo actual arriba del archivo

require("which-key").setup({
  preset = "helix",               -- card vertical abajo a la derecha
  delay = 300,
  disable = { ft = { "inicio" } }, -- el inicio lee Espacio a su manera (para no congelar la lluvia)
  spec = {
    { "<leader>f", group = "Buscar" },
    { "<leader>g", group = "Git" },
    { "<leader>c", group = "Código" },
    { "<leader>s", group = "Sesión" },
    { "<leader>u", group = "Interfaz" },
    { "<leader>n", group = "Second brain" },
    { "gs", group = "Rodear (comillas, etiquetas)" },
    { "gr", group = "LSP" },
    { "[", group = "Anterior" },
    { "]", group = "Siguiente" },
  },
})

-- ── Línea de comandos y mensajes en cards flotantes ──────────
require("noice").setup({
  cmdline = {
    view = "cmdline_popup",
    format = {
      cmdline     = { title = " Comando " },
      search_down = { title = " Buscar " },
      search_up   = { title = " Buscar " },
      filter      = { title = " Terminal " },
      lua         = { title = " Lua " },
      help        = { title = " Ayuda " },
    },
  },
  lsp = {
    progress = { enabled = false },  -- sin avisos de "cargando LSP"
    hover = { enabled = false },     -- K usa la ventana nativa (ya tiene borde redondeado)
    signature = { enabled = false }, -- la firma la muestra blink
  },
  routes = {
    -- Treesitter: los errores sí se muestran; el resto ("Downloading…", "Installing parser",
    -- "Language installed", uno por lenguaje) se oculta. Al terminar sale un resumen.
    {
      filter = { any = {
        { event = "msg_show", find = "treesitter/install.*[Ee]rr" },
        { event = "notify", find = "treesitter/install.*[Ee]rr" },
        { event = "msg_show", find = "treesitter/install.*%d+/%d+" },  -- el resumen (24/24)
        { event = "notify", find = "treesitter/install.*%d+/%d+" },
      } },
      view = "notify",
    },
    {
      filter = { any = {
        { event = "msg_show", find = "treesitter/install" },
        { event = "notify", find = "treesitter/install" },
      } },
      opts = { skip = true },
    },
  },
  presets = {
    command_palette = true,          -- comando y sugerencias juntos, arriba al centro
    long_message_to_split = true,    -- mensajes largos en una división, no en la línea de abajo
  },
})

-- ── Pestañas arriba (como las de una carpeta) ────────────────
-- Cada archivo abierto es una pestaña de carpeta (lados inclinados):
-- la activa se pinta en cyan, las demás en un tono apagado.
local function colores_pestanas()
  local hl = function(group, opts) vim.api.nvim_set_hl(0, group, opts) end
  -- Línea base cyan (subrayado) bajo toda la barra; la pestaña activa no la lleva,
  -- así queda "abierta" hacia el archivo, como la pestaña de una carpeta.
  local base = { underline = true, sp = c.acento }
  hl("TabLineFill",      vim.tbl_extend("force", { bg = c.bg }, base))
  hl("PestanaActiva",    { fg = c.bg, bg = c.acento, bold = true })
  hl("PestanaActivaBor", { fg = c.acento, bg = c.bg })
  hl("PestanaInact",     vim.tbl_extend("force", { fg = c.muted, bg = c.bg_alt }, base))
  hl("PestanaInactBor",  vim.tbl_extend("force", { fg = c.bg_alt, bg = c.bg }, base))
  hl("PestanaMod",       vim.tbl_extend("force", { fg = c.acento3, bg = c.bg_alt }, base))
end
colores_pestanas()

local iconos_hl = {} -- grupos "ícono con su color sobre el fondo de la pestaña"
vim.api.nvim_create_autocmd("ColorScheme", {
  callback = function() iconos_hl = {}; colores_pestanas() end,
})

local function hl_icono(grupo)
  if not iconos_hl[grupo] then
    local fg = vim.api.nvim_get_hl(0, { name = grupo, link = false }).fg
    local nombre = "PestanaIco_" .. grupo
    vim.api.nvim_set_hl(0, nombre, { fg = fg or c.fg, bg = c.bg_alt })
    iconos_hl[grupo] = nombre
  end
  return iconos_hl[grupo]
end

local function nombre_pestana(buf)
  local ruta = vim.api.nvim_buf_get_name(buf)
  if vim.bo[buf].buftype == "terminal" then
    local cmd = ruta:match("term://.-//%d+:(.*)$") or "terminal"
    return "", "MiniIconsGrey", cmd:match("^%S+") or cmd
  end
  local nombre = ruta ~= "" and vim.fn.fnamemodify(ruta, ":t") or "[Sin nombre]"
  local icono, grupo = MiniIcons.get("file", nombre)
  return icono, grupo, nombre
end

function _G.PestanaClic(buf, _, boton)
  if boton == "m" then Snacks.bufdelete(buf)          -- clic con la rueda cierra
  elseif vim.api.nvim_buf_is_valid(buf) then vim.api.nvim_set_current_buf(buf) end
end

function _G.Pestanas()
  local actual = vim.api.nvim_get_current_buf()
  local partes = { "%#TabLineFill# " }
  for _, info in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
    local buf = info.bufnr
    local icono, grupo, nombre = nombre_pestana(buf)
    local activa = buf == actual
    local cuerpo = activa and "%#PestanaActiva#" or "%#PestanaInact#"
    local borde = activa and "%#PestanaActivaBor#" or "%#PestanaInactBor#"
    local ico = activa and icono or ("%#" .. hl_icono(grupo) .. "#" .. icono .. cuerpo)
    local mod = info.changed == 1 and ((activa and "" or "%#PestanaMod#") .. " ●" .. cuerpo) or ""
    -- lado inclinado izquierdo + ícono y nombre + lado inclinado derecho (forma de carpeta)
    partes[#partes + 1] = table.concat({
      "%" .. buf .. "@v:lua.PestanaClic@",
      borde, "", cuerpo, " ", ico, " ", nombre, mod, " ", borde, "",
      "%X%#TabLineFill# ",
    })
  end
  return table.concat(partes) .. "%#TabLineFill#"
end

vim.o.tabline = "%!v:lua.Pestanas()"
vim.o.showtabline = 2
vim.api.nvim_create_autocmd({ "BufAdd", "BufDelete", "BufModifiedSet", "BufEnter", "TermOpen" }, {
  callback = function() vim.schedule(function() vim.cmd.redrawtabline() end) end,
})

-- ── LSP (autocompletado, errores, ir a definición) ───────────
-- Mason instala los servidores solo (lista "herramientas" de arriba)

-- Autocompletado con blink: menú con borde, documentación al lado y snippets
require("blink.cmp").setup({
  keymap = { preset = "default" }, -- Ctrl+y acepta, Ctrl+n/p se mueven, Ctrl+espacio abre, Tab salta en snippets
  appearance = { nerd_font_variant = "mono" },
  completion = {
    menu = { border = "rounded", draw = { treesitter = { "lsp" } } },
    documentation = { auto_show = true, auto_show_delay_ms = 200, window = { border = "rounded" } },
    ghost_text = { enabled = true }, -- muestra en gris lo que se va a completar
  },
  signature = { enabled = true, window = { border = "rounded" } }, -- parámetros al escribir una función
  sources = { default = { "lsp", "path", "snippets", "buffer" } },
  fuzzy = { implementation = "prefer_rust_with_warning" },
})
vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })

-- TypeScript: tipos en gris dentro del código (inlay hints)
local pistas = {
  parameterNames = { enabled = "literals" },
  parameterTypes = { enabled = true },
  variableTypes = { enabled = false },
  propertyDeclarationTypes = { enabled = true },
  functionLikeReturnTypes = { enabled = true },
  enumMemberValues = { enabled = true },
}
vim.lsp.config("vtsls", {
  settings = {
    typescript = { inlayHints = pistas, updateImportsOnFileMove = { enabled = "always" } },
    javascript = { inlayHints = pistas, updateImportsOnFileMove = { enabled = "always" } },
    vtsls = { autoUseWorkspaceTsdk = true }, -- usa el TypeScript del proyecto
  },
})

-- JSON y YAML con esquemas: valida y autocompleta package.json, tsconfig, angular.json, k8s…
local ok_ss, schemastore = pcall(require, "schemastore")
if ok_ss then
  vim.lsp.config("jsonls", {
    settings = { json = { schemas = schemastore.json.schemas(), validate = { enable = true } } },
  })
  local esquemas_yaml = schemastore.yaml.schemas()
  esquemas_yaml.kubernetes = { "k8s/**/*.yaml", "k8s/**/*.yml", "kubernetes/**/*.yaml" }
  vim.lsp.config("yamlls", {
    settings = { yaml = { schemaStore = { enable = false, url = "" }, schemas = esquemas_yaml, keyOrdering = false } },
  })
end

vim.lsp.enable({
  "lua_ls", "vtsls", "tailwindcss", "eslint", "cssls",
  "angularls", "html", "emmet_language_server", "jsonls", "yamlls", "dockerls",
})

-- Errores: íconos en el margen, texto al final de la línea y ventanita con borde
vim.diagnostic.config({
  severity_sort = true,
  virtual_text = { prefix = "●", spacing = 2 },
  float = { border = "rounded", source = "if_many" },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = I.error,
      [vim.diagnostic.severity.WARN]  = I.warn,
      [vim.diagnostic.severity.INFO]  = I.info,
      [vim.diagnostic.severity.HINT]  = I.hint,
    },
  },
})

-- Al conectarse un LSP: prender los tipos en gris (Espacio u i los apaga)
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client and client:supports_method("textDocument/inlayHint") then
      vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
    end
  end,
})

-- ── Atajos ───────────────────────────────────────────────────
local map = vim.keymap.set
map("n", "<leader>w", "<cmd>w<cr>", { desc = "Guardar" })
map("n", "<leader>q", "<cmd>q<cr>", { desc = "Salir" })
map("n", "<leader>ff", function() Snacks.picker.files() end, { desc = "Buscar archivos" })
map("n", "<leader>fg", function() Snacks.picker.grep() end, { desc = "Buscar texto" })
map("n", "<leader>e", function() Snacks.explorer() end, { desc = "Abrir/cerrar árbol de carpetas" })
map("n", "ZR", "<cmd>restart<cr>", { desc = "Reiniciar Neovim" })
map("n", "<Esc>", "<cmd>nohlsearch<cr><Esc>", { desc = "Quitar el resaltado de la búsqueda" })

-- Terminal flotante: Ctrl+t la abre y la vuelve a esconder (también desde dentro de la terminal)
map({ "n", "t" }, "<C-t>", function() Snacks.terminal() end, { desc = "Abrir/cerrar terminal" })

-- Claude Code en un panel a la derecha: Alt+c lo abre y lo esconde (sigue corriendo al esconderlo)
local function claude()
  Snacks.terminal("claude", { win = { position = "right", width = 0.4 } })
end
map({ "n", "t" }, "<M-c>", claude, { desc = "Abrir/esconder Claude Code" })

-- Moverse entre el código y el panel de Claude sin esconderlo
map("t", "<M-h>", [[<C-\><C-n><C-w>h]], { desc = "Ir a la ventana de la izquierda" })
map("t", "<M-l>", [[<C-\><C-n><C-w>l]], { desc = "Ir a la ventana de la derecha" })
map("n", "<M-h>", "<C-w>h", { desc = "Ir a la ventana de la izquierda" })
map("n", "<M-l>", "<C-w>l", { desc = "Ir a la ventana de la derecha" })

-- Recargar archivos que Claude cambió mientras los tenías abiertos
vim.opt.autoread = true
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
  callback = function()
    if vim.fn.getcmdwintype() == "" then vim.cmd("checktime") end
  end,
})

-- Revisar cambios de git (la vista del video)
map("n", "<leader>gd", "<cmd>CodeDiff<cr>", { desc = "Ver cambios de git" })

-- Formatear a mano (también se formatea solo al guardar)
map({ "n", "v" }, "<leader>cf", function() require("conform").format({ lsp_format = "fallback" }) end, { desc = "Formatear" })

-- Pestañas de archivos
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Pestaña siguiente" })
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Pestaña anterior" })
map("n", "<leader>x", function() Snacks.bufdelete() end, { desc = "Cerrar pestaña" })

-- Más buscadores (Espacio f …)
map("n", "<leader>fr", function() Snacks.picker.recent() end, { desc = "Archivos recientes" })
map("n", "<leader>fb", function() Snacks.picker.buffers() end, { desc = "Pestañas abiertas" })
map("n", "<leader>fs", function() Snacks.picker.lsp_symbols() end, { desc = "Funciones y clases del archivo" })
map("n", "<leader>fS", function() Snacks.picker.lsp_workspace_symbols() end, { desc = "Símbolos del proyecto" })
map("n", "<leader>fd", function() Snacks.picker.diagnostics() end, { desc = "Errores del proyecto" })
map("n", "<leader>ft", function()
  Snacks.picker.grep({ search = [[\b(TODO|FIXME|HACK|NOTE)\b]], live = false, regex = true })
end, { desc = "TODO / FIXME del proyecto" })
map({ "n", "x" }, "<leader>/", function() Snacks.picker.grep_word() end, { desc = "Buscar la palabra bajo el cursor" })
map("n", "<leader>r", function() require("grug-far").open() end, { desc = "Buscar y reemplazar en el proyecto" })

-- Código (LSP). Ya vienen en Neovim: grr (dónde se usa), gra (arreglos), grn (renombrar), gri (implementación)
map("n", "gd", function() Snacks.picker.lsp_definitions() end, { desc = "Ir a la definición" })
map("n", "gD", vim.lsp.buf.declaration, { desc = "Ir a la declaración" })
map("n", "gy", function() Snacks.picker.lsp_type_definitions() end, { desc = "Ir al tipo" })
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Ver el error completo" })
map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, { desc = "Arreglos rápidos" })

-- Saltar con flash: s + 2 letras y luego la letra que aparece
map({ "n", "x", "o" }, "s", function() require("flash").jump() end, { desc = "Saltar (flash)" })
map({ "n", "x", "o" }, "S", function() require("flash").treesitter() end, { desc = "Seleccionar bloque (flash)" })

-- Git
map("n", "<leader>gg", function() Snacks.lazygit() end, { desc = "Lazygit" })
map("n", "<leader>gl", function() Snacks.picker.git_log_file() end, { desc = "Historial del archivo" })

-- Sesiones
map("n", "<leader>sr", function() require("persistence").load() end, { desc = "Restaurar sesión de esta carpeta" })
map("n", "<leader>sl", function() require("persistence").load({ last = true }) end, { desc = "Restaurar la última sesión" })
map("n", "<leader>sd", function() require("persistence").stop() end, { desc = "No guardar esta sesión" })

-- Interfaz (prender / apagar)
Snacks.toggle.inlay_hints():map("<leader>ui")    -- tipos en gris
Snacks.toggle.option("wrap", { name = "Partir líneas largas" }):map("<leader>uw")
Snacks.toggle.diagnostics():map("<leader>ud")    -- errores
map("n", "<leader>un", function() Snacks.notifier.show_history() end, { desc = "Avisos anteriores" })

-- ── Second brain (bóveda de Obsidian en ~/second-brain) ──────
-- Espacio n … : nota del día, buscar, capturar al INBOX, sincronizar.
-- La ruta se cambia con la variable SECOND_BRAIN.
_G.SB = {}
SB.dir = vim.fs.normalize(vim.env.SECOND_BRAIN or perfil.second_brain or "~/second-brain")

local function sb_existe()
  if vim.fn.isdirectory(SB.dir) == 1 then return true end
  vim.notify("No encuentro el second brain en " .. SB.dir .. " (corre instalar.sh)", vim.log.levels.WARN)
  return false
end

-- Nota del día con la misma plantilla que usa Claude en la bóveda
function SB.hoy()
  if not sb_existe() then return end
  local fecha = os.date("%Y-%m-%d")
  local ruta = SB.dir .. "/06-LOG/Daily/" .. fecha .. ".md"
  if vim.fn.filereadable(ruta) == 0 then
    vim.fn.mkdir(vim.fs.dirname(ruta), "p")
    vim.fn.writefile({
      "---", "type: log", "status: active", "last-updated: " .. fecha, "tags: [daily]", "---", "",
      "# " .. fecha, "", "## Plan del día", "", "## Sucesos", "", "## Notas", "",
    }, ruta)
  end
  vim.cmd.edit(vim.fn.fnameescape(ruta))
end

-- Captura rápida al INBOX (para procesar después)
function SB.capturar()
  if not sb_existe() then return end
  vim.ui.input({ prompt = "Captura al INBOX: " }, function(titulo)
    if not titulo or vim.trim(titulo) == "" then return end
    local slug = vim.fn.tolower(titulo):gsub("[^%w%-áéíóúñü ]", ""):gsub("%s+", "-")
    local ruta = SB.dir .. "/INBOX/" .. os.date("%Y-%m-%d") .. "-" .. slug .. ".md"
    if vim.fn.filereadable(ruta) == 0 then
      vim.fn.writefile({
        "---", "type: inbox", "status: active", "last-updated: " .. os.date("%Y-%m-%d"), "tags: [inbox]", "---", "",
        "# " .. titulo, "", "", "Relacionado: [[identity]]",
      }, ruta)
    end
    vim.cmd.edit(vim.fn.fnameescape(ruta))
    vim.api.nvim_win_set_cursor(0, { 10, 0 })
  end)
end

-- Guardar, traer y subir (el mismo comando que corre solo cada 15 min)
function SB.sync()
  if not sb_existe() then return end
  if vim.fn.executable("sb") == 0 then
    return vim.notify("Falta el comando sb (corre instalar.sh)", vim.log.levels.WARN)
  end
  vim.cmd("silent! wall")
  vim.notify("Second brain: sincronizando…")
  vim.system({ "sb", "sync" }, { text = true }, vim.schedule_wrap(function(r)
    if r.code == 0 then vim.notify("Second brain: sincronizado")
    else vim.notify("Second brain: " .. vim.trim((r.stdout or "") .. (r.stderr or "")), vim.log.levels.ERROR) end
  end))
end

-- gf sobre un [[wikilink]] abre la nota (dentro de la bóveda)
local function seguir_wikilink()
  local linea, col = vim.api.nvim_get_current_line(), vim.api.nvim_win_get_cursor(0)[2] + 1
  for ini, nombre, fin in linea:gmatch("()%[%[([^%]|#]+)[^%]]*%]%]()") do
    if col >= ini and col < fin then
      local hallado = vim.fs.find(nombre .. ".md", { path = SB.dir, type = "file", limit = 1 })[1]
      if hallado then vim.cmd.edit(vim.fn.fnameescape(hallado)); return end
      vim.notify("No existe la nota " .. nombre, vim.log.levels.WARN)
      return
    end
  end
  vim.cmd("normal! gf")
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function(ev)
    if vim.startswith(vim.api.nvim_buf_get_name(ev.buf), SB.dir) then
      vim.keymap.set("n", "gf", seguir_wikilink, { buffer = ev.buf, desc = "Abrir [[nota]]" })
      vim.opt_local.wrap = true      -- las notas se leen mejor partidas
      vim.opt_local.spell = false
    end
  end,
})

-- Si editaste notas, sincronizar al salir de Neovim (en segundo plano)
local sb_editado = false
vim.api.nvim_create_autocmd("BufWritePost", {
  callback = function(ev)
    if vim.startswith(vim.api.nvim_buf_get_name(ev.buf), SB.dir) then sb_editado = true end
  end,
})
vim.api.nvim_create_autocmd("VimLeavePre", {
  callback = function()
    if sb_editado and vim.fn.executable("sb") == 1 then vim.fn.jobstart({ "sb", "sync" }, { detach = true }) end
  end,
})

map("n", "<leader>nn", SB.hoy, { desc = "Nota del día" })
map("n", "<leader>ni", SB.capturar, { desc = "Capturar al INBOX" })
map("n", "<leader>nf", function() if sb_existe() then Snacks.picker.files({ cwd = SB.dir }) end end, { desc = "Buscar nota" })
map("n", "<leader>ng", function() if sb_existe() then Snacks.picker.grep({ cwd = SB.dir }) end end, { desc = "Buscar texto en notas" })
map("n", "<leader>ns", SB.sync, { desc = "Sincronizar second brain" })
map("n", "<leader>nc", function()
  if sb_existe() then Snacks.terminal("claude", { cwd = SB.dir, win = { position = "right", width = 0.4 } }) end
end, { desc = "Claude en el second brain" })

-- ── Pantalla de inicio: tu nombre con lluvia animada ─────────
vim.opt.shortmess:append("I") -- quita la pantalla de bienvenida de Neovim

-- ── Fondos animados del inicio ───────────────────────────────
-- lluvia · montanas · ciudad · zen. Cada uno dibuja en el lienzo (H filas x W
-- columnas de celdas { carácter, grupo de color }) y guarda su estado en `est`,
-- que se reinicia al cambiar el tamaño de la ventana o de fondo.
local FONDOS = {}
local ORDEN_FONDOS = { "lluvia", "montanas", "ciudad", "zen" }

local function poner(lz, W, H, r, col, ch, grupo)
  if r >= 1 and r <= H and col >= 1 and col <= W then lz[r][col] = { ch, grupo } end
end

-- Estrellas: posiciones al azar en la parte de arriba, cada una titila a su ritmo
local function estrellas(est, W, H, alto, densidad)
  if not est.estrellas then
    est.estrellas = {}
    for _ = 1, math.floor(W * alto / densidad) do
      table.insert(est.estrellas, { x = math.random(1, W), y = math.random(1, math.max(1, alto)),
        fase = math.random() * 6.28, vel = 0.04 + math.random() * 0.12 })
    end
  end
  return est.estrellas
end

local function dibujar_estrellas(lz, W, H, est)
  for _, e in ipairs(est.estrellas) do
    local b = math.sin(est.t * e.vel + e.fase)
    if b > 0.55 then poner(lz, W, H, e.y, e.x, "*", "FondoBrillo")
    elseif b > -0.3 then poner(lz, W, H, e.y, e.x, "·", "FondoMedio")
    else poner(lz, W, H, e.y, e.x, ".", "FondoTenue") end
  end
end

-- Lluvia (el fondo original)
function FONDOS.lluvia(lz, W, H, est)
  est.gotas = est.gotas or {}
  local gotas = est.gotas
  while #gotas < math.floor(W / 3) do
    table.insert(gotas, { x = math.random(1, W), y = math.random(-H, 0) + 0.0,
      vel = math.random(4, 12) / 10, largo = math.random(3, 7) })
  end
  for _, g in ipairs(gotas) do
    g.y = g.y + g.vel
    if g.y - g.largo > H then g.x, g.y = math.random(1, W), math.random(-10, 0) + 0.0 end
    for i = 0, g.largo - 1 do
      local r = math.floor(g.y) - i
      if i == 0 then poner(lz, W, H, r, g.x, "|", "LluviaCabeza")
      elseif i < g.largo / 2 then poner(lz, W, H, r, g.x, ":", "LluviaCola")
      else poner(lz, W, H, r, g.x, ".", "LluviaFin") end
    end
  end
end

-- Montañas de noche: dos cordilleras, nieve en las cimas, luna y estrellas fugaces
function FONDOS.montanas(lz, W, H, est)
  if not est.lejos then
    local s = math.random() * 10
    local function cordillera(base, amp, sem)
      local alt = {}
      for x = 1, W + 1 do
        local v = math.sin(x / (8 + sem % 3) + sem) * 0.45
          + math.sin(x / (3.7 + sem % 2) + sem * 2) * 0.2
          + math.sin(x / (19 + sem % 5)) * 0.55
          + math.sin(x / 1.9 + sem * 3) * 0.12
        alt[x] = math.max(1, math.floor(base + amp * v))
      end
      return alt
    end
    est.lejos = cordillera(H * 0.42, H * 0.18, s)
    est.cerca = cordillera(H * 0.24, H * 0.10, s + 3.3)
    estrellas(est, W, H, math.floor(H * 0.55), 45)
  end
  dibujar_estrellas(lz, W, H, est)

  -- Luna
  local lx, ly = math.floor(W * 0.82), math.max(2, math.floor(H * 0.12))
  poner(lz, W, H, ly, lx, "(", "FondoCalido")
  poner(lz, W, H, ly, lx + 1, ")", "FondoCalido")

  -- Estrella fugaz de vez en cuando
  if not est.fugaz and math.random() < 0.012 then
    est.fugaz = { x = math.random(1, math.floor(W * 0.7)), y = 1, vida = 0 }
  end
  if est.fugaz then
    local f = est.fugaz
    for i = 0, 4 do
      poner(lz, W, H, f.y, f.x - i * 2, i == 0 and "*" or "-", i == 0 and "FondoBrillo" or "FondoMedio")
    end
    f.x, f.vida = f.x + 3, f.vida + 1
    if f.vida % 2 == 0 then f.y = f.y + 1 end
    if f.vida > 14 then est.fugaz = nil end
  end

  -- Cordillera de atrás (tenue, con nieve) y la de adelante (más fuerte)
  local function pintar(alt, relleno, grupo, plano, grupo_cima, nieve)
    for x = 1, W do
      local top = H - alt[x] + 1
      for r = top, H do poner(lz, W, H, r, x, relleno, grupo) end
      local ch = alt[x + 1] > alt[x] and "/" or (alt[x + 1] < alt[x] and "\\" or plano)
      local g = grupo_cima
      -- Nieve solo en las cimas (más alto que a la izquierda y no más bajo que a la derecha)
      if nieve and x > 1 and alt[x] > alt[x - 1] and alt[x] >= alt[x + 1] then ch, g = "^", "FondoTexto" end
      poner(lz, W, H, top, x, ch, g)
    end
  end
  pintar(est.lejos, "░", "FondoTenue", "‾", "FondoTenue", true)
  pintar(est.cerca, "▒", "FondoMedio", "_", "FondoBrillo", false)
end

-- Ciudad de noche: edificios con ventanas que se prenden y apagan
function FONDOS.ciudad(lz, W, H, est)
  if not est.edificios then
    est.edificios = {}
    local x = 1
    while x <= W do
      local w = math.random(5, 11)
      local h = math.random(math.floor(H * 0.18), math.floor(H * 0.5))
      local e = { x = x, w = w, h = h, ventanas = {} }
      for r = 2, h - 1, 2 do
        for cc = 2, w - 1, 2 do
          table.insert(e.ventanas, { r = r, c = cc, on = math.random() < 0.3 })
        end
      end
      table.insert(est.edificios, e)
      x = x + w + math.random(0, 2)
    end
    -- La antena va en el edificio más alto
    local alto = est.edificios[1]
    for _, e in ipairs(est.edificios) do if e.h > alto.h then alto = e end end
    est.antena = alto
    estrellas(est, W, H, math.floor(H * 0.45), 70)
  end
  dibujar_estrellas(lz, W, H, est)

  for _, e in ipairs(est.edificios) do
    local top = H - e.h + 1
    for r = top, H do
      for cc = e.x, e.x + e.w - 1 do poner(lz, W, H, r, cc, "█", "FondoSombra") end
    end
    for cc = e.x, e.x + e.w - 1 do poner(lz, W, H, top, cc, "▄", "FondoTenue") end
    for _, v in ipairs(e.ventanas) do
      if math.random() < 0.004 then v.on = not v.on end
      poner(lz, W, H, top + v.r, e.x + v.c - 1, "▪", v.on and "FondoCalidoSombra" or "FondoTenueSombra")
    end
  end

  -- Antena con luz que parpadea
  local a = est.antena
  local ax, atop = a.x + math.floor(a.w / 2), H - a.h
  poner(lz, W, H, atop, ax, "|", "FondoTenue")
  poner(lz, W, H, atop - 1, ax, "|", "FondoTenue")
  poner(lz, W, H, atop - 2, ax, "•", (est.t % 20) < 10 and "FondoAlerta" or "FondoTenue")
end

-- Jardín zen: arena rastrillada que ondula, piedras con círculos y pétalos que caen
function FONDOS.zen(lz, W, H, est)
  if not est.piedras then
    est.piedras = {}
    for i = 1, 3 do
      table.insert(est.piedras, {
        x = math.floor(W * ({ 0.12, 0.86, 0.72 })[i]),
        y = math.floor(H * ({ 0.7, 0.3, 0.82 })[i]),
        r = math.random(1, 2),
      })
    end
    est.petalos = {}
  end

  -- Arena: renglones ondulados que se mueven muy despacio
  for r = 2, H, 2 do
    for x = 1, W do
      local v = math.sin(x / 7 + r * 0.6 + est.t * 0.025)
      poner(lz, W, H, r, x, v > 0.2 and "~" or "-", "FondoTenue")
    end
  end

  -- Piedras y los círculos rastrillados alrededor (las celdas son el doble de altas que anchas)
  for _, p in ipairs(est.piedras) do
    local radio = p.r + 4
    for r = p.y - radio, p.y + radio do
      for x = p.x - radio * 2, p.x + radio * 2 do
        local dx, dy = (x - p.x) / 2, r - p.y
        local d = math.sqrt(dx * dx + dy * dy)
        if d <= p.r + 0.4 then
          poner(lz, W, H, r, x, "█", "FondoPiedra")
        elseif d < radio + 0.5 then
          poner(lz, W, H, r, x, " ", nil)            -- limpia la arena alrededor
          local k = d - p.r
          if math.abs(k - math.floor(k + 0.5)) < 0.28 and math.floor(k + 0.5) % 2 == 0 then
            local ang = (math.deg(math.atan2(dy, dx)) + 360) % 180
            local ch = (ang < 22.5 or ang >= 157.5) and "|"
              or (ang < 67.5 and "/") or (ang < 112.5 and "-") or "\\"
            poner(lz, W, H, r, x, ch, "FondoMedio")
          end
        end
      end
    end
  end

  -- Pétalos que caen con un leve vaivén
  while #est.petalos < math.max(4, math.floor(W / 18)) do
    table.insert(est.petalos, { x = math.random(1, W) + 0.0, y = math.random(-H, 0) + 0.0,
      vel = 0.15 + math.random() * 0.2, fase = math.random() * 6.28 })
  end
  for _, p in ipairs(est.petalos) do
    p.y = p.y + p.vel
    local x = math.floor(p.x + math.sin(est.t * 0.08 + p.fase) * 2)
    if p.y > H then p.y, p.x = math.random(-8, 0) + 0.0, math.random(1, W) + 0.0 end
    poner(lz, W, H, math.floor(p.y), x, (est.t + math.floor(p.fase * 10)) % 16 < 8 and "*" or "•", "FondoCalido")
  end
end

-- Fondo actual (el de tu perfil); "c" en el inicio lo cambia mientras lo ves
local FONDO = { nombre = FONDOS[perfil.fondo or ""] and perfil.fondo or "lluvia", est = { t = 0 } }
local function siguiente_fondo()
  for i, n in ipairs(ORDEN_FONDOS) do
    if n == FONDO.nombre then
      FONDO.nombre = ORDEN_FONDOS[i % #ORDEN_FONDOS + 1]
      break
    end
  end
  FONDO.est = { t = 0 }
end

-- Logo: el de tu nombre (instalar.sh lo genera con figlet y lo guarda en perfil.lua)
local logo = perfil.logo or (perfil.nombre and { perfil.nombre }) or {
  [[  ________    ___  __________  __    __ __]],
  [[ /_  __/ /   /   |/_  __/ __ \/ /   / //_/]],
  [[  / / / /   / /| | / / / / / / /   / ,<   ]],
  [[ / / / /___/ ___ |/ / / /_/ / /___/ /| |  ]],
  [[/_/ /_____/_/  |_/_/  \____/_____/_/ |_|  ]],
}
-- Todas las líneas del mismo ancho, para que el dibujo no se deforme al centrarlo
do
  local w = 0
  for _, l in ipairs(logo) do w = math.max(w, vim.fn.strchars(l)) end
  for i, l in ipairs(logo) do logo[i] = l .. string.rep(" ", w - vim.fn.strchars(l)) end
end

-- Card izquierda: acciones (se activan con una sola tecla en el inicio)
local menu = {
  { "f", "Buscar archivo",   function() Snacks.picker.files() end },
  { "e", "Explorador",       function() Snacks.explorer() end },
  { "r", "Recientes",        function() Snacks.picker.recent() end },
  { "n", "Archivo nuevo",    "<cmd>enew<cr>" },
  { "b", "Nota del día",     function() SB.hoy() end },
  { "s", "Restaurar sesión", function()
      local p = require("persistence")
      if vim.fn.filereadable(p.current()) == 1 then p.load()
      else vim.notify("No hay sesión guardada para esta carpeta") end
    end },
  { "c", "Cambiar fondo",    function() siguiente_fondo(); vim.notify("Fondo: " .. FONDO.nombre .. " (el de siempre se elige con instalar.sh --perfil)") end },
  { "?", "Todos los atajos", function() Snacks.picker.keymaps() end },
  { "q", "Salir",            "<cmd>qa<cr>" },
}

-- Card derecha: atajos del día a día, ordenados por sección
local atajos = {
  { seccion = "Archivos" },
  { "Espacio f f", "Buscar archivo" },
  { "Espacio f g", "Buscar texto" },
  { "Espacio e",   "Árbol de carpetas" },
  { seccion = "Pestañas" },
  { "Shift l / h", "Siguiente / anterior" },
  { "Espacio x",   "Cerrar pestaña" },
  { seccion = "Código" },
  { "K",           "Info de lo seleccionado" },
  { "gd",          "Ir a la definición" },
  { "grn",         "Renombrar" },
  { "]d  [d",      "Siguiente / anterior error" },
  { "gra",         "Arreglo rápido" },
  { "grr",         "Dónde se usa" },
  { "Espacio c f", "Formatear" },
  { seccion = "Otros" },
  { "s + 2 letras", "Saltar a cualquier parte" },
  { "Ctrl t",      "Terminal" },
  { "Alt c",       "Claude Code" },
  { "Alt h / l",   "Ir al código / a Claude" },
  { "Espacio n n", "Nota del día (second brain)" },
  { "Espacio g g", "Lazygit" },
  { "Espacio g d", "Cambios de git" },
  { "Espacio h",   "Volver al inicio" },
}

local VACIO = { " " }
local function largo(s) return vim.fn.strchars(s) end
local function rellenar(s, n) return s .. string.rep(" ", n - largo(s)) end
local function celdas(s, grupo, fila)
  for _, ch in ipairs(vim.fn.split(s, "\\zs")) do table.insert(fila, { ch, grupo }) end
  return fila
end
local function vacias(n)
  local t = {}
  for i = 1, n do t[i] = VACIO end
  return t
end

-- Dibuja una card con borde redondeado: ╭─ Título ──╮ │ tecla  texto │ ╰────╯
local function card(titulo, filas)
  local kw, tw = 0, 0
  for _, f in ipairs(filas) do
    if f.seccion then
      tw = math.max(tw, largo(f.seccion))
    else
      kw = math.max(kw, largo(f[1]))
      tw = math.max(tw, largo(f[2]))
    end
  end
  local interior = math.max(kw + 3 + tw, largo(titulo) + 4)
  tw = interior - kw - 3
  local out = {}
  local fila = celdas("╭─ ", "InicioBorde", {})
  celdas(titulo, "InicioTitulo", fila)
  celdas(" " .. string.rep("─", interior - largo(titulo) - 1) .. "╮", "InicioBorde", fila)
  table.insert(out, fila)
  for _, f in ipairs(filas) do
    fila = celdas("│ ", "InicioBorde", {})
    if f.seccion then
      celdas(rellenar(f.seccion, interior), "InicioSeccion", fila)
    else
      celdas(rellenar(f[1], kw), "InicioTecla", fila)
      celdas("   ", nil, fila)
      celdas(rellenar(f[2], tw), f.grupo or "InicioTexto", fila)
    end
    celdas(" │", "InicioBorde", fila)
    table.insert(out, fila)
  end
  table.insert(out, celdas("╰" .. string.rep("─", interior + 2) .. "╯", "InicioBorde", {}))
  return out
end

-- Últimos archivos abiertos (se abren con 1-5 en el inicio)
local recientes = {}
local function cargar_recientes()
  recientes = {}
  local cwd = vim.fn.getcwd() .. "/"
  for _, f in ipairs(vim.v.oldfiles) do
    if #recientes >= 5 then break end
    if vim.fn.filereadable(f) == 1 and not f:find("/%.git/") and not f:find("^/tmp/") then
      local corto = f:sub(1, #cwd) == cwd and f:sub(#cwd + 1) or vim.fn.fnamemodify(f, ":~")
      if largo(corto) > 40 then corto = "…" .. vim.fn.strcharpart(corto, largo(corto) - 39) end
      table.insert(recientes, { ruta = f, texto = corto })
    end
  end
end

-- Pone una card debajo de otra, del mismo ancho
local function apilar(a, b)
  local w = math.max(#a[1], #b[1])
  local out = {}
  local function agregar(cd)
    for _, f in ipairs(cd) do
      local fila = {}
      for _, cel in ipairs(f) do table.insert(fila, cel) end
      for _ = #f + 1, w do table.insert(fila, VACIO) end
      table.insert(out, fila)
    end
  end
  agregar(a)
  table.insert(out, vacias(w))
  agregar(b)
  return out
end

-- Línea de abajo: versión, plugins y fecha
local dias = { "domingo", "lunes", "martes", "miércoles", "jueves", "viernes", "sábado" }
local function pie()
  local v = vim.version()
  local ok, plugins = pcall(vim.pack.get, nil, { info = false }) -- sin info=false lanza git por cada plugin y se congela
  return string.format("Neovim %d.%d.%d  ·  %d plugins  ·  %s %s", v.major, v.minor, v.patch,
    ok and #plugins or 0, dias[tonumber(os.date("%w")) + 1], os.date("%d/%m/%Y"))
end

-- Logo arriba y las dos cards lado a lado
-- Arma el bloque central según el espacio disponible (W x H):
-- si no cabe todo, primero quita el logo, luego la card de atajos,
-- y si es muy angosto pone las cards una debajo de otra.
local function armar_bloque(W, H)
  local filas_menu = {}
  for _, m in ipairs(menu) do table.insert(filas_menu, { m[1], m[2] }) end
  local solo_inicio, der = card("Inicio", filas_menu), card("Atajos", atajos)
  local izq = solo_inicio
  if #recientes > 0 then
    local filas_rec = {}
    for i, r in ipairs(recientes) do table.insert(filas_rec, { tostring(i), r.texto }) end
    izq = apilar(solo_inicio, card("Recientes", filas_rec)) -- Inicio y Recientes en la columna izquierda
  end
  local sep = 4
  local texto_pie = pie()
  local ancho_logo = largo(logo[1])

  local function juntar(con_logo, cards, lado_a_lado)
    local ancho_cards = 0
    if lado_a_lado then
      ancho_cards = #cards[1][1] + sep + #cards[2][1]
    else
      for _, cd in ipairs(cards) do ancho_cards = math.max(ancho_cards, #cd[1]) end
    end
    local ancho = math.max(con_logo and math.max(ancho_cards, ancho_logo) or ancho_cards, largo(texto_pie))
    local bloque = {}
    if con_logo then
      for _, l in ipairs(logo) do
        table.insert(bloque, celdas(l, "InicioLogo", vacias(math.floor((ancho - largo(l)) / 2))))
      end
      table.insert(bloque, {})
    end
    if lado_a_lado then
      local a, b = cards[1], cards[2]
      local margen = math.floor((ancho - ancho_cards) / 2)
      for i = 1, math.max(#a, #b) do
        local fila = vacias(margen)
        for _, cel in ipairs(a[i] or vacias(#a[1])) do table.insert(fila, cel) end
        for _, cel in ipairs(vacias(sep)) do table.insert(fila, cel) end
        for _, cel in ipairs(b[i] or {}) do table.insert(fila, cel) end
        table.insert(bloque, fila)
      end
    else
      for n, cd in ipairs(cards) do
        if n > 1 then table.insert(bloque, {}) end
        local margen = math.floor((ancho - #cd[1]) / 2)
        for _, f in ipairs(cd) do
          local fila = vacias(margen)
          for _, cel in ipairs(f) do table.insert(fila, cel) end
          table.insert(bloque, fila)
        end
      end
    end
    table.insert(bloque, {})
    table.insert(bloque, celdas(texto_pie, "InicioPie", vacias(math.floor((ancho - largo(texto_pie)) / 2))))
    return bloque, ancho
  end

  -- Opciones de la más completa a la más simple; se usa la primera que cabe
  local opciones = {
    { true,  { izq, der }, true  },  -- logo + cards lado a lado
    { false, { izq, der }, true  },  -- cards lado a lado
    { true,  { izq, der }, false },  -- logo + cards apiladas
    { false, { izq, der }, false },  -- cards apiladas
    { true,  { izq },      false },  -- logo + solo Inicio
    { false, { izq },      false },  -- solo la columna izquierda
    { false, { solo_inicio }, false }, -- solo Inicio
  }
  for _, o in ipairs(opciones) do
    local bloque, ancho = juntar(o[1], o[2], o[3])
    if #bloque <= H - 2 and ancho <= W - 2 then return bloque, ancho end
  end
  return juntar(false, { solo_inicio }, false)  -- ventana diminuta: se recorta
end

local function abrir_inicio(nuevo)
  local buf
  if nuevo then
    buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_win_set_buf(0, buf)
  else
    -- Al arrancar: solo si abriste `nvim` sin archivo
    if vim.fn.argc() > 0 or vim.api.nvim_buf_get_name(0) ~= "" then return end
    buf = vim.api.nvim_get_current_buf()
    if vim.api.nvim_buf_line_count(buf) > 1 or vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] ~= "" then return end
  end

  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.bo[buf].buflisted = false   -- que no aparezca como pestaña
  vim.bo[buf].undolevels = -1
  vim.bo[buf].filetype = "inicio"
  local win = vim.api.nvim_get_current_win()
  for opt, val in pairs({ number = false, relativenumber = false, cursorline = false, signcolumn = "no", list = false, winbar = "" }) do
    vim.api.nvim_set_option_value(opt, val, { scope = "local", win = win })
  end
  vim.o.showtabline = 0           -- sin barra de pestañas en el inicio

  for _, m in ipairs(menu) do
    vim.keymap.set("n", m[1], m[3], { buffer = buf, nowait = true, silent = true })
  end
  cargar_recientes()
  for i, r in ipairs(recientes) do
    vim.keymap.set("n", tostring(i), function() vim.cmd.edit(vim.fn.fnameescape(r.ruta)) end,
      { buffer = buf, nowait = true, silent = true })
  end

  -- Atajos con Espacio sin congelar la lluvia.
  -- Normalmente, tras Espacio Neovim se queda esperando la 2ª tecla y en esa
  -- espera no corre la animación. Aquí Espacio responde al instante y las
  -- teclas siguientes se leen con vim.on_key, así la lluvia sigue cayendo.
  local ns_lider = vim.api.nvim_create_namespace("inicio_lider")
  local poner_espacio

  local function atajos_lider()
    local lista = {}
    for _, m in ipairs(vim.api.nvim_get_keymap("n")) do
      local lhs = m.lhs
      if lhs:sub(1, 7) == "<Space>" then
        table.insert(lista, lhs:sub(8))
      elseif lhs:sub(1, 1) == " " then
        table.insert(lista, lhs:sub(2))
      end
    end
    return lista
  end

  local function leer_lider()
    local seq, espera = "", nil
    local function parar_espera()
      if espera then pcall(function() espera:stop() end) end
      espera = nil
    end
    local function terminar(lhs)
      vim.on_key(nil, ns_lider)
      parar_espera()
      if not lhs then return end
      -- Quita el Espacio local, ejecuta el atajo global y lo vuelve a poner
      pcall(vim.keymap.del, "n", "<Space>", { buffer = buf })
      vim.api.nvim_feedkeys(vim.keycode(" " .. lhs), "mx", false)
      if vim.api.nvim_buf_is_valid(buf) then poner_espacio() end
    end

    vim.on_key(function(key, typed)
      local k = vim.fn.keytrans((typed and typed ~= "") and typed or key)
      if k == "" then return end
      if k == "<Esc>" then
        vim.schedule(function() terminar(nil) end)
        return ""
      end
      seq = seq .. k
      local exacto, mas = false, false
      for _, l in ipairs(atajos_lider()) do
        if l == seq then exacto = true
        elseif l:sub(1, #seq) == seq then mas = true end
      end
      parar_espera()
      if exacto and not mas then
        vim.schedule(function() terminar(seq) end)
      elseif not exacto and not mas then
        vim.schedule(function() terminar(nil) end) -- no existe ese atajo
      elseif exacto then
        espera = vim.defer_fn(function() terminar(seq) end, vim.o.timeoutlen)
      end
      return "" -- la tecla no llega al menú del inicio
    end, ns_lider)
  end

  poner_espacio = function()
    vim.keymap.set("n", "<Space>", leer_lider, { buffer = buf, nowait = true, silent = true })
  end
  poner_espacio()

  local bloque, ancho, tam = nil, 0, ""
  local ns = vim.api.nvim_create_namespace("inicio")
  local timer = vim.uv.new_timer()

  local function cuadro()
    if not vim.api.nvim_buf_is_valid(buf) then return end
    local w = vim.fn.bufwinid(buf)
    if w == -1 then return end
    local W, H = vim.api.nvim_win_get_width(w), vim.api.nvim_win_get_height(w)

    local lienzo = {}
    for r = 1, H do lienzo[r] = vacias(W) end

    -- Fondo animado (lluvia, montañas, ciudad o zen)
    if FONDO.est.tam ~= W .. "x" .. H then FONDO.est = { t = 0, tam = W .. "x" .. H } end
    FONDO.est.t = FONDO.est.t + 1
    FONDOS[FONDO.nombre](lienzo, W, H, FONDO.est)

    -- Rehacer el bloque si cambió el tamaño de la ventana
    if tam ~= W .. "x" .. H then
      bloque, ancho = armar_bloque(W, H)
      tam = W .. "x" .. H
    end

    -- Hueco limpio y el bloque (logo + cards) en el centro
    local arriba = math.floor((H - #bloque) / 2)
    local izq = math.floor((W - ancho) / 2)
    for r = math.max(arriba, 1), math.min(arriba + #bloque + 1, H) do
      for col = math.max(izq - 1, 1), math.min(izq + ancho + 2, W) do lienzo[r][col] = VACIO end
    end
    for i, fila in ipairs(bloque) do
      local r = arriba + i
      if r >= 1 and r <= H then
        for k, cel in ipairs(fila) do
          local col = izq + k
          if col >= 1 and col <= W then lienzo[r][col] = cel end
        end
      end
    end

    -- Convertir a texto + colores
    local lineas, marcas = {}, {}
    for r = 1, H do
      local partes, byte, grupo, ini = {}, 0, nil, 0
      for col = 1, W do
        local cel = lienzo[r][col]
        if cel[2] ~= grupo then
          if grupo then table.insert(marcas, { r - 1, ini, byte, grupo }) end
          grupo, ini = cel[2], byte
        end
        partes[col] = cel[1]
        byte = byte + #cel[1]
      end
      if grupo then table.insert(marcas, { r - 1, ini, byte, grupo }) end
      lineas[r] = table.concat(partes)
    end
    vim.bo[buf].modifiable = true
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lineas)
    vim.bo[buf].modifiable = false
    pcall(vim.api.nvim_win_set_cursor, w, { 1, 0 })   -- el cursor no se queda en medio del dibujo
    vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
    for _, m in ipairs(marcas) do
      vim.api.nvim_buf_set_extmark(buf, ns, m[1], m[2], { end_col = m[3], hl_group = m[4] })
    end

    -- Neovim no repinta solo mientras escribes un comando (:) o mientras espera
    -- la segunda tecla de un atajo (después de Espacio). Forzamos el repintado
    -- en cada cuadro para que la lluvia no se congele.
    vim.cmd.redraw()
  end

  -- Si algo falla al dibujar, detener la animación y mostrar el error en pantalla
  -- (en vez de dejar el inicio en blanco)
  local function cuadro_seguro()
    local ok, err = pcall(cuadro)
    if ok or not vim.api.nvim_buf_is_valid(buf) then return end
    timer:stop()
    vim.bo[buf].modifiable = true
    vim.api.nvim_buf_set_lines(buf, 0, -1, false,
      vim.list_extend({ "", "  Error al dibujar el inicio:", "" }, vim.split("  " .. tostring(err), "\n")))
    vim.bo[buf].modifiable = false
  end
  timer:start(0, 80, vim.schedule_wrap(cuadro_seguro)) -- ~12 cuadros por segundo
  vim.api.nvim_create_autocmd("BufWipeout", {
    buffer = buf,
    once = true,
    callback = function()
      timer:stop()
      timer:close()
      vim.on_key(nil, ns_lider)   -- por si se cerró a media lectura de un atajo
      vim.o.showtabline = 2       -- regresa la barra de pestañas
    end,
  })
end

vim.api.nvim_create_autocmd("VimEnter", { callback = function() abrir_inicio(false) end })

-- Si la terminal cambia de tamaño (maximizar, dividir, pantalla completa),
-- reacomodar las ventanas y repintar todo para que no quede un hueco vacío
vim.api.nvim_create_autocmd("VimResized", {
  callback = function()
    vim.cmd("wincmd =")
    vim.cmd("redraw!")
  end,
})

map("n", "<leader>h", function() abrir_inicio(true) end, { desc = "Volver al inicio" })
map("n", "<leader>?", function() Snacks.picker.keymaps() end, { desc = "Ver todos los atajos" })
