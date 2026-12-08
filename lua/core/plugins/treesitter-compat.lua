-- Parche de compatibilidad para nvim-treesitter (rama master) en Neovim >= 0.12
-- En 0.12 las directivas/predicados reciben match[id] como TSNode[] (lista), no TSNode.
-- Re-registramos solo las directivas que usan las queries instaladas.
-- Ref: vim.treesitter.query.add_directive (runtime/lua/vim/treesitter/query.lua)

if vim.fn.has("nvim-0.12") ~= 1 then
  return
end

local ok, query = pcall(require, "vim.treesitter.query")
if not ok then
  return
end

-- Helpers
local function first_node(list)
  -- match[id] puede ser TSNode[] o TSNode (compatibilidad hacia atrás)
  if type(list) == "table" and list[1] then
    return list[1]
  end
  return list
end

local aliases = {
  ex = "elixir",
  pl = "perl",
  sh = "bash",
  uxn = "uxntal",
  ts = "typescript",
}

local html_types = {
  ["importmap"] = "json",
  ["module"] = "javascript",
  ["application/ecmascript"] = "javascript",
  ["text/ecmascript"] = "javascript",
}

-- #set-lang-from-info-string!
-- Usado en: markdown (injections.scm), hurl
query.add_directive("set-lang-from-info-string!", function(match, _, bufnr, pred, metadata)
  local node = first_node(match[pred[2]])
  if not node then
    return
  end
  local alias = vim.treesitter.get_node_text(node, bufnr):lower()
  metadata["injection.language"] = vim.filetype.match({ filename = "a." .. alias })
    or aliases[alias]
    or alias
end, { force = true })

-- #set-lang-from-mimetype!
-- Usado en: html_tags (script type="module"), php
query.add_directive("set-lang-from-mimetype!", function(match, _, bufnr, pred, metadata)
  local node = first_node(match[pred[2]])
  if not node then
    return
  end
  local value = vim.treesitter.get_node_text(node, bufnr)
  metadata["injection.language"] = html_types[value]
    or vim.split(value, "/", {})[2]
    or value
end, { force = true })

-- #downcase!
-- Usado en: bash, ruby, php, hcl (heredoc end markers)
query.add_directive("downcase!", function(match, _, bufnr, pred, metadata)
  local id = pred[2]
  local node = first_node(match[id])
  if not node then
    return
  end
  local text = vim.treesitter.get_node_text(node, bufnr) or ""
  metadata[id] = metadata[id] or {}
  metadata[id].text = text:lower()
end, { force = true })
