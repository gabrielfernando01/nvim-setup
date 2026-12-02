-- Opciones nuevas (las que ya existían siguen en core/keymaps.lua)

-- Ratón tipo VS Code: clic, arrastre de splits, rueda y selección
vim.opt.mouse = "a"
vim.opt.mousemodel = "popup" -- clic derecho = menú contextual (si la terminal lo permite)
vim.opt.mousetime = 300

vim.opt.termguicolors = true

-- Comodidad general
vim.opt.signcolumn = "yes"
vim.opt.updatetime = 300
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8
vim.opt.wrap = true
vim.opt.linebreak = true
vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.incsearch = true
vim.opt.confirm = true

-- Flotantes con borde (nvim 0.11)
vim.opt.winborder = "rounded"

-- Terminal integrada con shell interactivo
vim.opt.shell = vim.env.SHELL or "/bin/bash"
