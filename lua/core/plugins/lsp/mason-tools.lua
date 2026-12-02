-- Herramientas de Mason que NO son servidores LSP.
-- mason-lspconfig sólo acepta nombres de servidores, así que prettier y stylua
-- (formateadores que usa conform.nvim) se declaran aquí. En un clon nuevo se
-- instalan automáticamente al arrancar Neovim.
require("mason-tool-installer").setup({
  ensure_installed = {
    "prettier",
    "stylua",
  },
  auto_update = false,
  run_on_start = true,
  start_delay = 3000,
  debounce_hours = 24,
})
