vim.g.mapleader = " "

vim.o.relativenumber = true
vim.o.number = true

vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.clipboard = 'unnamed'

-- This keybinding uses jk as the escape key to exit a mode
vim.api.nvim_set_keymap("i", "jk", "<ESC>", {noremap = true})

-- This keymap clears search
vim.keymap.set("n", "<leader>h", ":nohlsearch<CR>")

-- ============================================================
-- Atajos nuevos (estilo VS Code)
-- ============================================================

-- Guardar
vim.keymap.set({ "n", "i", "v" }, "<C-s>", "<cmd>w<CR>", { desc = "Guardar archivo" })

-- Moverse entre splits
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Split izquierda" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Split abajo" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Split arriba" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Split derecha" })

-- Explorador de archivos
vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "Explorador de archivos" })

-- Buffers (pestañas)
vim.keymap.set("n", "]b", "<cmd>BufferLineCycleNext<CR>", { desc = "Buffer siguiente" })
vim.keymap.set("n", "[b", "<cmd>BufferLineCyclePrev<CR>", { desc = "Buffer anterior" })
vim.keymap.set("n", "<leader>bd", "<cmd>bdelete<CR>", { desc = "Cerrar buffer" })
vim.keymap.set("n", "<leader>bo", "<cmd>BufferLineCloseOthers<CR>", { desc = "Cerrar los demás buffers" })

-- Buscador (Telescope)
vim.keymap.set("n", "<leader>ff", "<cmd>Telescope find_files<CR>", { desc = "Buscar archivos" })
vim.keymap.set("n", "<leader>fg", "<cmd>Telescope live_grep<CR>", { desc = "Buscar texto (grep)" })
vim.keymap.set("n", "<leader>fb", "<cmd>Telescope buffers<CR>", { desc = "Buscar en buffers" })
vim.keymap.set("n", "<leader>fh", "<cmd>Telescope help_tags<CR>", { desc = "Ayuda" })

-- Markdown renderizado dentro del buffer
vim.keymap.set("n", "<leader>um", "<cmd>RenderMarkdown toggle<CR>", { desc = "Markdown render on/off (buffer)" })

-- Markdown preview en el navegador (KaTeX)
vim.keymap.set("n", "<leader>mp", function()
  if vim.bo.filetype == "markdown" then
    vim.cmd("MarkdownPreviewToggle")
  else
    vim.notify("Abre un archivo Markdown para la vista previa", vim.log.levels.WARN)
  end
end, { desc = "Markdown preview (navegador)" })

-- Formateo
vim.keymap.set({ "n", "v" }, "<leader>fm", function()
  require("conform").format({ async = true, lsp_format = "fallback" })
end, { desc = "Formatear archivo" })

-- Terminal integrada
vim.keymap.set("n", "<leader>tt", "<cmd>ToggleTerm<CR>", { desc = "Terminal (split)" })
vim.keymap.set("n", "<leader>tf", "<cmd>ToggleTerm direction=float<CR>", { desc = "Terminal flotante" })

-- Vista previa HTML (Carbonyl / w3m)
vim.keymap.set("n", "<leader>p", function() require("core.preview").carbonyl() end, { desc = "Preview HTML (Carbonyl)" })
vim.keymap.set("n", "<leader>P", function() require("core.preview").close() end, { desc = "Cerrar preview HTML" })
vim.keymap.set("n", "<leader>mw", function() require("core.preview").w3m() end, { desc = "Preview texto (w3m)" })

-- Imágenes referenciadas en HTML/Markdown
vim.keymap.set("n", "<leader>ip", function() require("core.images").preview() end, { desc = "Preview imagen + dimensiones (chafa)" })
vim.keymap.set("n", "<leader>ii", function() require("core.images").info() end, { desc = "Sólo comprobar ruta y dimensiones" })
vim.keymap.set("n", "<leader>io", function() require("core.images").open_gui() end, { desc = "Abrir imagen en Gwenview" })
vim.keymap.set("n", "<leader>iP", function() require("core.images").open_sixel() end, { desc = "Abrir imagen en xterm (Sixel)" })

-- Renombrar archivo (sustituye :TypescriptRenameFile)
vim.keymap.set("n", "<leader>rf", function()
  local old = vim.api.nvim_buf_get_name(0)
  vim.ui.input({ prompt = "Nuevo nombre: ", default = old }, function(new)
    if new and new ~= "" and new ~= old then
      vim.cmd("saveas " .. vim.fn.fnameescape(new))
      os.remove(old)
    end
  end)
end, { desc = "Renombrar archivo" })
