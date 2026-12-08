# nvim-setup

Configuración personal de **Neovim 0.12.7** orientada a HTML, CSS, JavaScript y
Markdown con fórmulas LaTeX. Incluye ratón, explorador de archivos, pestañas,
autocompletado, LSP, formateo al guardar, búsqueda en el proyecto, Git, preview
de HTML dentro de la terminal y renderizado de Markdown.

Probada en **Debian 12** con **Tilix** (X11), pero funciona en cualquier terminal
Linux. El manual de uso y los atajos están en
[`docs/Global_Neovim.md`](docs/Global_Neovim.md).

---

## Instalación rápida

```bash
# 1. Guarda tu configuración actual (si existe)
mv ~/.config/nvim ~/.config/nvim.antes 2>/dev/null || true

# 2. Clona este repo en el lugar que Neovim espera
git clone https://github.com/gabrielfernando01/nvim-setup.git ~/.config/nvim

# 3. Instala plugins y dependencias de usuario
cd ~/.config/nvim
./install.sh

# 4. Abre Neovim y espera a que Mason/Tree-sitter terminen
nvim
```

`install.sh` **no usa `sudo`**. Instala los plugins de lazy.nvim, crea el enlace
`fd -> fdfind` si hace falta, descarga `prettier` y `stylua` con Mason y compila
el parser de LaTeX (ver más abajo).

Para añadir también la fuente Nerd, Carbonyl (preview HTML) y `utftex` (LaTeX):

```bash
./install.sh --extras
```

En el primer arranque, Mason descarga los servidores LSP y Tree-sitter compila
los parsers. Puedes seguir el progreso con `:Lazy` y `:Mason`. Cuando terminen:

```vim
:checkhealth
:Copilot setup   " solo si usas Copilot
```

---

## Requisitos

### Neovim

**0.12.7** (mínimo 0.11; la configuración usa `vim.lsp.config` /
`vim.lsp.enable`). `install.sh` lo instala o actualiza automáticamente desde el
tarball oficial. Para hacerlo por separado:

```bash
./scripts/install-nvim.sh
```

El script verifica el checksum, instala en `~/.local/opt/nvim-linux-x86_64`,
deja el enlace en `~/.local/bin/nvim` y limpia la caché Lua. Si encuentra una
instalación escribible en `/usr/local/nvim-linux64`, actualiza esa copia para
no depender del `PATH`.

### Sistema (Debian/Ubuntu)

```bash
sudo apt update
sudo apt install -y git curl unzip build-essential ripgrep fd-find \
  xclip nodejs npm
```

- `git`, `curl`, `unzip`: descargar plugins y herramientas.
- `build-essential`: compilar parsers de Tree-sitter y `telescope-fzf-native`.
- `tree-sitter` CLI: generar el parser de LaTeX (`scripts/install-latex-parser.sh`).
  Si no está, instálalo con `cargo install tree-sitter-cli` o el binario oficial.
- `ripgrep` (`rg`): búsqueda de texto con Telescope.
- `fd-find`: búsqueda de archivos. **En Debian el binario se llama `fdfind`**;
  `install.sh` crea el enlace `~/.local/bin/fd`.
- `xclip`: portapapeles en X11.
- `nodejs`, `npm`: algunos servidores LSP y formateadores de Mason.

### Opcionales

```bash
sudo apt install -y w3m chafa xterm libsixel-bin
```

| Herramienta | Para qué |
|---|---|
| `w3m` | Vista de texto de una página HTML (`<leader>mw`) |
| `chafa` | Ver imágenes en un split (`<leader>ip`) |
| `xterm` + `libsixel-bin` | Ver imágenes con píxeles reales (`<leader>iP`) |
| Un visor de imágenes | `<leader>io` usa `xdg-open` |

### Fuente, Carbonyl y utftex

`./install.sh --extras` instala en `~/.local` (sin `sudo`):

- **JetBrainsMono Nerd Font** en `~/.local/share/fonts/JetBrainsMonoNerd`.
  Después selecciónala en tu terminal: en Tilix, *Preferencias → Perfil →
  Apariencia → Fuente personalizada*.
- **Carbonyl 0.0.3** en `~/.local/opt/carbonyl` con enlace en
  `~/.local/bin/carbonyl`. Es el navegador que se usa para `<leader>p`.
- **utftex** en `~/.local/bin/utftex`, para convertir fórmulas LaTeX a Unicode
  en Markdown. Se compila desde libtexprintf.

Si prefieres hacerlo a mano, los comandos están en
[`docs/Global_Neovim.md`](docs/Global_Neovim.md) y en el propio `install.sh`.

---

## Qué instala y qué no

| Se instala solo | Hay que instalarlo aparte |
|---|---|
| Neovim 0.12.7 (`scripts/install-nvim.sh`) | Paquetes del sistema (`rg`, `fd`, `xclip`, `node`, `gcc`…) |
| lazy.nvim y los 31 plugins fijados en `lazy-lock.json` | Fuente Nerd (`--extras`) |
| Servidores LSP de `mason.lua` (en el primer arranque) | Carbonyl (`--extras`) |
| `prettier` y `stylua` (Mason) | `utftex` (`--extras`) |
| Parsers de Tree-sitter de `treesitter.lua` | Login de Copilot (`:Copilot setup`) |
| Parser de LaTeX (`scripts/install-latex-parser.sh`) | |
| Opciones, atajos y configuración de plugins | |

> **Parser de LaTeX.** No se instala con `:TSInstall` porque el CLI
> `tree-sitter` 0.24 no puede generar el ABI 15 que pide Neovim 0.11.
> `install.sh` ejecuta `scripts/install-latex-parser.sh`, que intenta el ABI de
> Neovim y cae a ABI 14 si hace falta. Si el CLI no está, instálalo con
> `cargo install tree-sitter-cli` o descarga el binario oficial y vuelve a
> ejecutar `./scripts/install-latex-parser.sh`.

---

## Estructura

```
.
├── init.lua                       # arranque: netrw off + opciones + atajos + lazy
├── lazy-lock.json                 # versiones exactas de los plugins
├── install.sh                     # instalador sin sudo
├── scripts/
│   ├── install-nvim.sh            # instala/actualiza Neovim 0.12.7
│   └── install-latex-parser.sh    # compila el parser latex (ABI 14)
├── docs/
│   └── Global_Neovim.md           # manual de uso y atajos
└── lua/core/
    ├── options.lua                # opciones de Neovim
    ├── keymaps.lua                # atajos globales
    ├── lazy.lua                   # lista de plugins
    ├── preview.lua                # preview HTML (Carbonyl / w3m)
    ├── images.lua                 # preview de imágenes y dimensiones
    └── plugins/
        ├── …                      # configuración de cada plugin
        └── lsp/
            ├── lspconfig.lua      # servidores activos y atajos LSP
            ├── mason.lua          # servidores que instala Mason
            ├── mason-tools.lua    # formateadores que instala Mason
            └── …
```

---

## Actualizar

```bash
cd ~/.config/nvim
git pull
./install.sh
```

`install.sh` actualiza Neovim (si hace falta), sincroniza los plugins fijados en
`lazy-lock.json` y revisa formateadores y parsers. Si solo quieres mover Neovim:

```bash
./scripts/install-nvim.sh
```

Dentro de Neovim, para actualizar servidores y parsers:

```vim
:MasonUpdate
:TSUpdate
```

`lazy-lock.json` está versionado: si algo se rompe tras actualizar, `:Lazy
restore` vuelve a las versiones del repo.

---

## Volver atrás o desinstalar

```bash
# Recuperar la configuración anterior (si guardaste ~/.config/nvim.antes)
rm -rf ~/.config/nvim
mv ~/.config/nvim.antes ~/.config/nvim

# Desinstalar del todo (incluye plugins, LSP y parsers)
rm -rf ~/.config/nvim ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim
```

---

## Problemas comunes

| Síntoma | Causa / solución |
|---|---|
| `cache_loader: module 'vim.lsp._watchfiles' not found` | Vienes del AppImage: ejecuta `./scripts/install-nvim.sh`, reinicia Neovim y comprueba que `readlink -f "$(command -v nvim)"` ya no apunta a `/tmp/.mount_nvim*` |
| `fd: command not found` | `sudo apt install fd-find` y `ln -sf "$(command -v fdfind)" ~/.local/bin/fd` |
| Iconos como cuadros | Falta la Nerd Font o no está seleccionada en la terminal |
| `carbonyl no está en el PATH` | `./install.sh --extras` |
| Fórmulas LaTeX en crudo | Falta `utftex` (`./install.sh --extras`) o el parser `latex` |
| Error al instalar `latex` | Instala el CLI `tree-sitter` y ejecuta `./scripts/install-latex-parser.sh` |
| El portapapeles no funciona | `sudo apt install xclip` (X11) |
| El LSP no arranca | Espera a Mason; revisa `:checkhealth vim.lsp` y `:Mason` |
| Errores al arrancar | Comprueba `nvim --version` (0.11+) y ejecuta `:checkhealth` |
| Telescope no encuentra archivos | Falta `fd` (o el enlace desde `fdfind`) |
| El clic derecho no abre menú | La terminal lo captura; es una limitación de Tilix |

---

## Licencia

Configuración personal, sin licencia explícita. Los plugins incluidos conservan
sus propias licencias.
