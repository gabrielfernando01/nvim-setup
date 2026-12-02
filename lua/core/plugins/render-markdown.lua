require("render-markdown").setup({
  heading = {
    sign = false,
    icons = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " },
    position = "overlay",
  },
  code = {
    sign = false,
    style = "full",
    position = "inline",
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
  table = {
    enabled = true,
  },
  link = {
    enabled = true,
  },
  -- Fórmulas LaTeX -> Unicode con utftex (instalado en ~/.local/bin)
  latex = {
    enabled = true,
    converter = { "utftex", "latex2text" },
    inline = true,
    block = true,
  },
})
