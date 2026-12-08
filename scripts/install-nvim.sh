#!/usr/bin/env bash
# Instala o actualiza Neovim desde el tarball oficial. No usa sudo.
#
#   ./scripts/install-nvim.sh
#   NVIM_VERSION=0.12.7 ./scripts/install-nvim.sh
#   NVIM_PREFIX=/usr/local/nvim-linux64 ./scripts/install-nvim.sh
#
# Por defecto instala 0.12.7 en ~/.local/opt/nvim-linux-x86_64 y deja el
# enlace en ~/.local/bin/nvim. Si detecta una instalación existente en
# /usr/local/nvim-linux64 (escribible y enlazada desde /usr/local/bin/nvim),
# actualiza esa copia para no depender del PATH ni de sudo.
set -euo pipefail

VERSION="${NVIM_VERSION:-0.12.7}"

case "$(uname -m)" in
  x86_64 | amd64)
    ASSET="nvim-linux-x86_64"
    # Digest del release v0.12.7 (GitHub API). Si cambias NVIM_VERSION,
    # define NVIM_SHA256 o el script avisará de que no puede verificar.
    DEFAULT_SHA256="bb488a65a18b75c4bf35f128ac91b962eab845ba0e89685f33609b70f6090a12"
    ;;
  aarch64 | arm64)
    ASSET="nvim-linux-arm64"
    DEFAULT_SHA256=""
    ;;
  *)
    echo "error: arquitectura no soportada: $(uname -m)" >&2
    exit 1
    ;;
esac

SHA256="${NVIM_SHA256:-}"
if [[ -z "$SHA256" && "$VERSION" == "0.12.7" ]]; then
  SHA256="$DEFAULT_SHA256"
fi

info() { printf '\n\033[1;34m==>\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m  ok\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m  aviso\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m  error\033[0m %s\n' "$*" >&2; exit 1; }

# ---------------------------------------------------------------------------
# Prefijo de instalación
# ---------------------------------------------------------------------------
existing_link="$(readlink /usr/local/bin/nvim 2>/dev/null || true)"

if [[ -n "${NVIM_PREFIX:-}" ]]; then
  PREFIX="$NVIM_PREFIX"
elif [[ -d /usr/local/nvim-linux64 && -w /usr/local/nvim-linux64 ]] \
  && [[ "$existing_link" == "/usr/local/nvim-linux64/bin/nvim" ]]; then
  PREFIX="/usr/local/nvim-linux64"
else
  PREFIX="$HOME/.local/opt/$ASSET"
fi

if [[ "$PREFIX" == /usr/local/* ]] && pgrep -x nvim >/dev/null 2>&1; then
  die "hay instancias de nvim en ejecución; ciérralas antes de actualizar $PREFIX"
fi

installed_version() {
  [[ -x "$PREFIX/bin/nvim" ]] || return 0
  "$PREFIX/bin/nvim" --version 2>/dev/null | head -n1 | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' || true
}

# Enlace que debe apuntar al binario instalado.
if [[ -n "${NVIM_SYMLINK:-}" ]]; then
  SYMLINK="$NVIM_SYMLINK"
elif [[ "$PREFIX" == /usr/local/* ]]; then
  SYMLINK="/usr/local/bin/nvim"
else
  SYMLINK="$HOME/.local/bin/nvim"
fi

ensure_symlink() {
  local link="$1" target="$2"
  [[ -n "$link" ]] || return 0
  if [[ -L "$link" && "$(readlink "$link")" == "$target" ]]; then
    ok "enlace ya correcto: $link -> $target"
    return 0
  fi
  if [[ -e "$link" || -L "$link" ]]; then
    if ln -sfn "$target" "$link" 2>/dev/null; then
      ok "enlace actualizado: $link -> $target"
    else
      warn "no se pudo actualizar $link (¿permisos?); usa $target"
    fi
  else
    mkdir -p "$(dirname "$link")"
    if ln -s "$target" "$link" 2>/dev/null; then
      ok "enlace creado: $link -> $target"
    else
      warn "no se pudo crear $link; añade $PREFIX/bin al PATH"
    fi
  fi
}

current="$(installed_version)"
if [[ "$current" == "$VERSION" ]]; then
  ok "Neovim $VERSION ya está instalado en $PREFIX"
  ensure_symlink "$SYMLINK" "$PREFIX/bin/nvim"
  exit 0
fi

if [[ -n "$current" ]]; then
  info "Actualizando Neovim $current -> $VERSION en $PREFIX"
else
  info "Instalando Neovim $VERSION en $PREFIX"
fi

# ---------------------------------------------------------------------------
# Descarga y verificación
# ---------------------------------------------------------------------------
for t in curl tar sha256sum; do
  command -v "$t" >/dev/null 2>&1 || die "falta $t"
done

TARBALL="$ASSET.tar.gz"
URL="https://github.com/neovim/neovim/releases/download/v$VERSION/$TARBALL"

tmp="$(mktemp -d "${TMPDIR:-/tmp}/nvim-install.XXXXXX")"
cleanup() { rm -rf "$tmp"; }
trap cleanup EXIT

info "Descargando $URL"
curl -fL --retry 3 --connect-timeout 15 -o "$tmp/$TARBALL" "$URL" \
  || die "no se pudo descargar Neovim $VERSION"

if [[ -n "$SHA256" ]]; then
  printf '%s  %s\n' "$SHA256" "$TARBALL" >"$tmp/checksum"
  ( cd "$tmp" && sha256sum -c checksum >/dev/null ) \
    || die "el checksum no coincide; descarga abortada"
  ok "checksum verificado"
else
  warn "sin checksum para $VERSION/$ASSET; no se puede verificar la descarga"
fi

mkdir -p "$tmp/extract"
tar -xzf "$tmp/$TARBALL" -C "$tmp/extract" || die "no se pudo descomprimir el tarball"
src="$tmp/extract/$ASSET"
[[ -x "$src/bin/nvim" ]] || die "el tarball no contiene $ASSET/bin/nvim"

"$src/bin/nvim" --version 2>/dev/null | grep -q "v$VERSION" \
  || die "el binario descargado no reporta la versión $VERSION"

# ---------------------------------------------------------------------------
# Instalación (con copia de seguridad y rollback)
# ---------------------------------------------------------------------------
parent="$(dirname "$PREFIX")"
mkdir -p "$parent"

if [[ -w "$parent" ]]; then
  # El directorio padre es escribible: reemplazo atómico del prefijo.
  backup="$PREFIX.old.$$"
  had_old=0
  if [[ -e "$PREFIX" ]]; then
    mv "$PREFIX" "$backup"
    had_old=1
  fi
  if mv "$src" "$PREFIX" && "$PREFIX/bin/nvim" --version >/dev/null 2>&1; then
    [[ "$had_old" == 1 ]] && rm -rf "$backup"
  else
    rm -rf "$PREFIX"
    [[ "$had_old" == 1 ]] && mv "$backup" "$PREFIX"
    die "la instalación falló; se restauró la versión anterior"
  fi
else
  # Padre no escribible (p. ej. /usr/local): mover el contenido actual a un
  # respaldo dentro del propio prefijo, copiar la versión nueva y verificar.
  backup="$PREFIX/.backup.$$"
  mkdir -p "$backup"
  restore_old() {
    find "$PREFIX" -mindepth 1 -maxdepth 1 ! -name ".backup.$$" -exec rm -rf {} + 2>/dev/null || true
    find "$backup" -mindepth 1 -maxdepth 1 -exec mv {} "$PREFIX/" \; 2>/dev/null || true
    rmdir "$backup" 2>/dev/null || true
  }
  find "$PREFIX" -mindepth 1 -maxdepth 1 ! -name ".backup.$$" -exec mv {} "$backup/" \;
  if ! cp -a "$src/." "$PREFIX/" || ! "$PREFIX/bin/nvim" --version >/dev/null 2>&1; then
    restore_old
    die "la instalación falló; se restauró la versión anterior"
  fi
  rm -rf "$backup"
fi

ensure_symlink "$SYMLINK" "$PREFIX/bin/nvim"

# ---------------------------------------------------------------------------
# Caché de bytecode y comprobación final
# ---------------------------------------------------------------------------
cache="${XDG_CACHE_HOME:-$HOME/.cache}/nvim/luac"
if [[ -d "$cache" ]]; then
  rm -rf "$cache"
  ok "caché Lua eliminada: $cache"
fi

ok "Neovim $(installed_version) instalado en $PREFIX"

loader_out="$("$PREFIX/bin/nvim" --headless -u NONE \
  -c 'lua local ok = pcall(require, "vim.lsp._watchfiles"); local f = vim.loader.find("vim.lsp._watchfiles")[1]; print((ok and "require=ok" or "require=FAIL") .. " path=" .. (f and f.modpath or "nil"))' \
  -c 'qa!' 2>&1 || true)"
printf '     %s\n' "$loader_out"
if [[ "$loader_out" != *"require=ok"* || "$loader_out" != *"path="* || "$loader_out" == *"path=nil"* ]]; then
  warn "no se pudo cargar vim.lsp._watchfiles con el binario nuevo"
fi

if command -v nvim >/dev/null 2>&1; then
  active="$(command -v nvim)"
  if [[ "$(readlink -f "$active" 2>/dev/null || true)" != "$(readlink -f "$PREFIX/bin/nvim" 2>/dev/null || true)" ]]; then
    warn "tu PATH resuelve nvim a $active; revisa el orden o el enlace"
  fi
fi
