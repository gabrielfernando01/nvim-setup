local ok, saga = pcall(require, "lspsaga")
if not ok then
  return
end

-- Configuración mínima y válida para lspsaga 3.x (la anterior era de la 2.x
-- y además tenía una tabla mal cerrada).
saga.setup({})
