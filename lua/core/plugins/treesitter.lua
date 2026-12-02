require('nvim-treesitter.configs').setup {
  -- Parsers necesarios para HTML/CSS/JS/Markdown + LaTeX
  ensure_installed = {
    "c", "lua", "java", "python", "rust", "ruby", "vim",
    "javascript", "typescript", "tsx", "css", "html", "json", "sql",
    "markdown", "markdown_inline", "latex", "bash", "yaml", "toml",
  },

  sync_install = false,
  auto_install = true,
  highlight = {
    enable = true,
  },
  indent = {
    enable = true,
  },
}
