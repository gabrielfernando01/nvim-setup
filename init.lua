-- Desactiva netrw ANTES de que cualquier plugin o filetype lo cargue
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

require("core.options")
require("core.keymaps")
require("core.lazy")
