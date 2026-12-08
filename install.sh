#!/usr/bin/env bash
# Instalador de nvim-setup. No usa sudo.
#
#   ./install.sh            Neovim + plugins + formateadores + comprobaciones
#   ./install.sh --extras   además: Nerd Font, Carbonyl y utftex
#
# Neovim 0.12.7 se instala/actualiza desde el tarball oficial si hace falta.
# Todo lo que instala queda en ~/.local y ~/.local/share/nvim.
set -u

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
BIN_DIR="${HOME}/.local/bin"
OPT_DIR="${HOME}/.local/opt"
FONT_DIR="${HOME}/.local/share/fonts/JetBrainsMonoNerd"
WITH_EXTRAS=0

# Lo que instalamos en ~/.local/bin debe ganar al Neovim del sistema.
export PATH="$BIN_DIR:$PATH"

info() { printf '\n\033[1;34m==>\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m  ok\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m  aviso\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m  error\033[0m %s\n' "$*" >&2; exit 1; }

usage() {
  cat <<'EOF'
Uso: ./install.sh [--extras]

  (sin opciones)  Instala/actualiza Neovim 0.12.7, los plugins de lazy.nvim
                  y los formateadores (prettier, stylua) con Mason. No usa sudo.
  --extras        Además instala en ~/.local:
                    - JetBrainsMono Nerd Font
                    - Carbonyl 0.0.3 (preview HTML)
                    - utftex (LaTeX -> Unicode en Markdown)
  -h, --help      Muestra esta ayuda.

Los paquetes del sistema (git, rg, fd, xclip, node, gcc...) no se instalan
aquí: el script te dice cuáles faltan y el comando apt correspondiente.
EOF
}

for arg in "$@"; do
  case "$arg" in
    --extras) WITH_EXTRAS=1 ;;
    -h|--help) usage; exit 0 ;;
    *) usage; die "opción desconocida: $arg" ;;
  esac
done

[[ -f "$REPO_DIR/init.lua" && -f "$REPO_DIR/lua/core/lazy.lua" ]] \
  || die "esto no parece el repo de nvim-setup (falta init.lua o lua/core/lazy.lua)"

if [[ "$REPO_DIR" != "$CONFIG_DIR" ]]; then
  die "clona el repo en $CONFIG_DIR (Neovim lee esa carpeta).
     git clone https://github.com/gabrielfernando01/nvim-setup.git \"$CONFIG_DIR\""
fi

# ---------------------------------------------------------------------------
# 1. Neovim
# ---------------------------------------------------------------------------
info "Comprobando Neovim"
if [[ -x "$REPO_DIR/scripts/install-nvim.sh" ]]; then
  if "$REPO_DIR/scripts/install-nvim.sh"; then
    ok "Neovim listo"
  else
    warn "no se pudo instalar/actualizar Neovim; se usará el que haya en el PATH"
  fi
else
  warn "falta scripts/install-nvim.sh"
fi

command -v nvim >/dev/null 2>&1 \
  || die "Neovim no está instalado. Instala Neovim 0.11+ y vuelve a ejecutar."

NVIM_VERSION="$(nvim --version | head -n1 | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -n1 || true)"
[[ -n "$NVIM_VERSION" ]] || die "no se pudo detectar la versión de Neovim."

NVIM_MAJOR="${NVIM_VERSION%%.*}"
NVIM_REST="${NVIM_VERSION#*.}"
NVIM_MINOR="${NVIM_REST%%.*}"

if (( NVIM_MAJOR == 0 && NVIM_MINOR < 11 )); then
  die "Neovim $NVIM_VERSION es demasiado antiguo: esta configuración necesita 0.11+."
fi
ok "Neovim $NVIM_VERSION"

# ---------------------------------------------------------------------------
# 2. Herramientas del sistema
# ---------------------------------------------------------------------------
missing=()
for t in git curl unzip rg node npm gcc make; do
  command -v "$t" >/dev/null 2>&1 || missing+=("$t")
done
command -v fd >/dev/null 2>&1 || command -v fdfind >/dev/null 2>&1 \
  || missing+=("fd-find")
command -v xclip >/dev/null 2>&1 || missing+=("xclip")

if ((${#missing[@]} > 0)); then
  warn "faltan herramientas del sistema: ${missing[*]}"
  printf '     sudo apt install -y git curl unzip build-essential ripgrep fd-find \\\n'
  printf '       xclip nodejs npm\n'
else
  ok "herramientas básicas presentes"
fi

for t in w3m chafa xterm img2sixel; do
  command -v "$t" >/dev/null 2>&1 || warn "opcional no instalado: $t"
done

# En Debian, fd-find instala el binario "fdfind"; Telescope busca "fd".
if ! command -v fd >/dev/null 2>&1 && command -v fdfind >/dev/null 2>&1; then
  mkdir -p "$BIN_DIR"
  ln -sf "$(command -v fdfind)" "$BIN_DIR/fd"
  ok "enlace creado: $BIN_DIR/fd -> $(command -v fdfind)"
fi

case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) warn "$BIN_DIR no está en el PATH; añádelo para usar fd/carbonyl/utftex." ;;
esac

# ---------------------------------------------------------------------------
# 3. Plugins y formateadores
# ---------------------------------------------------------------------------
info "Instalando/actualizando plugins (lazy.nvim)"
# restore = usa versiones exactas de lazy-lock.json; sync = busca actualizaciones.
if nvim --headless "+Lazy! restore" +qa; then
  ok "plugins restaurados a lazy-lock.json"
else
  warn "lazy.nvim devolvió un error; abre nvim y revisa :Lazy"
fi

info "Instalando formateadores (prettier, stylua)"
if nvim --headless "+MasonInstall prettier stylua" +qa; then
  ok "formateadores instalados"
else
  warn "no se pudieron instalar; dentro de nvim ejecuta :MasonInstall prettier stylua"
fi

# El parser de LaTeX necesita un ABI concreto; ver el script para el detalle.
info "Comprobando parser de LaTeX"
if [[ -x "$REPO_DIR/scripts/install-latex-parser.sh" ]]; then
  if "$REPO_DIR/scripts/install-latex-parser.sh"; then
    ok "parser de LaTeX listo"
  else
    warn "no se pudo compilar el parser latex; ejecuta scripts/install-latex-parser.sh"
  fi
else
  warn "falta scripts/install-latex-parser.sh"
fi

# ---------------------------------------------------------------------------
# 4. Extras opcionales (sin sudo)
# ---------------------------------------------------------------------------
install_font() {
  info "Instalando JetBrainsMono Nerd Font"
  if command -v fc-list >/dev/null 2>&1 && fc-list 2>/dev/null | grep -qi "JetBrainsMono Nerd"; then
    ok "la fuente ya está instalada"
    return
  fi
  for t in curl unzip fc-cache; do
    command -v "$t" >/dev/null 2>&1 || { warn "falta $t; no se instala la fuente"; return; }
  done

  local tmp
  tmp="$(mktemp -d)"
  if curl -fL --retry 3 -o "$tmp/font.zip" \
    "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip"; then
    mkdir -p "$FONT_DIR"
    if unzip -qo "$tmp/font.zip" -d "$FONT_DIR"; then
      fc-cache -f "$FONT_DIR" >/dev/null 2>&1 || fc-cache -f >/dev/null 2>&1 || true
      ok "fuente en $FONT_DIR (selecciónala en tu terminal)"
    else
      warn "no se pudo descomprimir la fuente"
    fi
  else
    warn "no se pudo descargar la fuente"
  fi
  rm -rf "$tmp"
}

install_carbonyl() {
  info "Instalando Carbonyl 0.0.3"
  if command -v carbonyl >/dev/null 2>&1; then
    ok "Carbonyl ya está instalado"
    return
  fi
  for t in curl unzip; do
    command -v "$t" >/dev/null 2>&1 || { warn "falta $t; no se instala Carbonyl"; return; }
  done

  local arch
  case "$(uname -m)" in
    x86_64|amd64) arch="amd64" ;;
    aarch64|arm64) arch="arm64" ;;
    *) warn "arquitectura $(uname -m) no soportada por Carbonyl"; return ;;
  esac

  local tmp
  tmp="$(mktemp -d)"
  if curl -fL --retry 3 -o "$tmp/carbonyl.zip" \
    "https://github.com/fathyb/carbonyl/releases/download/v0.0.3/carbonyl.linux-${arch}.zip"; then
    mkdir -p "$OPT_DIR"
    if unzip -qo "$tmp/carbonyl.zip" -d "$OPT_DIR"; then
      ln -sf "$OPT_DIR/carbonyl-0.0.3/carbonyl" "$BIN_DIR/carbonyl"
      ok "Carbonyl en $OPT_DIR/carbonyl-0.0.3"
    else
      warn "no se pudo descomprimir Carbonyl"
    fi
  else
    warn "no se pudo descargar Carbonyl"
  fi
  rm -rf "$tmp"
}

install_utftex() {
  info "Compilando utftex (libtexprintf 1.31)"
  if command -v utftex >/dev/null 2>&1; then
    ok "utftex ya está instalado"
    return
  fi
  for t in curl tar make cc; do
    command -v "$t" >/dev/null 2>&1 || { warn "falta $t; no se compila utftex"; return; }
  done

  local tmp
  tmp="$(mktemp -d)"
  if curl -fL --retry 3 -o "$tmp/libtexprintf.tar.gz" \
    "https://github.com/bartp5/libtexprintf/releases/download/v1.31/libtexprintf-1.31.tar.gz"; then
    if tar -xzf "$tmp/libtexprintf.tar.gz" -C "$tmp"; then
      if ( cd "$tmp/libtexprintf-1.31" \
        && ./configure --prefix="$HOME/.local" \
        && make -j"$(nproc 2>/dev/null || echo 2)" \
        && make install ) >"$tmp/build.log" 2>&1; then
        ok "utftex en $BIN_DIR/utftex"
      else
        warn "falló la compilación de utftex; últimas líneas del log:"
        tail -n 5 "$tmp/build.log" | sed 's/^/     /'
      fi
    else
      warn "no se pudo descomprimir libtexprintf"
    fi
  else
    warn "no se pudo descargar libtexprintf"
  fi
  rm -rf "$tmp"
}

if (( WITH_EXTRAS )); then
  install_font
  install_carbonyl
  install_utftex
fi

# ---------------------------------------------------------------------------
# 5. Resumen
# ---------------------------------------------------------------------------
info "Listo"
cat <<'EOF'
Siguientes pasos:
  1. Abre Neovim:  nvim
     La primera vez Mason instala los servidores LSP y Tree-sitter compila los
     parsers. Espera a que terminen (:Lazy y :Mason muestran el progreso).
  2. Comprueba la salud:  :checkhealth
  3. Si usas Copilot:     :Copilot setup
  4. Manual y atajos:     docs/Global_Neovim.md

Si instalaste la fuente, selecciónala en tu terminal (en Tilix:
Preferencias -> Perfil -> Apariencia -> Fuente personalizada).
EOF
