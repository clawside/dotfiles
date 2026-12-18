# dotfiles — mi rice de Hyprland + Glyph

> Guía en español para instalar y entender este rice.
> Para la versión en inglés y los créditos, mira el `README.md`.

## Qué es esto

Mi escritorio en Linux: **Hyprland** con el rice **Glyph** (Quickshell), shell **fish** con prompt propio, colores que cambian con el wallpaper (**matugen**), terminar **alacritty** y tema de Firefox.

La interfaz está en **español** (saludo, widgets, reloj).

![Mi rice](screenshot.jpg)

## Requisitos

**Sistema:** Wayland + Hyprland. Probado en **Fedora 44** con `hyprland 0.57.2`.

### Núcleo

| Paquete | Para qué |
|---|---|
| `hyprland` | compositor de ventanas |
| `quickshell` | barra, launcher, dashboard y widgets de Glyph (Qt6) |
| `fish` | shell (tu prompt está en `fish/functions/fish_prompt.fish`) |
| `matugen` | saca los colores del wallpaper |
| `hyprpaper` | fondo de pantalla |
| `hyprlock` | pantalla de bloqueo |
| `hypridle` | daemon de inactividad |

### Aplicaciones del rice

| Paquete | Para qué |
|---|---|
| `alacritty` | terminal |
| `rofi` (rofi-wayland) | launcher |
| `mako` | notificaciones |
| `cava` | visualizador de audio (el círculo del dashboard) |
| `btop` | monitor del sistema |
| `fastfetch` | info del sistema en la shell |
| `spicetify` | tema de Spotify |
| `grim`, `slurp`, `wl-copy`, `wl-paste`, `cliphist`, `wtype` | capturas, portapapeles, escribir |
| `firefox` + extensión **Glyph Live Theme** | Firefox con el tema del rice |

### Fuentes (incluidas)

`Doto` (títulos), `Space Grotesk` (texto), `Space Mono`, JetBrainsMono Nerd, MapleMono Nerd.

## Instalación

```fish
git clone git@github.com:clawside/dotfiles.git
cd dotfiles
./install.sh --dry-run   # ver qué haría sin tocar nada
./install.sh             # copiar (pregunta antes de pisar)
```

El script copia:

- configs → `~/.config/` (hypr, fish, alacritty, fastfetch, cava, btop, rofi, mako, matugen, spicetify, demonshot, quickshell)
- el rice → `~/.local/share/glyph/config/`
- fuentes → `~/.local/share/fonts/glyph/` y corre `fc-cache -f`
- Firefox → `firefox/*.css` al perfil (si lo encuentra)

Opciones: `--dry-run` (solo muestra), `--force` (sin preguntar).

**Después:** reloguea en Hyprland (0.57 necesita relogin para los binds en Lua).

## Cómo se ve

- Barra con launcher, workspaces, reloj, bandeja
- Home: reloj de puntos, saludo, widgets redondos (clima, GPU, CPU, música, batería), cuadrícula de puntos
- OSD Glyph en los bordes: volumen, brillo, notificaciones, progreso
- Atajos: launcher `Super`, ajustes rápidos `Super A`, deck `Super Space`, prefs `Super I`
- Captura `Print`, portapapeles `Super V`, emoji `Super .`

## Tema de Firefox

- La extensión **Glyph Live Theme** pone los colores vía la API de temas de Firefox.
- `firefox/userChrome.css` — solo forma (pestañas redondeadas, sin borde).
- `firefox/ff-theme.css` — paleta generada por matugen desde el wallpaper.

## Créditos y licencia

Este rice se basa en **glyph-rice** de **Nebelung-cloud** y el fork de **yasakei**:

- https://github.com/Nebelung-cloud/glyph-rice
- https://github.com/yasakei/glyph-rice
- https://github.com/Nebelung-cloud/demons-shot-rice

El trabajo original y el diseño son de ellos; esto es mi fork con ajustes propios (prompt de fish, fastfetch, interfaz en español, adaptación a Fedora). Licencia **GPLv3** — ver `LICENSE`.
