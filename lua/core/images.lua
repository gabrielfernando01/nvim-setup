-- Vista previa de imágenes referenciadas en HTML/Markdown.
-- Pensado para comprobar que un <img src="..."> apunta al archivo correcto
-- y ver sus dimensiones, sin necesidad de alta definición.

local M = {}

local image_exts = {
  png = true, jpg = true, jpeg = true, gif = true, webp = true,
  bmp = true, tif = true, tiff = true, svg = true, ico = true, avif = true,
}

local function is_image(path)
  local ext = path:lower():match("%.([%w]+)$")
  return ext ~= nil and image_exts[ext] == true
end

local function notify(msg, hl)
  vim.api.nvim_echo({ { msg, hl or "None" } }, true, {})
end

-- Extrae rutas de imagen de una línea con su columna (1-based).
-- Soporta: <img src="..."> y markdown ![alt](ruta) / ![alt](<ruta con espacios>)
local function parse_line(line)
  local matches = {}

  -- <img ... src="...">
  local search = 1
  while true do
    local ts, te, tag = line:find("(<img[^>]*>)", search)
    if not ts then
      break
    end
    local src = tag:match('src%s*=%s*["\']([^"\']+)["\']')
    if src then
      table.insert(matches, {
        src = src,
        col = ts,
        attrs = {
          width = tag:match('width%s*=%s*["\']?([%d%.]+)'),
          height = tag:match('height%s*=%s*["\']?([%d%.]+)'),
        },
      })
    end
    search = te + 1
  end

  -- Markdown: ![alt](<path con espacios>) o ![alt](path "title")
  search = 1
  while true do
    local ms, me, inner = line:find("!%[[^%]]*%]%((.-)%)", search)
    if not ms then
      break
    end
    local src = inner:match("^%s*<([^>]+)>") -- <path con espacios>
    if not src then
      src = inner:match("^%s*(%S+)") -- path (posible title después)
    end
    if src then
      table.insert(matches, { src = src, col = ms, attrs = {} })
    end
    search = me + 1
  end

  table.sort(matches, function(a, b)
    return a.col < b.col
  end)
  return matches
end

local function clean_src(src)
  src = src:gsub("^file://", "")
  src = src:gsub("[?#].*$", "")
  if src:find("%%") then
    local ok, decoded = pcall(vim.uri_decode, src)
    if ok then
      src = decoded
    end
  end
  return src
end

local function resolve(path)
  path = clean_src(path)
  if path:match("^~") then
    return vim.fs.normalize(vim.fn.expand(path))
  end
  if path:match("^/") then
    return vim.fs.normalize(path)
  end
  local name = vim.api.nvim_buf_get_name(0)
  local base = name ~= "" and vim.fs.dirname(name) or vim.fn.getcwd()
  return vim.fs.normalize(base .. "/" .. path)
end

local function pick_closest(matches, col)
  if #matches == 0 then
    return nil
  end
  local best, best_dist
  for _, m in ipairs(matches) do
    local dist = math.abs(m.col - col)
    if not best_dist or dist < best_dist then
      best, best_dist = m, dist
    end
  end
  return best
end

-- Escanea todo el buffer para encontrar imágenes, incluyendo <img> multilínea.
-- Devuelve matches con row (1-based), col (1-based en su línea), src, attrs.
local function scan_buffer(lines)
  local matches = {}
  local seen = {} -- evita duplicados por row+src

  local function add(row, col, src, attrs)
    local key = row .. "\0" .. src .. "\0" .. col
    if seen[key] then
      return
    end
    seen[key] = true
    table.insert(matches, { row = row, col = col, src = src, attrs = attrs or {} })
  end

  -- Markdown por línea (normalmente single-line)
  for i, line in ipairs(lines) do
    for _, m in ipairs(parse_line(line)) do
      -- parse_line ya captura markdown; los img single-line también
      if not line:sub(m.col, m.col + 3):lower():match("^<img") then
        add(i, m.col, m.src, m.attrs)
      end
    end
  end

  -- <img ...> tags, incluyendo multilínea: buscar en texto unido
  local text = table.concat(lines, "\n")
  -- mapa de offset (1-based en text) -> row
  local line_starts = { 1 }
  for i = 1, #lines do
    line_starts[i + 1] = line_starts[i] + #lines[i] + 1
  end
  local function offset_to_row(off)
    local lo, hi = 1, #lines
    while lo < hi do
      local mid = math.floor((lo + hi + 1) / 2)
      if line_starts[mid] <= off then
        lo = mid
      else
        hi = mid - 1
      end
    end
    return lo, off - line_starts[lo] + 1
  end

  local search = 1
  while true do
    local ts, te, tag = text:find("(<img%s[^>]*>)", search)
    if not ts then
      break
    end
    local src = tag:match('src%s*=%s*["\']([^"\']+)["\']')
    if src then
      local row, col = offset_to_row(ts)
      add(row, col, src, {
        width = tag:match('width%s*=%s*["\']?([%d%.]+)'),
        height = tag:match('height%s*=%s*["\']?([%d%.]+)'),
      })
    end
    search = te + 1
  end

  -- También capturar <img que no cierra en la misma "palabra" por formato raro no aplica;
  -- el patrón [^>]*> ya cruza líneas en Lua? No: [^>] incluye \n en Lua. Sí.
  return matches
end

-- Devuelve la ruta de la imagen "bajo el cursor" (o la más cercana).
local function find_image()
  -- nvim-tree: nodo seleccionado
  if vim.bo.filetype == "NvimTree" then
    local ok, api = pcall(require, "nvim-tree.api")
    if ok then
      local node = api.tree.get_node_under_cursor()
      if node and node.absolute_path and is_image(node.absolute_path) then
        return node.absolute_path, {}
      end
    end
  end

  -- el propio archivo abierto es una imagen
  local name = vim.api.nvim_buf_get_name(0)
  if name ~= "" and is_image(name) and vim.uv.fs_stat(name) then
    return name, {}
  end

  local cursor = vim.api.nvim_win_get_cursor(0)
  local row, col = cursor[1], cursor[2] + 1 -- col 1-based
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local all = scan_buffer(lines)

  if #all == 0 then
    return nil
  end

  -- Preferir matches en la línea actual (más cercano a columna)
  local current_line_matches = {}
  for _, m in ipairs(all) do
    if m.row == row then
      table.insert(current_line_matches, m)
    end
  end
  local current = pick_closest(current_line_matches, col)
  if current then
    return resolve(current.src), current.attrs
  end

  -- Si el cursor está dentro de un <img> multilínea, el row del match es la línea
  -- de apertura; comprobar si el cursor está entre row de inicio y la línea con ">"
  for _, m in ipairs(all) do
    if m.row <= row then
      -- buscar cierre del tag desde m.row
      local found_close = false
      for j = m.row, math.min(#lines, m.row + 20) do
        if lines[j]:find(">") then
          if row <= j then
            return resolve(m.src), m.attrs
          end
          found_close = true
          break
        end
      end
      if not found_close and row <= m.row + 20 then
        -- tag sin cierre claro, pero cerca
      end
    end
  end

  -- Fallback: el más cercano por distancia de línea (y columna como desempate)
  local best, best_dist, best_col_dist
  for _, m in ipairs(all) do
    local dist = math.abs(m.row - row)
    local col_dist = math.abs(m.col - col)
    if not best_dist or dist < best_dist or (dist == best_dist and col_dist < (best_col_dist or math.huge)) then
      best, best_dist, best_col_dist = m, dist, col_dist
    end
  end
  if best then
    return resolve(best.src), best.attrs
  end
  return nil
end

-- Dimensiones: raster con `file`, SVG leyendo width/height o viewBox
local function dimensions(path)
  local out = vim.fn.system({ "file", "-b", path })
  local w, h = out:match("(%d+)%s*x%s*(%d+)")
  if w and h then
    return tonumber(w), tonumber(h)
  end

  local f = io.open(path, "r")
  if not f then
    return nil
  end
  local head = f:read(8192) or ""
  f:close()

  local sw = head:match('width%s*=%s*["\']([%d%.]+)')
  local sh = head:match('height%s*=%s*["\']([%d%.]+)')
  if sw and sh then
    return tonumber(sw), tonumber(sh)
  end
  local vb = head:match('viewBox%s*=%s*["\']([^"\']+)')
  if vb then
    local vw, vh = vb:match("[-%d%.]+%s+[-%d%.]+%s+([%d%.]+)%s+([%d%.]+)")
    if vw and vh then
      return tonumber(vw), tonumber(vh)
    end
  end
  return nil
end

-- Archivos parecidos en la misma carpeta, para cuando el nombre está mal
local function suggestions(path)
  local dir = vim.fs.dirname(path)
  local target = vim.fs.basename(path):lower()
  local stem = target:gsub("%.[^%.]+$", "")
  local handle = vim.uv.fs_scandir(dir)
  if not handle then
    return {}
  end

  local scored = {}
  while true do
    local name, typ = vim.uv.fs_scandir_next(handle)
    if not name then
      break
    end
    if typ ~= "directory" and is_image(name) then
      local nl = name:lower()
      local nstem = nl:gsub("%.[^%.]+$", "")
      local score = 0
      if nl:find(stem, 1, true) or stem:find(nstem, 1, true) then
        score = 2
      else
        local common = 0
        for i = 1, math.min(#nl, #stem) do
          if nl:sub(i, i) == stem:sub(i, i) then
            common = common + 1
          else
            break
          end
        end
        if common >= 4 then
          score = 1
        end
      end
      if score > 0 then
        scored[#scored + 1] = { name = name, score = score }
      end
    end
  end

  table.sort(scored, function(a, b)
    if a.score ~= b.score then
      return a.score > b.score
    end
    return a.name < b.name
  end)

  local result = {}
  for i = 1, math.min(3, #scored) do
    result[i] = scored[i].name
  end
  return result
end

-- Comprueba ruta + dimensiones. Devuelve path, ancho, alto.
function M.info()
  local path, attrs = find_image()
  if not path then
    notify("No encontré una imagen aquí (busco <img src=\"...\"> o ![](ruta))", "WarningMsg")
    return nil
  end

  if not vim.uv.fs_stat(path) then
    local msg = "NO EXISTE: " .. path
    local sug = suggestions(path)
    if #sug > 0 then
      msg = msg .. "   ¿Querías: " .. table.concat(sug, ", ") .. "?"
    end
    notify(msg, "ErrorMsg")
    return nil
  end

  local w, h = dimensions(path)
  local msg = vim.fs.basename(path)
  if w and h then
    msg = msg .. string.format("  %d×%d px", w, h)
  else
    msg = msg .. "  (dimensiones desconocidas)"
  end

  if attrs and (attrs.width or attrs.height) then
    msg = msg .. "   | HTML:"
    if attrs.width then
      msg = msg .. " width=" .. attrs.width
    end
    if attrs.height then
      msg = msg .. " height=" .. attrs.height
    end
    if w and h and attrs.width and attrs.height then
      local ar_img = w / h
      local ar_attr = tonumber(attrs.width) / tonumber(attrs.height)
      if math.abs(ar_img - ar_attr) > 0.05 then
        msg = msg .. "  (¡proporción distinta!)"
      end
    end
  end

  notify(msg, "None")
  return path, w, h
end

-- Vista previa en un split con chafa (bloques de color, funciona en Tilix)
function M.preview()
  local path = M.info()
  if not path then
    return
  end
  if vim.fn.executable("chafa") ~= 1 then
    notify("chafa no está instalado", "ErrorMsg")
    return
  end

  local height = math.max(12, math.floor(vim.o.lines * 0.55))
  vim.cmd("botright split")
  vim.cmd("resize " .. height)
  vim.fn.termopen(string.format("chafa -f symbols --animate off --clear %s", vim.fn.shellescape(path)))
  local buf = vim.api.nvim_get_current_buf()
  vim.bo[buf].filetype = "chafa"
  vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = buf, desc = "Cerrar imagen" })
  vim.keymap.set("t", "q", "<C-\\><C-n><cmd>close<CR>", { buffer = buf, desc = "Cerrar imagen" })
end

-- Abrir en el visor del sistema (Gwenview), a tamaño real
function M.open_gui()
  local path = M.info()
  if path then
    vim.fn.jobstart({ "xdg-open", path }, { detach = true })
  end
end

-- Abrir en una ventana xterm con Sixel (píxeles reales)
function M.open_sixel()
  local path = M.info()
  if not path then
    return
  end
  vim.fn.jobstart({
    "xterm", "-ti", "vt340", "-hold", "-e",
    "sh", "-c", 'img2sixel "$1"', "sh", path,
  }, { detach = true })
end

return M
