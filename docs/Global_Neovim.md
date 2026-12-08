# Neovim — manual de inicio rápido

Esta configuración convierte Neovim en un editor cómodo para **HTML, CSS,
JavaScript y Markdown con fórmulas LaTeX**, con una experiencia parecida a
VS Code: ratón, explorador de archivos, pestañas, autocompletado, diagnóstico,
formateo, búsqueda en el proyecto y Git.

> Probada en Debian 12 con Neovim 0.12.7 y Tilix (X11). En otras terminales de
> Linux funciona igual; en macOS cambian algunas rutas y herramientas del
> sistema.

---

## 1. Instalación

### 1.1 Requisitos

- **Neovim 0.11 o superior** (la configuración usa `vim.lsp.config`).
- `git` y `curl` (para descargar plugins y herramientas).
- `rg` (ripgrep) y `fd` (búsqueda de Telescope).
- `xclip` (portapapeles en X11).
- `node` y `npm` (algunos servidores LSP se instalan con npm y
  markdown-preview.nvim usa su binario precompilado).
- `perl` (wrapper `utftex-safe` para el render de LaTeX en el buffer).
- `gcc` y `make` (compilar parsers de Tree-sitter).

En Debian/Ubuntu:

```bash
sudo apt update
sudo apt install -y git curl unzip build-essential ripgrep fd-find \
  xclip nodejs npm
```

> En Debian el paquete `fd-find` instala el binario `fdfind`, no `fd`.
> `install.sh` crea el enlace `~/.local/bin/fd` automáticamente.

Opcionales, según lo que quieras usar:

```bash
sudo apt install -y w3m chafa xterm libsixel-bin
```

- `w3m`: vista de texto de una página HTML.
- `chafa`: ver imágenes en un split (bloques de color).
- `xterm` + `libsixel-bin`: ver imágenes con píxeles reales (Sixel).
- Un visor de imágenes del sistema (Gwenview, Eye of GNOME, etc.).

### 1.2 Instalar Neovim 0.12.7

Si tu distribución trae una versión anterior, instala el binario oficial sin
`sudo`:

```bash
cd ~/.config/nvim
./scripts/install-nvim.sh
```

El script verifica el checksum, instala en `~/.local/opt/nvim-linux-x86_64`,
crea el enlace en `~/.local/bin/nvim` y limpia la caché Lua. Si ya existe una
instalación escribible en `/usr/local/nvim-linux64`, actualiza esa copia.

Comprueba que `~/.local/bin` esté en tu `PATH` y que la versión sea correcta:

```bash
nvim --version | head -1
```

### 1.3 Clonar la configuración

```bash
# Si ya tienes una configuración, guárdala antes:
mv ~/.config/nvim ~/.config/nvim.antes 2>/dev/null || true

git clone https://github.com/gabrielfernando01/nvim-setup.git ~/.config/nvim
cd ~/.config/nvim
./install.sh
```

`install.sh` no usa `sudo`: instala los plugins, crea el enlace de `fd` y
descarga los formateadores. Si quieres además la fuente, Carbonyl y `utftex`:

```bash
./install.sh --extras
```

`install.sh` también compila el parser de LaTeX con
`scripts/install-latex-parser.sh` (necesita el CLI `tree-sitter` y `gcc`).

### 1.4 Primer arranque

```bash
nvim
```

La primera vez tarda un poco:

1. **lazy.nvim** descarga los plugins.
2. **Mason** instala los servidores LSP (HTML, CSS, TypeScript, Markdown, Lua…).
3. **Tree-sitter** compila los parsers (el de LaTeX lo deja listo
   `install.sh`).

Puedes ver el progreso con `:Lazy` y `:Mason`. Espera a que terminen antes de
cerrar. Después, comprueba que todo está sano:

```vim
:checkhealth
```

Si usas Copilot, inicia sesión una vez:

```vim
:Copilot setup
```

---

## 2. Lo mínimo para empezar

- **`<leader>` es la barra espaciadora.** Por eso `<leader>e` se pulsa como
  `Espacio`, `e`.
- **Modos:** `i` entra en inserción; `Esc` (o `jk` mientras escribes) vuelve al
  modo normal. En modo normal las teclas son comandos, no texto.
- **Guardar:** `:w` o `Ctrl+s`. **Salir:** `:q`. **Guardar y salir:** `:wq`.
- **Deshacer:** `u`. **Rehacer:** `Ctrl+r`.
- **Cancelar un comando:** `Esc`.

No hace falta memorizar todo. Pulsa `<leader>` y espera: **which-key** muestra
las combinaciones disponibles.

---

## 3. Atajos

### Archivos y buffers

| Atajo | Acción |
|---|---|
| `:w` / `Ctrl+s` | Guardar |
| `:q` / `:wq` | Cerrar / guardar y cerrar |
| `:e archivo` | Abrir un archivo |
| `<leader>bd` | Cerrar el buffer actual |
| `<leader>bo` | Cerrar los demás buffers |
| `<leader>rf` | Renombrar el archivo actual |
| `]b` / `[b` | Buffer siguiente / anterior |

### Moverse y editar

| Atajo | Acción |
|---|---|
| `h j k l` | Mover el cursor |
| `gg` / `G` | Ir al inicio / final del archivo |
| `w` / `b` | Palabra siguiente / anterior |
| `0` / `$` | Inicio / final de la línea |
| `i` / `a` / `o` | Insertar antes / después / línea nueva |
| `dd` / `yy` / `p` | Cortar línea / copiar línea / pegar |
| `u` / `Ctrl+r` | Deshacer / rehacer |
| `/texto` + `n` / `N` | Buscar / siguiente / anterior |
| `:%s/viejo/nuevo/g` | Reemplazar en todo el archivo |
| `v` / `V` / `Ctrl+v` | Seleccionar por caracteres / líneas / bloque |
| `gcc` | Comentar o descomentar una línea |
| `<leader>h` | Quitar el resaltado de la búsqueda |

### Ventanas (splits)

| Atajo | Acción |
|---|---|
| `Ctrl+h` `Ctrl+j` `Ctrl+k` `Ctrl+l` | Ir al split izquierda / abajo / arriba / derecha |
| `:split` / `:vsplit` | Dividir horizontal / vertical |
| `Ctrl+w q` | Cerrar el split actual |
| Arrastrar el separador con el ratón | Redimensionar |

### Explorador de archivos

| Atajo | Acción |
|---|---|
| `<leader>e` | Abrir/cerrar el explorador |
| `Ctrl+n` | Mostrar el archivo actual en el explorador |
| `o` o `Enter` | Abrir archivo o carpeta |
| `a` / `d` / `r` | Crear / borrar / renombrar |
| `x` / `c` / `p` | Cortar / copiar / pegar |
| `g?` | Ayuda del explorador |
| Arrastrar el borde | Cambiar el ancho (se recuerda) |

### Búsqueda en el proyecto (Telescope)

| Atajo | Acción |
|---|---|
| `<leader>ff` | Buscar archivos por nombre |
| `<leader>fg` | Buscar texto en todo el proyecto |
| `<leader>fb` | Buscar entre los buffers abiertos |
| `<leader>fh` | Buscar en la ayuda de Neovim |
| `Ctrl+j` / `Ctrl+k` | Mover la selección |
| `Esc` | Cerrar el buscador |

### Código (LSP, formato y Git)

| Atajo | Acción |
|---|---|
| `K` | Documentación del símbolo |
| `gd` | Ir a la definición (en una ventana) |
| `gD` | Ir a la declaración |
| `gi` | Ir a la implementación |
| `gf` | Buscar referencias y definiciones |
| `<leader>ca` | Acciones de código |
| `<leader>rn` | Renombrar un símbolo |
| `<leader>d` | Diagnósticos de la línea |
| `[d` / `]d` | Diagnóstico anterior / siguiente |
| `<leader>fm` | Formatear el archivo |
| `[c` / `]c` | Cambio de Git anterior / siguiente |
| `<leader>gp` | Ver el cambio bajo el cursor |
| `<leader>gs` / `<leader>gr` | Preparar / descartar el cambio |
| `<leader>gb` | Ver quién escribió la línea |

Al escribir código, el autocompletado aparece solo:

| Atajo | Acción |
|---|---|
| `Ctrl+j` / `Ctrl+k` | Elegir sugerencia |
| `Enter` | Aceptar |
| `Ctrl+Espacio` | Forzar sugerencias |
| `Ctrl+e` | Cerrar el menú |

**Snippets personalizados** (LuaSnip, estilo VS Code) en `snippets/`: para
Markdown (`sn`, `sn2`, `ssn`, `snn`, `snn2`, `lim`, `conv`) y LaTeX/tex
(`sn`, `ssn`, `snn`, `lim`, `conv`). Escribe el prefijo, acepta con `Enter` (o
`Tab`) y usa `Tab` / `S-Tab` para saltar entre los campos del snippet.

### Markdown

| Atajo | Acción |
|---|---|
| `<leader>um` | Activar/desactivar el renderizado dentro del buffer |
| `:RenderMarkdown toggle` | Lo mismo, por comando |
| `<leader>mp` | Abrir/cerrar la vista previa en el navegador (KaTeX) |
| `:MarkdownPreview` | Abrir la vista previa en el navegador |
| `:MarkdownPreviewStop` | Cerrar la vista previa del navegador |
| Abrir un `.md` | Se renderiza automáticamente en el buffer |

`<leader>um` **se conserva** y sigue controlando el renderizado dentro de nvim:
oculta la sintaxis (`#`, `**`, tablas, checkboxes…) y muestra las fórmulas LaTeX
convertidas a Unicode. La línea donde está el cursor se muestra en crudo para
que puedas editarla; al moverte, vuelve a renderizarse.

`<leader>mp` es independiente: abre el archivo Markdown en una pestaña del
navegador con markdown-preview.nvim y KaTeX. Allí el LaTeX se renderiza de
verdad, no se convierte a Unicode. La vista previa no se cierra al cambiar de
buffer (`mkdp_auto_close = 0`).

### Vista previa de HTML/CSS/JS

| Atajo | Acción |
|---|---|
| `<leader>p` | Abrir la página en Carbonyl (split inferior) |
| `<leader>P` | Cerrar el panel de Carbonyl |
| `<leader>mw` | Ver la página como texto con w3m |
| Guardar el `.html` | El panel se recarga solo |
| `i` | Volver al modo interactivo del terminal |
| `Ctrl+\ Ctrl+n` o `Esc` | Salir del modo terminal |

Necesita un `.html` abierto o un `index.html` en la carpeta actual (o en una
padre). El CSS y el JavaScript se cargan solos.

### Imágenes

| Atajo | Acción |
|---|---|
| `<leader>ip` | Ver la imagen en un split (chafa) + ruta y dimensiones |
| `<leader>ii` | Solo comprobar ruta y dimensiones |
| `<leader>io` | Abrir la imagen en el visor del sistema |
| `<leader>iP` | Abrir la imagen en xterm con Sixel (píxeles reales) |

Funciona con `<img src="...">` y con `![...](ruta)` en la línea del cursor o en
la más cercana. Resuelve rutas relativas al archivo actual. Si el nombre está
mal, avisa con `NO EXISTE: ruta` y sugiere archivos parecidos; si existe,
muestra `ancho×alto px` y compara con los atributos `width`/`height` del HTML.

### Terminal integrada

| Atajo | Acción |
|---|---|
| `<leader>tt` | Abrir/cerrar terminal en un split |
| `<leader>tf` | Terminal flotante |
| `Esc` o `jk` | Salir del modo terminal |

---

## 4. Flujo típico

1. Abre la carpeta del proyecto: `nvim .`
2. `<leader>e` para ver los archivos; `o` para abrir uno.
3. Edita y guarda con `Ctrl+s`.
4. `<leader>ff` o `<leader>fg` para saltar entre archivos y buscar texto.
5. En un `.md`, `<leader>um` alterna entre texto crudo y renderizado en el buffer.
6. En un `.md`, `<leader>mp` abre la vista previa en el navegador con KaTeX.
7. En un `.html`, `<leader>p` abre la vista previa y `<leader>P` la cierra.

---

## 5. Limitaciones honestas

- **Markdown no es WYSIWYG.** El renderizado es una capa visual sobre el texto:
  para editar la sintaxis original se usa `<leader>um`. Tampoco renderiza HTML
  incrustado (`<img>`, `<br>`, `<p align=...>`): eso se ve como bloque de texto.
- **La vista previa HTML es de baja fidelidad.** Carbonyl ejecuta Chromium en
  modo bitmap dentro de la terminal: resolución baja, CPU alto, sin selección de
  texto, sin consola de desarrollo y sin vídeo/audio. Sirve para comprobar que
  la página carga y que el CSS/JS funcionan, no para sustituir al navegador.
- **LaTeX se convierte a Unicode** con `utftex-safe`, un wrapper de `utftex`
  que reescribe operadores que utftex no conoce (`\sup`, `\inf`, `\limsup`,
  `\dim`, `\ker`, `\Pr`, etc.) como `\operatorname{...}`. También quita
  `\boxed`/`\fbox` (el marco), convierte `\xrightarrow`/`\xleftarrow` en
  `\stackrel` y elimina el espaciado opcional de `\\[0.5em]`. Funciona bien con
  fracciones, raíces, integrales, sub/superíndices y letras griegas; no hay
  tipografía real ni entornos complejos. Si aparece `error`, revisa
  `:checkhealth render-markdown` y que `scripts/utftex-safe` sea ejecutable.
  Para bloques grandes con `\boxed`, `array` o texto largo, el Unicode puede
  quedar desalineado; para eso usa `<leader>mp` (KaTeX en el navegador).
- **Imágenes dentro del buffer:** depende de la terminal. Tilix/VTE no soporta
  Kitty ni Sixel, así que el preview usa `chafa` (bloques) o una ventana aparte.
  En Kitty, WezTerm o Ghostty se podrían ver inline, pero esta configuración no
  lo asume.
- **Clic derecho:** si la terminal lo captura (Tilix lo hace), no aparece el
  menú contextual de Neovim.
- **No hay depurador (DAP) ni test runner.** Hay LSP, formateo, búsqueda y Git,
  pero no todas las funciones de VS Code.
- **Pestañas = buffers.** La barra superior muestra buffers abiertos, no grupos
  de pestañas con su propio diseño de splits.
- **Markdown no se formatea al guardar** a propósito, para no reescribir el
  contenido en cada `Ctrl+s`. Se formatea a mano con `<leader>fm`.
- **Copilot** requiere `:Copilot setup` una vez.
- **El portapapeles** usa X11 (`xclip`). En Wayland habría que cambiarlo por
  `wl-clipboard`.

---

## 6. Problemas comunes

| Síntoma | Solución |
|---|---|
| `fd: command not found` | `sudo apt install fd-find` y luego `ln -sf "$(command -v fdfind)" ~/.local/bin/fd` |
| Iconos como cuadros | Instala una Nerd Font y selecciónala en la terminal (`./install.sh --extras`) |
| `carbonyl no está en el PATH` | `./install.sh --extras` o instala Carbonyl a mano |
| Las fórmulas se ven en crudo | Falta `utftex`: `./install.sh --extras` |
| Las fórmulas muestran `error` en el buffer | Comprueba que `scripts/utftex-safe` existe y es ejecutable; luego `:checkhealth render-markdown` |
| `:MarkdownPreview` no existe | Abre un archivo Markdown (el comando es buffer-local) y ejecuta `:Lazy restore` |
| Error al instalar el parser `latex` | Instala el CLI `tree-sitter` (`cargo install tree-sitter-cli` o binario oficial) y ejecuta `./scripts/install-latex-parser.sh` |
| El portapapeles no funciona | `sudo apt install xclip` (X11) |
| El LSP no arranca | `:checkhealth vim.lsp`, `:Mason`; espera a que termine la instalación |
| Neovim da errores al arrancar | Comprueba `nvim --version` (0.12.7) y ejecuta `:checkhealth` |
| `cache_loader: module 'vim.lsp._watchfiles' not found` | Ejecuta `./scripts/install-nvim.sh`, reinicia Neovim y verifica que el binario no está en `/tmp/.mount_nvim*` |
| Se ve todo en blanco y negro | `:checkhealth` y comprueba que el terminal soporta 256 colores/truecolor |

---

## 7. Dónde tocar cada cosa

| Archivo | Qué contiene |
|---|---|
| `init.lua` | Arranque: desactiva netrw y carga el resto |
| `lua/core/options.lua` | Opciones de Neovim (ratón, splits, búsqueda…) |
| `lua/core/keymaps.lua` | Atajos globales |
| `lua/core/lazy.lua` | Lista de plugins |
| `lua/core/plugins/` | Configuración de cada plugin |
| `lua/core/plugins/render-markdown.lua` | Renderizado Markdown/LaTeX en el buffer y conversor `utftex-safe` |
| `lua/core/plugins/lsp/lspconfig.lua` | Servidores LSP activos y atajos de LSP |
| `lua/core/plugins/lsp/mason.lua` | Servidores que Mason instala |
| `lua/core/plugins/lsp/mason-tools.lua` | Formateadores que Mason instala |
| `lua/core/preview.lua` | Vista previa HTML (Carbonyl/w3m) |
| `lua/core/images.lua` | Vista previa de imágenes |
| `scripts/utftex-safe` | Wrapper de utftex que reescribe operadores no soportados |
| `scripts/install-latex-parser.sh` | Compila el parser de LaTeX |

Para añadir un servidor LSP: instálalo con `:MasonInstall nombre` y añade su
nombre a la lista de `lspconfig.lua`. Para añadir un formateador: instálalo con
`:MasonInstall nombre`, añádelo a `mason-tools.lua` y configúralo en
`lua/core/plugins/conform.lua`.
