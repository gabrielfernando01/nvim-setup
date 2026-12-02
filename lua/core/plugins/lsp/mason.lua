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

-- Servidores LSP (mason-lspconfig sólo acepta nombres de servidores).
-- Los formateadores NO van aquí: prettier y stylua se instalan aparte con
--   :MasonInstall prettier stylua
-- (ya están instalados en este equipo).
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
  },
  automatic_installation = true,
  -- No habilitar automáticamente todos los servidores instalados:
  -- la lista de vim.lsp.enable está en lspconfig.lua
  automatic_enable = false,
})
