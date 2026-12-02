#!/usr/bin/env bash
# Compila el parser de LaTeX para nvim-treesitter.
#
# Motivo: nvim-treesitter (rama master) pide generar el parser con el ABI de
# Neovim (15 en 0.11), pero algunas versiones del CLI tree-sitter sólo generan
# hasta ABI 14. Este script intenta el ABI de Neovim y, si falla, usa 14.
#
# Uso:
#   ./scripts/install-latex-parser.sh
#   PARSER_DIR=/ruta/alternativa ./scripts/install-latex-parser.sh
set -u

DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/nvim"
PARSER_DIR="${PARSER_DIR:-$DATA_DIR/lazy/nvim-treesitter/parser}"
GRAMMAR_URL="https://github.com/latex-lsp/tree-sitter-latex"

info() { printf '\n\033[1;34m==>\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m  ok\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m  aviso\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m  error\033[0m %s\n' "$*" >&2; exit 1; }

if [[ -f "$PARSER_DIR/latex.so" ]]; then
  ok "el parser latex ya está en $PARSER_DIR/latex.so"
  exit 0
fi

for t in git cc tree-sitter nvim; do
  command -v "$t" >/dev/null 2>&1 || die "falta $t; no se puede compilar el parser latex"
done

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

info "Descargando gramática de LaTeX"
git clone --depth 1 "$GRAMMAR_URL" "$tmp/grammar" >/dev/null 2>&1 \
  || die "no se pudo clonar $GRAMMAR_URL"

cd "$tmp/grammar" || die "no se pudo entrar en la gramática"

LANGVER="$(nvim --headless "+lua io.write(vim.treesitter.language_version)" +qa 2>/dev/null | tr -dc '0-9')"
[[ -n "$LANGVER" ]] || LANGVER=14

info "Generando parser (ABI $LANGVER)"
if ! tree-sitter generate --abi "$LANGVER" >/dev/null 2>&1; then
  warn "el CLI tree-sitter no soporta ABI $LANGVER; probando ABI 14"
  if ! tree-sitter generate --abi 14 >/dev/null 2>&1; then
    die "tree-sitter generate falló; actualiza el CLI tree-sitter"
  fi
fi

[[ -f src/parser.c ]] || die "no se generó src/parser.c"

info "Compilando latex.so"
mkdir -p "$PARSER_DIR"
if ! cc -shared -fPIC -O2 -I src -o "$PARSER_DIR/latex.so" src/parser.c src/scanner.c; then
  rm -f "$PARSER_DIR/latex.so"
  die "la compilación con cc falló"
fi

if LATEX_SO="$PARSER_DIR/latex.so" nvim --headless \
  "+lua local ok, err = pcall(vim.treesitter.language.add, 'latex', { path = vim.env.LATEX_SO }); if not ok then io.stderr:write(tostring(err)); os.exit(1) end" \
  +qa >/dev/null 2>&1; then
  ok "parser latex instalado en $PARSER_DIR/latex.so"
else
  warn "el parser se compiló pero Neovim no pudo cargarlo"
  exit 1
fi
