# dotfiles

My personal Linux setup: **Hyprland** desktop with the **Glyph** rice (Quickshell), **fish** shell with a custom prompt, matugen theming, and kitty/alacritty terminals.

The interface is in **Spanish** (saludo, widgets, reloj).

![My rice](screenshot.jpg)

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
