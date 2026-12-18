# dotfiles

My personal Linux setup: **Hyprland** desktop with the **Glyph** rice (Quickshell), **fish** shell with a custom prompt, matugen theming, and kitty/alacritty terminals.

The interface is in **Spanish** (saludo, widgets, reloj).

![My rice](screenshot.jpg)

## Requirements

**Environment:** Arch/Fedora with Wayland and Hyprland. Tested on **Fedora 44** with `hyprland 0.57.2`.

### Core

| Package | What for |
|---|---|
| `hyprland` | Wayland compositor |
| `quickshell` | Glyph bar, launcher, dashboard, widgets (Qt6) |
| `fish` | Shell (prompt lives in `fish/functions/fish_prompt.fish`) |
| `matugen` | Generates colors from the wallpaper |
| `hyprpaper` | Wallpaper |
| `hyprlock` | Lock screen |
| `hypridle` | Idle daemon |
| `qt6-qtwayland`, `qt6-declarative` | Quickshell deps |
| `doto`, `space-grotesk` fonts | Fonts used by the rice (in `glyph/fonts/`) |

### Apps used by the rice

| Package | What for |
|---|---|
| `alacritty` / `kitty` | Terminals |
| `rofi` (rofi-wayland) | Launcher |
| `mako` | Notifications |
| `cava` | Audio visualizer (round Glyph Matrix) |
| `btop` | System monitor |
| `fastfetch` | System info on the shell |
| `spicetify` | Spotify theming |
| `grim`, `slurp`, `wl-copy`, `wl-paste`, `cliphist`, `wtype` | Screenshots, clipboard, typing |
| `firefox` + Glyph Live Theme extension | Themed Firefox |

### Fonts (bundled)

`Doto` (display), `Space Grotesk` (text), `Space Mono`, JetBrainsMono Nerd, MapleMono Nerd.

### Install notes

1. Copy the dirs you want to `~/.config/` (or `~/.local/share/glyph/config/` for the Glyph source).
2. Fonts: copy `glyph/fonts/*` to `~/.local/share/fonts/` and run `fc-cache -f`.
3. Reload the shell / re-login (Hyprland 0.57 needs a relogin to pick up Lua binds).

## What is inside

    glyph/         Glyph rice source: fish, hypr, kitty, quickshell, fonts, qtengine
    hypr/          Hyprland config (keybinds, rules, anims)
    quickshell/    Quickshell config
    fish/          fish shell: config + custom prompt
    alacritty/     alacritty.toml + matugen template
    kitty/         kitty terminal config
    fastfetch/     fastfetch config (Fedora logo, dot art)
    cava/          cava audio visualizer
    btop/          btop system monitor
    rofi/          rofi launcher theme
    mako/          mako notification daemon
    matugen/       matugen templates (colors from wallpaper)
    spicetify/     Spicetify theme
    demonshot/     screenshot tool config
    wallpapers/    wallpapers used (10)
    firefox/       Firefox theme: ff-theme.css + userChrome.css
    screenshot.jpg capture of the rice

## How it looks

- Bar with launcher, workspaces, clock, tray
- Home: dot-matrix clock, greeting, round widgets (weather, GPU, CPU, music, battery), dot grid
- Glyph OSD at screen edges: volume, brightness, notifications, progress
- Launcher `Super`, quick settings `Super A`, deck `Super Space`, prefs `Super I`
- Screenshot `Print`, clipboard `Super V`, emoji `Super .`

## Firefox theme

Firefox is themed to match the rice:

- **Glyph Live Theme** extension handles the colors through Firefox theme API.
- `firefox/userChrome.css` — shape tweaks only (rounded tabs, no bottom border).
- `firefox/ff-theme.css` — matugen-generated palette from the wallpaper (dark surfaces, same colors as the bar).

## Terminal (alacritty)

`alacritty/alacritty.toml` — terminal config with the Glyph palette (black background, `#D71921` red accent).
`alacritty/matugen.toml` — template so matugen re-generates the colors from the wallpaper.

## Credits

This rice is based on **glyph-rice** by **Nebelung-cloud** and the **glyph-rice** fork by **yasakei**:

- https://github.com/Nebelung-cloud/glyph-rice
- https://github.com/yasakei/glyph-rice
- https://github.com/Nebelung-cloud/demons-shot-rice

All original work and design credit belongs to them. This repository is my fork with personal tweaks (fish prompt, fastfetch, Spanish interface, Fedora adaptations).

The rice is licensed under **GPLv3** — see [LICENSE](LICENSE).
