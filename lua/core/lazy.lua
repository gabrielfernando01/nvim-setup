-- Gestor de plugins: lazy.nvim
-- Migrado desde packer.nvim (archivado). Mismos plugins, misma config,
-- sólo cambia el gestor. Todos se cargan al inicio (eager) para conservar
-- el comportamiento anterior; más adelante se puede lazy-load si hace falta.

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local out = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "No se pudo instalar lazy.nvim:\n" .. out, "ErrorMsg" },
    }, true, {})
  end
end
vim.opt.rtp:prepend(lazypath)

local function cfg(mod)
  return function()
    require(mod)
  end
end

require("lazy").setup({
  -- Tema y barra de estado
  { "folke/tokyonight.nvim", config = cfg("core.plugins.theme") },
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = cfg("core.plugins.lualine"),
  },

  -- Pestañas de buffers clicables
  {
    "akinsho/bufferline.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = cfg("core.plugins.bufferline"),
  },

  -- Ayuda de atajos
  { "folke/which-key.nvim", config = cfg("core.plugins.whichkey") },

  -- GitHub Copilot (se conserva; requiere :Copilot setup si no está logueado)
  { "github/copilot.vim" },

  -- Explorador de archivos
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = cfg("core.plugins.nvim-tree"),
  },

  -- Tree-sitter (rama master: es la que mantiene la API configs/setup)
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "master",
    build = ":TSUpdate",
    config = cfg("core.plugins.treesitter"),
  },
  {
    "windwp/nvim-ts-autotag",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = cfg("core.plugins.autotag"),
  },

  -- Edición
  {
    "windwp/nvim-autopairs",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = cfg("core.plugins.autopairs"),
  },

  -- Completado
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "hrsh7th/cmp-nvim-lsp",
      "saadparwaiz1/cmp_luasnip",
      "L3MON4D3/LuaSnip",
      "rafamadriz/friendly-snippets",
      "onsails/lspkind.nvim",
    },
    config = cfg("core.plugins.lsp.nvim-cmp"),
  },

  -- LSP
  {
    "williamboman/mason.nvim",
    dependencies = { "williamboman/mason-lspconfig.nvim", "neovim/nvim-lspconfig" },
    config = cfg("core.plugins.lsp.mason"),
  },
  -- Herramientas que no son servidores LSP (formateadores): se instalan solas
  -- en un clon nuevo. mason-lspconfig sólo acepta servidores, de ahí separarlo.
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "williamboman/mason.nvim" },
    config = cfg("core.plugins.lsp.mason-tools"),
  },
  {
    "neovim/nvim-lspconfig",
    dependencies = { "hrsh7th/cmp-nvim-lsp", "williamboman/mason.nvim" },
    config = cfg("core.plugins.lsp.lspconfig"),
  },
  {
    "glepnir/lspsaga.nvim",
    branch = "main",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    config = cfg("core.plugins.lsp.lspsaga"),
  },

  -- Vista previa de Markdown dentro del buffer
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    ft = { "markdown" },
    config = cfg("core.plugins.render-markdown"),
  },

  -- Vista previa de Markdown en el navegador (KaTeX)
  {
    "iamcco/markdown-preview.nvim",
    cmd = { "MarkdownPreview", "MarkdownPreviewStop", "MarkdownPreviewToggle" },
    ft = { "markdown" },
    build = "cd app && ./install.sh",
    init = function()
      vim.g.mkdp_auto_close = 0
      vim.g.mkdp_theme = "dark"
      vim.g.mkdp_filetypes = { "markdown" }
      vim.g.mkdp_preview_options = {
        katex = {},
        mkit = {},
        uml = {},
        maid = {},
        disable_sync_scroll = 0,
        sync_scroll_type = "middle",
        hide_yaml_meta = 1,
        sequence_diagrams = {},
        flowchart_diagrams = {},
        content_editable = false,
        disable_filename = 0,
        toc = {},
      }
    end,
  },

  -- Formateo al guardar
  { "stevearc/conform.nvim", config = cfg("core.plugins.conform") },

  -- Buscador de archivos y texto
  {
    "nvim-telescope/telescope.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
    },
    config = cfg("core.plugins.telescope"),
  },

  -- Git
  { "lewis6991/gitsigns.nvim", config = cfg("core.plugins.gitsigns") },

  -- Terminal integrada
  { "akinsho/toggleterm.nvim", config = cfg("core.plugins.toggleterm") },
}, {
  install = { colorscheme = { "tokyonight" } },
  checker = { enabled = false },
  change_detection = { notify = false },
  ui = { border = "rounded" },
})
