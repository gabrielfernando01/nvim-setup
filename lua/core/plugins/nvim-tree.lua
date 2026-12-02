-- nvim-tree: explorador lateral
-- (netrw se desactiva en init.lua, antes de que se cargue nada)
require("nvim-tree").setup({
  view = {
    width = 32,
    side = "left",
  },
  renderer = {
    group_empty = true,
    highlight_git = true,
    icons = { show = { git = true, folder = true, file = true, folder_arrow = true } },
  },
  actions = {
    open_file = { quit_on_open = false, resize_window = false },
  },
  git = { enable = true },
})

vim.keymap.set("n", "<c-n>", ":NvimTreeFindFileToggle<CR>")

-- Guarda el ancho que elijas arrastrando el separador, para que no se
-- restablezca a 32 al cerrar y abrir el árbol.
vim.api.nvim_create_autocmd("WinResized", {
  callback = function()
    local ok, view_state = pcall(require, "nvim-tree.view-state")
    if not ok then
      return
    end
    for _, win in ipairs(vim.v.event.windows or {}) do
      local buf = vim.api.nvim_win_get_buf(win)
      if vim.bo[buf].filetype == "NvimTree" then
        view_state.Active.width = vim.api.nvim_win_get_width(win)
      end
    end
  end,
})
