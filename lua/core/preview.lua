-- Vista previa de HTML/CSS/JS dentro de Neovim usando Carbonyl (modo bitmap)
-- y apoyo de w3m para una vista de texto.
--
-- Carbonyl no soporta CDP remoto (es single-target), así que la recarga al
-- guardar reinicia el panel conservando la ventana y el foco del editor.

local M = {}

M.zoom = 60 -- porcentaje; súbelo si quieres verlo más grande

local term_buf = nil
local preview_win = nil

local function find_html()
  local name = vim.api.nvim_buf_get_name(0)
  if name ~= "" and name:match("%.html?$") then
    return name
  end
  local dir = name ~= "" and vim.fs.dirname(name) or vim.fn.getcwd()
  for _ = 1, 6 do
    local candidate = dir .. "/index.html"
    if (vim.uv or vim.loop).fs_stat(candidate) then
      return candidate
    end
    local parent = vim.fs.dirname(dir)
    if parent == dir or parent == nil then
      break
    end
    dir = parent
  end
  return nil
end

local function notify(msg, level)
  vim.notify(msg, level or vim.log.levels.INFO)
end

local function ensure_win()
  if preview_win and vim.api.nvim_win_is_valid(preview_win) then
    return preview_win
  end
  local prev = vim.api.nvim_get_current_win()
  vim.cmd("botright split")
  vim.cmd("resize 20")
  preview_win = vim.api.nvim_get_current_win()
  vim.api.nvim_set_current_win(prev)
  return preview_win
end

local function start(file, focus)
  local win = ensure_win()
  local old = term_buf
  local cmd = string.format(
    "carbonyl --bitmap --no-sandbox --zoom %d %s",
    M.zoom,
    vim.fn.shellescape(vim.uri_from_fname(file))
  )

  vim.api.nvim_win_call(win, function()
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_win_set_buf(win, buf)
    vim.fn.termopen(cmd, { cwd = vim.fs.dirname(file) })
    term_buf = vim.api.nvim_get_current_buf()
  end)

  if old and vim.api.nvim_buf_is_valid(old) then
    vim.api.nvim_buf_delete(old, { force = true })
  end

  if focus then
    vim.api.nvim_set_current_win(win)
    vim.cmd("startinsert")
  end
end

function M.carbonyl()
  local file = find_html()
  if not file then
    notify("Abre un .html o ponte en una carpeta con index.html", vim.log.levels.WARN)
    return
  end
  if vim.fn.executable("carbonyl") ~= 1 then
    notify("carbonyl no está en el PATH (~/.local/bin)", vim.log.levels.ERROR)
    return
  end
  start(file, true)
  notify("Carbonyl: " .. vim.fn.fnamemodify(file, ":t") .. " (Ctrl-\\ Ctrl-n sale del terminal)")
end

function M.reload()
  if not (preview_win and vim.api.nvim_win_is_valid(preview_win)) then
    return
  end
  local file = find_html()
  if file then
    start(file, false)
  end
end

function M.close()
  if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
    vim.api.nvim_buf_delete(term_buf, { force = true })
  end
  if preview_win and vim.api.nvim_win_is_valid(preview_win) then
    vim.api.nvim_win_close(preview_win, true)
  end
  term_buf = nil
  preview_win = nil
end

function M.w3m()
  local file = find_html()
  if not file then
    notify("Abre un .html o ponte en una carpeta con index.html", vim.log.levels.WARN)
    return
  end
  local width = math.max(60, vim.o.columns - 6)
  local out = vim.fn.system({ "w3m", "-dump", "-cols", tostring(width), file })
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(out, "\n"))
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].filetype = "w3m"
  vim.cmd("botright split")
  vim.api.nvim_win_set_buf(0, buf)
  vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = buf, desc = "Cerrar vista w3m" })
end

-- Recarga automática al guardar
vim.api.nvim_create_autocmd("BufWritePost", {
  group = vim.api.nvim_create_augroup("CarbonylPreview", { clear = true }),
  pattern = { "*.html", "*.htm", "*.css", "*.js" },
  callback = function()
    M.reload()
  end,
})

return M
