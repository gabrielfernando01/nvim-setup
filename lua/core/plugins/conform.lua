require("conform").setup({
  formatters_by_ft = {
    html = { "prettier" },
    css = { "prettier" },
    scss = { "prettier" },
    javascript = { "prettier" },
    typescript = { "prettier" },
    javascriptreact = { "prettier" },
    typescriptreact = { "prettier" },
    json = { "prettier" },
    yaml = { "prettier" },
    markdown = { "prettier" },
    lua = { "stylua" },
  },
  -- Formatear al guardar SÓLO código. Markdown queda manual (<leader>fm)
  -- para no reescribir el contenido del curso en cada guardado.
  format_on_save = function(bufnr)
    local ft = vim.bo[bufnr].filetype
    if ft == "markdown" then
      return nil
    end
    return { timeout_ms = 2000, lsp_format = "fallback" }
  end,
})
