local mason_status, mason = pcall(require, "mason")
if not mason_status then
  return
end

local mason_lspconfig_status, mason_lspconfig = pcall(require, "mason-lspconfig")
if not mason_lspconfig_status then
  return
end

mason.setup({
  ui = { border = "rounded" },
})

-- Herramientas: servidores LSP + formateadores
mason_lspconfig.setup({
  ensure_installed = {
    "lua_ls",
    "html",
    "cssls",
    "ts_ls",
    "jsonls",
    "marksman",
    "texlab",
    "remark_ls",
    "harper_ls",
    "tailwindcss",
    "rust_analyzer",
    "pyright",
    "lemminx",
    "dockerls",
    "bashls",
    "prettier",
    "stylua",
  },
  automatic_installation = true,
  -- No habilitar automáticamente todos los servidores instalados:
  -- la lista de vim.lsp.enable está en lspconfig.lua
  automatic_enable = false,
})
