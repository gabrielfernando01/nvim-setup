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
  "remark_ls",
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

-- ¡Esto es lo que faltaba! Sin vim.lsp.enable los servidores no arrancan.
vim.lsp.enable(servers)
