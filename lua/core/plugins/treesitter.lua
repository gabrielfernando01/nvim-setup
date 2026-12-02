-- Carga directivas/predicados de nvim-treesitter (p.ej. #set-lang-from-info-string!)
-- Neovim 0.11.5+ lo trae builtin, pero 0.11.1 no; sin esto falla al abrir markdown.
pcall(require, "nvim-treesitter.query_predicates")

require('nvim-treesitter.configs').setup {
  -- Parsers necesarios para HTML/CSS/JS/Markdown + LaTeX
  ensure_installed = {
    "c", "lua", "java", "python", "rust", "ruby", "vim",
    "javascript", "typescript", "tsx", "css", "html", "json", "sql",
    -- latex se compila aparte con scripts/install-latex-parser.sh: el CLI
    -- tree-sitter 0.24 no puede generar el ABI 15 que pide Neovim 0.11.
    "markdown", "markdown_inline", "bash", "yaml", "toml",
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
