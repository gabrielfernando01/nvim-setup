require("toggleterm").setup({
  size = function(term)
    if term.direction == "horizontal" then
      return 15
    elseif term.direction == "vertical" then
      return vim.o.columns * 0.4
    end
  end,
  open_mapping = nil,
  shade_terminals = false,
  start_in_insert = true,
  persist_size = true,
  direction = "horizontal",
  close_on_exit = true,
  shell = vim.o.shell,
})

-- Salir del modo terminal con Esc
vim.keymap.set("t", "<Esc>", "<C-\\><C-n>", { desc = "Salir de modo terminal" })
vim.keymap.set("t", "jk", "<C-\\><C-n>", { desc = "Salir de modo terminal" })
