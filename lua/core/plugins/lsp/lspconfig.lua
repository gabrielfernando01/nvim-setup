-- LSP con la API moderna de Neovim 0.11: vim.lsp.config + vim.lsp.enable
-- (antes sólo se registraban los configs y nunca se habilitaban: el LSP no arrancaba)

local ok_cmp, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
if not ok_cmp then
  return
end

local keymap = vim.keymap

local on_attach = function(client, bufnr)
  local opts = { noremap = true, silent = true, buffer = bufnr }

  keymap.set("n", "gf", "<cmd>Lspsaga finder<CR>", opts)
  keymap.set("n", "gD", "<cmd>lua vim.lsp.buf.declaration()<CR>", opts)
  keymap.set("n", "gd", "<cmd>Lspsaga peek_definition<CR>", opts)
  keymap.set("n", "gi", "<cmd>lua vim.lsp.buf.implementation()<CR>", opts)
  keymap.set("n", "<leader>ca", "<cmd>Lspsaga code_action<CR>", opts)
  keymap.set("n", "<leader>rn", "<cmd>Lspsaga rename<CR>", opts)
  keymap.set("n", "<leader>d", "<cmd>Lspsaga show_line_diagnostics<CR>", opts)
  keymap.set("n", "[d", "<cmd>Lspsaga diagnostic_jump_prev<CR>", opts)
  keymap.set("n", "]d", "<cmd>Lspsaga diagnostic_jump_next<CR>", opts)
  keymap.set("n", "K", "<cmd>Lspsaga hover_doc<CR>", opts)
end

local capabilities = cmp_nvim_lsp.default_capabilities()

local base = {
  capabilities = capabilities,
  on_attach = on_attach,
}

local servers = {
  "html",
  "cssls",
  "ts_ls",
  "jsonls",
  "lua_ls",
  "marksman",
  "texlab",
  -- "remark_ls", -- desactivado: crash en unified-language-server (raw null en getConfiguration)
  -- "harper_ls", -- corrector de inglés: se desactiva para contenido en español
  "tailwindcss",
  "rust_analyzer",
  "pyright",
  "lemminx",
  "dockerls",
  "bashls",
}

for _, name in ipairs(servers) do
  vim.lsp.config(name, base)
end

-- Ajustes concretos
vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      diagnostics = { globals = { "vim" } },
      workspace = { checkThirdParty = false },
      telemetry = { enable = false },
    },
  },
})

vim.lsp.config("ts_ls", {
  settings = {
    typescript = { format = { enable = false } },
    javascript = { format = { enable = false } },
  },
})

-- Tailwind en markdown/mdx genera ruido y warnings si el servidor no está instalado.
-- Se excluyen esos filetypes; el resto mantiene los defaults de nvim-lspconfig.
vim.lsp.config("tailwindcss", {
  filetypes = {
    "aspnetcorerazor",
    "astro",
    "astro-markdown",
    "blade",
    "clojure",
    "django-html",
    "htmldjango",
    "edge",
    "eelixir",
    "elixir",
    "ejs",
    "erb",
    "eruby",
    "gohtml",
    "gohtmltmpl",
    "haml",
    "handlebars",
    "hbs",
    "html",
    "htmlangular",
    "html-eex",
    "heex",
    "jade",
    "leaf",
    "liquid",
    "mustache",
    "njk",
    "nunjucks",
    "php",
    "razor",
    "slim",
    "twig",
    "css",
    "less",
    "postcss",
    "sass",
    "scss",
    "stylus",
    "sugarss",
    "javascript",
    "javascriptreact",
    "reason",
    "rescript",
    "typescript",
    "typescriptreact",
    "vue",
    "svelte",
    "templ",
  },
})

-- ¡Esto es lo que faltaba! Sin vim.lsp.enable los servidores no arrancan.
vim.lsp.enable(servers)
