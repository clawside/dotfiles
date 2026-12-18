# dotfiles

My personal Linux setup: **Hyprland** desktop with the **Glyph** rice (Quickshell), **fish** shell with a custom prompt, matugen theming, and kitty terminal.

The interface is in **Spanish** (saludo, widgets, reloj).

![My rice](screenshot.jpg)

## What is inside

    glyph/
      fish/         fish config + custom prompt
      hypr/         Hyprland config
      kitty/        kitty terminal
      quickshell/   Glyph bar, launcher, dashboard, widgets
      fonts/        fonts
      qtengine/     Qt engine config

## Terminal (alacritty)

`alacritty/alacritty.toml` — terminal config with the Glyph palette (black background, `#D71921` red accent, Space Grotesk / Doto style).
`alacritty/matugen.toml` — template so matugen re-generates the colors from the wallpaper.

## Firefox theme

Firefox is themed to match the rice:

- **Glyph Live Theme** extension handles the colors through Firefox theme API.
- `firefox/userChrome.css` — shape tweaks only (rounded tabs, no bottom border).
- `firefox/ff-theme.css` — matugen-generated palette from the wallpaper (dark surfaces, same colors as the bar).

## Credits

This rice is based on **graph-rice** by **Nebelung-cloud** and the **glyph-rice** fork by **yasakei**:

- https://github.com/Nebelung-cloud/demons-shot-rice
- https://github.com/yasakei/glyph-rice

All original work and design credit belongs to them. This repository is my fork with personal tweaks (fish prompt, fastfetch, Fedora adaptations).

The rice is licensed under **GPLv3** — see [LICENSE](LICENSE).
