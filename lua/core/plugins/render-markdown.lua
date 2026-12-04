local utftex_safe = vim.fn.stdpath("config") .. "/scripts/utftex-safe"

require("render-markdown").setup({
  heading = {
    sign = false,
    icons = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " },
    position = "overlay",
  },
  code = {
    sign = false,
    style = "full",
    position = "left",
  },
  bullet = {
    icons = { "●", "○", "◆", "◇" },
  },
  checkbox = {
    enabled = true,
  },
  quote = {
    icon = "▋",
  },
  pipe_table = {
    enabled = true,
  },
  link = {
    enabled = true,
  },
  -- Fórmulas LaTeX -> Unicode con utftex-safe (wrapper de utftex)
  latex = {
    enabled = true,
    -- utftex-safe reescribe operadores que utftex no conoce (\sup, \inf, ...)
    -- como \operatorname{...}; utftex queda como respaldo.
    converter = { utftex_safe, "utftex" },
    inline = true,
    block = true,
  },
})
